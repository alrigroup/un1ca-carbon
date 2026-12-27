#pragma once

#include <filesystem>
#include <string>
#include <unordered_map>
#include <utility>
#include <vector>
#include "carbon/error.hpp"
#include "carbon/recipe.hpp"

namespace carbon::dsl {

namespace fs = std::filesystem;

struct IniSection {
    std::string name;
    std::vector<std::pair<std::string, std::string>> entries;
    std::vector<std::string> raw_lines;
};

struct IniDocument {
    std::vector<IniSection> sections;

    const IniSection* FindSection(const std::string& name) const;
    std::string Get(const std::string& section, const std::string& key, const std::string& fallback = "") const;
};

enum class ModuleKind {
    NativeCarbonfile,
    UnicaCompatScript,
    Disabled,
    Missing
};

struct DiscoveredModule {
    std::string stage;
    std::string id;
    fs::path path;
    ModuleKind kind{ModuleKind::Missing};
    bool has_customize_sh{false};
    bool has_disable_flag{false};
    std::size_t copy_ops{0};
    std::size_t delete_ops{0};
    std::size_t prop_ops{0};
    std::size_t floating_feature_ops{0};
    std::size_t apk_patch_ops{0};
    std::size_t script_ops{0};

    std::size_t total_ops() const {
        return copy_ops + delete_ops + prop_ops + floating_feature_ops + apk_patch_ops + script_ops;
    }
};

struct RootPlan {
    IniDocument root_doc;
    std::string rom_name;
    std::string edition;
    std::string version;
    std::string target;
    std::string base_pda;
    std::string sdk;
    std::vector<DiscoveredModule> modules;
};

class CarbonfileLoader {
public:
    static CarbonResult<IniDocument> ParseFile(const fs::path& file_path);
    static CarbonResult<RootPlan> LoadRoot(const fs::path& project_root);
    static CarbonResult<recipe::RecipeManifest> BuildRecipeManifest(const fs::path& project_root);
    static void PrintPlan(const RootPlan& plan, const fs::path& project_root);
};

struct ResourceProfile {
    uint32_t cpu_threads{1};
    uint64_t total_ram_mb{0};
    uint64_t avail_ram_mb{0};
    uint32_t max_jobs{1};
    uint32_t jvm_heap_mb{2048};
    uint32_t ram_budget_pct{70};
};

class Doctor {
public:
    static ResourceProfile DetectResources(uint32_t override_jobs = 0,
                                           uint32_t override_jvm_heap_mb = 0,
                                           uint32_t ram_budget_pct = 70);
    static void PrintResources(const ResourceProfile& rp);
    static void ApplyToEnvironment(const ResourceProfile& rp);
    static int Run(const fs::path& project_root);
};

} // namespace carbon::dsl
