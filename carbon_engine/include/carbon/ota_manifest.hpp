#pragma once
#include <cstdint>
#include <filesystem>
#include <string>
#include "carbon/common.hpp"

namespace carbon::ota {

struct OtaManifestOptions {
    std::string target_device{"dm1q"};
    fs::path zip_path;
    fs::path output_path;
    std::string download_url;
    std::string manifest_url;
    std::string version;
    std::string security_patch;
    int64_t datetime{0};
    bool incremental{false};
    std::string source_version;
    int64_t source_datetime{0};
    bool append{false};
};

struct OtaManifestResult {
    fs::path output_path;
    std::string manifest_json;
    std::string zip_sha256;
    std::string release_id;
    uint64_t zip_size{0};
};

class OtaManifestGenerator {
public:
    static CarbonResult<OtaManifestResult> Generate(const fs::path& project_root,
                                                    const OtaManifestOptions& opts);
};

} // namespace carbon::ota
