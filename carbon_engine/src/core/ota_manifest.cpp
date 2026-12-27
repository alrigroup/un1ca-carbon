#include "carbon/ota_manifest.hpp"
#include "carbon/fingerprint.hpp"
#include "carbon/key_manager.hpp"
#include "nlohmann/json.hpp"
#include <openssl/evp.h>
#include <chrono>
#include <fstream>

using json = nlohmann::json;

namespace carbon::ota {

static std::string sha256_string(const std::string& input) {
    unsigned char hash[EVP_MAX_MD_SIZE];
    unsigned int len = 0;
    EVP_MD_CTX* ctx = EVP_MD_CTX_new();
    if (!ctx) return "";
    if (EVP_DigestInit_ex(ctx, EVP_sha256(), nullptr) == 1 &&
        EVP_DigestUpdate(ctx, input.data(), input.size()) == 1 &&
        EVP_DigestFinal_ex(ctx, hash, &len) == 1) {
        EVP_MD_CTX_free(ctx);
        return to_hex(hash, len);
    }
    EVP_MD_CTX_free(ctx);
    return "";
}

static std::string key_profile_name(security::KeyProfile profile) {
    switch (profile) {
        case security::KeyProfile::OFFICIAL_CARBON_KEYS: return "OFFICIAL_CARBON_KEYS";
        case security::KeyProfile::DEVELOPER_RELEASE_KEYS: return "DEVELOPER_RELEASE_KEYS";
        default: return "AOSP_TEST_KEYS_FALLBACK";
    }
}

CarbonResult<OtaManifestResult> OtaManifestGenerator::Generate(const fs::path& project_root,
                                                               const OtaManifestOptions& opts) {
    if (opts.target_device.empty()) {
        return CarbonError(ErrorCode::ERR_INVALID_ARGUMENT, "Target device codename cannot be empty");
    }

    fs::path zip_path = opts.zip_path;
    if (zip_path.empty()) {
        fs::path build_manifest = project_root / "out" / "build_manifest.json";
        if (fs::exists(build_manifest)) {
            try {
                std::ifstream mf(build_manifest);
                json bj = json::parse(mf);
                if (bj.contains("summary") && bj["summary"].contains("final_zip_path")) {
                    zip_path = bj["summary"]["final_zip_path"].get<std::string>();
                }
            } catch (...) {}
        }
    }

    if (zip_path.empty() || !fs::exists(zip_path) || !fs::is_regular_file(zip_path)) {
        return CarbonError(ErrorCode::ERR_INVALID_ARGUMENT,
                           "OTA ZIP file not found: " + (zip_path.empty() ? "<unspecified>" : zip_path.string()));
    }

    auto sha_res = fingerprint::InputHasher::ComputeFileSha256(zip_path);
    if (!sha_res) {
        return sha_res.error();
    }

    std::error_code ec;
    uint64_t size_bytes = fs::file_size(zip_path, ec);
    if (ec) {
        return CarbonError(ErrorCode::ERR_HASH_IO_ERROR, "Failed to read OTA ZIP size: " + ec.message());
    }

    int64_t ts = opts.datetime;
    if (ts <= 0) {
        ts = std::chrono::duration_cast<std::chrono::seconds>(
                 std::chrono::system_clock::now().time_since_epoch())
                 .count();
    }

    const std::string filename = zip_path.filename().string();
    const std::string release_id = sha256_string(sha_res.value() + " " + std::to_string(ts));
    const std::string version = opts.version.empty() ? zip_path.stem().string() : opts.version;
    const std::string manifest_url = opts.manifest_url.empty()
                                         ? ("https://un1ca-carbon.alri.dev/ota/" + opts.target_device + ".json")
                                         : opts.manifest_url;
    const std::string download_url = opts.download_url.empty()
                                         ? ("https://un1ca-carbon.alri.dev/ota/" + filename)
                                         : opts.download_url;

    std::string profile_str = "AOSP_TEST_KEYS_FALLBACK";
    security::KeyManager km(project_root);
    auto key_res = km.DiscoverActiveKeys();
    if (key_res) {
        profile_str = key_profile_name(key_res.value().profile);
    }

    json entry;
    entry["datetime"] = ts;
    entry["device"] = opts.target_device;
    entry["filename"] = filename;
    entry["id"] = release_id;
    entry["incremental"] = opts.incremental;
    if (opts.incremental) {
        if (!opts.source_version.empty()) entry["source_version"] = opts.source_version;
        if (opts.source_datetime > 0) entry["source_datetime"] = opts.source_datetime;
    }
    entry["patch"] = opts.security_patch;
    entry["sha256"] = sha_res.value();
    entry["size"] = size_bytes;
    entry["urls"] = json::array({download_url});
    entry["version"] = version;

    fs::path out_path = opts.output_path;
    if (out_path.empty()) {
        out_path = project_root / "out" / (opts.target_device + ".json");
    }

    json responses = json::array();
    if (opts.append && out_path != "-" && fs::exists(out_path)) {
        try {
            std::ifstream existing_in(out_path);
            json existing = json::parse(existing_in);
            if (existing.contains("response") && existing["response"].is_array()) {
                for (const auto& item : existing["response"]) {
                    // Replace only an identical entry (same version, incremental flag, and source_version)
                    bool same_ver = item.value("version", "") == version;
                    bool same_inc = item.value("incremental", false) == opts.incremental;
                    bool same_src = item.value("source_version", "") == opts.source_version;
                    if (!(same_ver && same_inc && same_src)) {
                        responses.push_back(item);
                    }
                }
            }
        } catch (...) {}
    }
    responses.push_back(entry);

    json doc;
    doc["device"] = opts.target_device;
    doc["key_profile"] = profile_str;
    doc["manifest_url"] = manifest_url;
    doc["response"] = std::move(responses);

    const std::string rendered = doc.dump(2) + "\n";

    if (out_path != "-") {
        if (out_path.has_parent_path()) {
            fs::create_directories(out_path.parent_path(), ec);
        }
        std::ofstream out(out_path, std::ios::trunc);
        if (!out.is_open()) {
            return CarbonError(ErrorCode::ERR_HASH_IO_ERROR,
                               "Failed to write OTA manifest: " + out_path.string());
        }
        out << rendered;
        out.close();
    }

    OtaManifestResult result;
    result.output_path = out_path;
    result.manifest_json = rendered;
    result.zip_sha256 = sha_res.value();
    result.release_id = release_id;
    result.zip_size = size_bytes;
    return result;
}

} // namespace carbon::ota
