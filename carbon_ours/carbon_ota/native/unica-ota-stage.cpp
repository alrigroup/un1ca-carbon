// Copyright (c) 2026 ALRIGROUP / ALRI Development
// SPDX-License-Identifier: GPL-3.0-or-later
//
// Native privileged staging daemon for UN1CA Carbon OTA <-> TWRP Carbon (dm1q).
// Implements the exact contract with TWRP Carbon:
//   - Stages verified OTA ZIP to /data/misc/unica_ota/staged/update.zip (DE layer, no PIN needed)
//   - Writes /cache/recovery/openrecoveryscript with carbon_ota_mode=1 + carbon_ota_prep + install + wipe cache + cleanup + reboot

#include <cerrno>
#include <cstring>
#include <fcntl.h>
#include <fstream>
#include <sstream>
#include <string>
#include <sys/stat.h>
#include <sys/statvfs.h>
#include <unistd.h>
#include <vector>

namespace {

constexpr const char* kRequestDir = "/data/misc/unica_ota/request";
constexpr const char* kRequestId = "/data/misc/unica_ota/request/id";
constexpr const char* kRequestZip = "/data/misc/unica_ota/request/update.zip";
constexpr const char* kStagedDir = "/data/misc/unica_ota/staged";
constexpr const char* kStagedZipTmp = "/data/misc/unica_ota/staged/update.zip.tmp";
constexpr const char* kStagedZip = "/data/misc/unica_ota/staged/update.zip";
constexpr const char* kResponseTmp = "/data/misc/unica_ota/staged/response.tmp";
constexpr const char* kResponsePath = "/data/misc/unica_ota/staged/response";
constexpr const char* kCacheDir = "/cache";
constexpr const char* kCacheOtaDir = "/cache/unica-ota";
constexpr const char* kCacheAutoFlag = "/cache/unica-ota/auto";
constexpr const char* kCacheRecoveryDir = "/cache/recovery";
constexpr const char* kOrsTmp = "/cache/recovery/openrecoveryscript.unica.tmp";
constexpr const char* kOrsPath = "/cache/recovery/openrecoveryscript";

constexpr uid_t kRootUid = 0;
constexpr gid_t kSystemGid = 1000;
constexpr size_t kCopyBufSize = 1024 * 1024;  // 1 MiB

std::string trim(const std::string& s) {
    size_t start = 0;
    while (start < s.size() && (s[start] == ' ' || s[start] == '\t' || s[start] == '\r' || s[start] == '\n')) {
        ++start;
    }
    size_t end = s.size();
    while (end > start && (s[end - 1] == ' ' || s[end - 1] == '\t' || s[end - 1] == '\r' || s[end - 1] == '\n')) {
        --end;
    }
    return s.substr(start, end - start);
}

bool read_file_trimmed(const char* path, std::string& out) {
    std::ifstream in(path);
    if (!in.is_open()) return false;
    std::ostringstream ss;
    ss << in.rdbuf();
    out = trim(ss.str());
    return !out.empty();
}

bool write_file_atomic(const char* tmp_path, const char* final_path, const std::string& content,
                       mode_t mode, uid_t uid, gid_t gid) {
    int fd = ::open(tmp_path, O_WRONLY | O_CREAT | O_TRUNC | O_CLOEXEC, mode);
    if (fd < 0) return false;

    const char* p = content.data();
    size_t left = content.size();
    while (left > 0) {
        ssize_t n = ::write(fd, p, left);
        if (n < 0) {
            if (errno == EINTR) continue;
            ::close(fd);
            ::unlink(tmp_path);
            return false;
        }
        p += n;
        left -= static_cast<size_t>(n);
    }

    (void)::fchmod(fd, mode);
    (void)::fchown(fd, uid, gid);
    bool synced = (::fsync(fd) == 0);
    ::close(fd);
    if (!synced) {
        ::unlink(tmp_path);
        return false;
    }
    if (::rename(tmp_path, final_path) != 0) {
        ::unlink(tmp_path);
        return false;
    }
    return true;
}

void write_response(const std::string& id, const std::string& msg) {
    std::string body = (id.empty() ? "0" : id) + " " + msg + "\n";
    (void)write_file_atomic(kResponseTmp, kResponsePath, body, 0644, kRootUid, kSystemGid);
}

bool is_cache_mounted() {
    std::ifstream mounts("/proc/mounts");
    if (!mounts.is_open()) return false;
    std::string line;
    while (std::getline(mounts, line)) {
        if (line.find(" /cache ") != std::string::npos) {
            return true;
        }
    }
    return false;
}

bool ensure_dir(const char* path, mode_t mode, uid_t uid, gid_t gid) {
    struct stat st {};
    if (::stat(path, &st) == 0) {
        return S_ISDIR(st.st_mode);
    }
    if (::mkdir(path, mode) != 0 && errno != EEXIST) {
        return false;
    }
    (void)::chmod(path, mode);
    (void)::chown(path, uid, gid);
    return true;
}

bool validate_zip(const char* path, uint64_t& size_out, std::string& err) {
    struct stat st {};
    if (::lstat(path, &st) != 0) {
        err = "Request ZIP not found";
        return false;
    }
    if (!S_ISREG(st.st_mode)) {
        err = "Request ZIP is not a regular file";
        return false;
    }
    if (st.st_size <= 64) {
        err = "Request ZIP is empty or too small";
        return false;
    }
    int fd = ::open(path, O_RDONLY | O_CLOEXEC);
    if (fd < 0) {
        err = "Cannot open request ZIP";
        return false;
    }
    unsigned char magic[4] = {};
    ssize_t n = ::read(fd, magic, sizeof(magic));
    ::close(fd);
    if (n != 4 || magic[0] != 'P' || magic[1] != 'K' || magic[2] != 0x03 || magic[3] != 0x04) {
        err = "Invalid ZIP header magic";
        return false;
    }
    size_out = static_cast<uint64_t>(st.st_size);
    return true;
}

bool copy_staged_zip(const char* src_path, const char* tmp_path, const char* dst_path,
                     uint64_t expected_size, std::string& err) {
    struct statvfs vfs {};
    if (::statvfs(kStagedDir, &vfs) == 0) {
        uint64_t avail = static_cast<uint64_t>(vfs.f_bavail) * static_cast<uint64_t>(vfs.f_frsize);
        if (avail < expected_size + (64ULL * 1024ULL * 1024ULL)) {
            err = "Insufficient space in /data/misc/unica_ota/staged";
            return false;
        }
    }

    int in_fd = ::open(src_path, O_RDONLY | O_CLOEXEC);
    if (in_fd < 0) {
        err = "Cannot open request ZIP for staging";
        return false;
    }

    int out_fd = ::open(tmp_path, O_WRONLY | O_CREAT | O_TRUNC | O_CLOEXEC, 0640);
    if (out_fd < 0) {
        ::close(in_fd);
        err = "Cannot create staged ZIP temp file";
        return false;
    }

    std::vector<char> buf(kCopyBufSize);
    uint64_t total = 0;
    bool ok = true;
    while (true) {
        ssize_t n = ::read(in_fd, buf.data(), buf.size());
        if (n < 0) {
            if (errno == EINTR) continue;
            err = "Read error while staging ZIP";
            ok = false;
            break;
        }
        if (n == 0) break;

        const char* p = buf.data();
        size_t left = static_cast<size_t>(n);
        while (left > 0) {
            ssize_t w = ::write(out_fd, p, left);
            if (w < 0) {
                if (errno == EINTR) continue;
                err = "Write error while staging ZIP";
                ok = false;
                break;
            }
            p += w;
            left -= static_cast<size_t>(w);
        }
        if (!ok) break;
        total += static_cast<uint64_t>(n);
    }

    ::close(in_fd);
    if (ok && total != expected_size) {
        err = "Staged ZIP size mismatch";
        ok = false;
    }
    if (ok) {
        (void)::fchmod(out_fd, 0640);
        (void)::fchown(out_fd, kRootUid, kSystemGid);
        if (::fsync(out_fd) != 0) {
            err = "fsync failed for staged ZIP";
            ok = false;
        }
    }
    ::close(out_fd);

    if (!ok) {
        ::unlink(tmp_path);
        return false;
    }

    if (::rename(tmp_path, dst_path) != 0) {
        ::unlink(tmp_path);
        err = "Cannot publish staged ZIP";
        return false;
    }
    return true;
}

}  // namespace

int main() {
    (void)kRequestDir;
    (void)kCacheDir;

    std::string id;
    if (!read_file_trimmed(kRequestId, id)) {
        write_response("0", "Missing OTA request id");
        return 1;
    }

    if (!ensure_dir(kStagedDir, 0750, kRootUid, kSystemGid)) {
        write_response(id, "Cannot access /data/misc/unica_ota/staged");
        return 1;
    }

    if (!is_cache_mounted()) {
        write_response(id, "Recovery cache is not mounted");
        return 1;
    }

    uint64_t zip_size = 0;
    std::string err;
    if (!validate_zip(kRequestZip, zip_size, err)) {
        write_response(id, err);
        return 1;
    }

    if (!copy_staged_zip(kRequestZip, kStagedZipTmp, kStagedZip, zip_size, err)) {
        write_response(id, err);
        return 1;
    }

    if (!ensure_dir(kCacheOtaDir, 0750, kRootUid, kSystemGid) ||
        !ensure_dir(kCacheRecoveryDir, 0770, kSystemGid, 2001)) {
        write_response(id, "Cannot prepare /cache/recovery directories");
        return 1;
    }

    (void)write_file_atomic("/cache/unica-ota/auto.tmp", kCacheAutoFlag, "1\n", 0640, kRootUid, kSystemGid);

    // Exact UN1CA Carbon OTA <-> TWRP Carbon (dm1q) contract:
    const std::string ors =
        "set carbon_ota_mode 1\n"
        "set carbon_ota_show_logs 0\n"
        "cmd /system/bin/carbon_ota_prep /data/misc/unica_ota/staged/update.zip\n"
        "install /data/misc/unica_ota/staged/update.zip\n"
        "wipe cache\n"
        "cmd rm -f /data/misc/unica_ota/staged/update.zip\n"
        "reboot system\n";

    if (!write_file_atomic(kOrsTmp, kOrsPath, ors, 0644, kRootUid, kSystemGid)) {
        write_response(id, "Failed to write /cache/recovery/openrecoveryscript");
        return 1;
    }

    write_response(id, "ready");
    return 0;
}
