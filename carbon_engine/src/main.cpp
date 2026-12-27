#include <iostream>
#include <string>
#include <vector>
#include <unordered_set>
#include <filesystem>
#include <iomanip>
#include <fstream>
#include <cstdio>
#include "carbon/fingerprint.hpp"
#include "carbon/ledger.hpp"
#include "carbon/dag.hpp"
#include "carbon/supervisor.hpp"
#include "carbon/key_manager.hpp"
#include "carbon/pipeline.hpp"
#include "carbon/recipe.hpp"
#include "carbon/carbonfile.hpp"
#include "carbon/ota_manifest.hpp"
#include "nlohmann/json.hpp"

using json = nlohmann::json;
namespace fs = std::filesystem;
using namespace carbon;

static constexpr const char* CARBON_ENGINE_VERSION = "1.0.0-PROD";

static void print_banner() {
    std::cout << "\033[1;36m"
              << "============================================================\n"
              << "          CARBON ENGINE — NEXT-GEN BUILD ORCHESTRATOR        \n"
              << "     Input-Addressed DAG Pipeline & Cryptographic Ledger     \n"
              << "   Organization: ALRI Development (ALRIGROUP) • AlexsAR      \n"
              << "============================================================\033[0m\n\n";
}

static void print_help() {
    std::cout << "USAGE:\n"
              << "  carbon-engine [SUBCOMMAND] [OPTIONS]\n\n"
              << "SUBCOMMANDS:\n"
              << "  build         Execute the incremental build pipeline (default)\n"
              << "  plan          Read /Carbonfile tree and show execution plan (dry-run)\n"
              << "  doctor        Check build tools, disk space, firmware & signing profile\n"
              << "  verify        Validate /Carbonfile tree, referenced paths & ledger DB\n"
              << "  recipe        Execute declarative /Carbonfile tree step by step\n"
              << "  ota-manifest  Generate Carbon OTA JSON manifest (dm1q.json)\n"
              << "  keys          Manage and inspect cryptographic keys (PKCS#8)\n"
              << "  inspect       Display cache fingerprint history and metrics\n"
              << "  clean         Purge cache database and transient staging data\n\n"
              << "GLOBAL OPTIONS:\n"
              << "  -h, --help                   Show this help (or subcommand help)\n"
              << "  -V, --version                Print carbon-engine version and exit\n"
              << "  -q, --quiet                  Suppress ASCII banner\n\n"
              << "OPTIONS FOR 'build', 'plan' AND 'recipe':\n"
              << "  -t, --target <device>        Target device codename (default: dm1q)\n"
              << "  --no-cache, --force, -f      Force rebuild ignoring ledger cache\n"
              << "  --clean-node <id>            Invalidate cache for specific node/step\n"
              << "  --bootanim <carbon|rezoss>   Set default boot animation (default: carbon)\n"
              << "  -j, --jobs <N>               Override max parallel jobs (auto by CPU/RAM)\n"
              << "  --jvm-heap <MB>              Override JVM -Xmx heap per job (auto by RAM)\n"
              << "  --ram-budget <25..90>        RAM budget % for auto tuning (default: 70)\n"
              << "  --dump-recipe                (plan) Dump flattened recipe as JSON to stdout\n"
              << "  --json                       (recipe) Use legacy carbon_engine/Carbonfile.json\n\n"
              << "OPTIONS FOR 'ota-manifest':\n"
              << "  -z, --zip <path>             Release/OTA ZIP file path\n"
              << "  -o, --output <path|->        Output JSON path (default: out/<target>.json)\n"
              << "  --url <download_url>         Package download URL\n"
              << "  --manifest-url <url>         Manifest URL\n"
              << "  --rom-version <ver>          ROM version string\n"
              << "  --patch <YYYY-MM-DD>         Security patch level\n"
              << "  --datetime <unix_ts>         Build unix timestamp\n"
              << "  --incremental                Mark release as incremental (delta) OTA\n"
              << "  --from-version <ver>         Source version required for incremental OTA\n"
              << "  --from-datetime <unix_ts>    Source build timestamp for incremental OTA\n"
              << "  --append                     Merge into existing response[] (Full + Delta)\n\n";
}

static void print_subcommand_help(const std::string& sub) {
    if (sub == "plan") {
        std::cout << "USAGE: carbon-engine plan [--dump-recipe] [-q|--quiet]\n"
                  << "  Reads /Carbonfile and displays the ordered module tree.\n"
                  << "  --dump-recipe  Emit the flattened recipe JSON to stdout (no banner).\n";
    } else if (sub == "doctor") {
        std::cout << "USAGE: carbon-engine doctor [-q|--quiet]\n"
                  << "  Checks required CLI tools, disk space, firmware, trust.der & keys.\n";
    } else if (sub == "verify") {
        std::cout << "USAGE: carbon-engine verify [-q|--quiet]\n"
                  << "  Validates /Carbonfile syntax, checks for duplicate step IDs,\n"
                  << "  verifies static source/patch/script paths exist, and checks ledger DB.\n";
    } else if (sub == "recipe") {
        std::cout << "USAGE: carbon-engine recipe [-t <device>] [--json] [--no-cache] [--clean-node <id>] [--bootanim <style>]\n"
                  << "  Executes the hierarchical /Carbonfile tree (or legacy Carbonfile.json with --json).\n";
    } else if (sub == "ota-manifest") {
        std::cout << "USAGE: carbon-engine ota-manifest -z <zip> [-t <device>] [-o <path|->] [--url <url>]\n"
                  << "       [--manifest-url <url>] [--rom-version <ver>] [--patch <YYYY-MM-DD>]\n"
                  << "       [--datetime <unix_ts>] [--incremental] [--from-version <ver>]\n"
                  << "       [--from-datetime <unix_ts>] [--append]\n";
    } else if (sub == "keys") {
        std::cout << "USAGE: carbon-engine keys [-q|--quiet]\n"
                  << "  Inspects active signing profile (never prints private keys).\n";
    } else if (sub == "inspect") {
        std::cout << "USAGE: carbon-engine inspect [-q|--quiet]\n"
                  << "  Shows latest build_manifest.json and cached artifact sizes.\n";
    } else if (sub == "clean") {
        std::cout << "USAGE: carbon-engine clean [-q|--quiet]\n"
                  << "  Purges the SQLite cache ledger database.\n";
    } else if (sub == "build") {
        std::cout << "USAGE: carbon-engine build [-t <device>] [--no-cache] [--clean-node <id>] [--bootanim <carbon|rezoss>]\n"
                  << "  Runs the incremental DAG ROM build pipeline.\n";
    } else {
        print_help();
    }
}

static fs::path find_project_root() {
    fs::path curr = fs::current_path();
    while (true) {
        if (fs::exists(curr / "make_carbon.sh") || fs::exists(curr / ".git")) {
            return curr;
        }
        if (!curr.has_parent_path() || curr == curr.parent_path()) break;
        curr = curr.parent_path();
    }
    return fs::current_path();
}

static bool is_subcommand(const std::string& arg) {
    return arg == "build" || arg == "plan" || arg == "doctor" || arg == "verify" ||
           arg == "recipe" || arg == "ota-manifest" || arg == "keys" ||
           arg == "inspect" || arg == "clean";
}

static int run_verify(const fs::path& project_root, const fs::path& ledger_path) {
    std::cout << "\033[1;33m[VERIFY] Validating Carbonfile tree, assets & ledger...\033[0m\n";
    int errors = 0;

    auto man_res = dsl::CarbonfileLoader::BuildRecipeManifest(project_root);
    if (!man_res) {
        std::cerr << "\033[1;31m[ERROR] " << man_res.error().to_string() << "\033[0m\n";
        return 1;
    }

    const auto& man = man_res.value();
    std::unordered_set<std::string> seen_ids;
    std::size_t dup_count = 0;
    std::size_t missing_paths = 0;
    std::size_t checked_paths = 0;

    auto check_static_path = [&](const std::string& step_id, const std::string& field, const std::string& val) {
        if (val.empty()) return;
        if (val.find("${") != std::string::npos) return;
        if (field == "script" && (val == "python3" || val == "bash" || val == "sh")) return;

        ++checked_paths;
        fs::path p = project_root / val;
        fs::path split0 = p;
        split0 += ".00";
        std::error_code ec;
        if (!fs::exists(p, ec) && !fs::exists(split0, ec)) {
            std::cerr << "  \033[1;31m[MISSING]\033[0m " << step_id << " (" << field << "): " << val << "\n";
            ++missing_paths;
            ++errors;
        }
    };

    for (const auto& s : man.steps) {
        if (!seen_ids.insert(s.id).second) {
            std::cerr << "  \033[1;31m[DUPLICATE ID]\033[0m " << s.id << "\n";
            ++dup_count;
            ++errors;
        }
        check_static_path(s.id, "source", s.source);
        check_static_path(s.id, "patch", s.patch);
        check_static_path(s.id, "script", s.script_path);
    }

    std::cout << "• Declarative steps: " << man.steps.size() << "\n"
              << "• Duplicate IDs:     " << dup_count << "\n"
              << "• Static paths OK:   " << (checked_paths - missing_paths) << "/" << checked_paths << "\n";

    std::error_code ec;
    if (fs::exists(ledger_path, ec)) {
        ledger::SqliteLedger ledger(ledger_path);
        auto init_res = ledger.InitializeDatabase();
        if (!init_res) {
            std::cerr << "  \033[1;31m[LEDGER ERROR]\033[0m " << init_res.error().to_string() << "\n";
            ++errors;
        } else {
            std::cout << "• Ledger DB:         OK (" << ledger_path << ")\n";
        }
    } else {
        std::cout << "• Ledger DB:         not initialized yet (OK)\n";
    }

    if (errors > 0) {
        std::cerr << "\n\033[1;31m[VERIFY FAILED] " << errors << " issue(s) found.\033[0m\n";
        return 1;
    }

    std::cout << "\n\033[1;32m[VERIFY OK] Carbonfile tree and referenced assets are valid.\033[0m\n";
    return 0;
}

static std::optional<fs::path> read_keys_dir_from_carbonfile(const fs::path& project_root) {
    auto plan_res = dsl::CarbonfileLoader::LoadRoot(project_root);
    if (!plan_res) return std::nullopt;
    std::string kd = plan_res.value().root_doc.Get("paths", "keys_dir");
    if (kd.empty()) return std::nullopt;
    return project_root / kd;
}

int main(int argc, char* argv[]) {
    std::string subcommand = "build";
    bool subcommand_set = false;
    bool show_help = false;
    bool show_version = false;
    bool quiet = false;
    std::string target_device = "dm1q";
    bool force_no_cache = false;
    bool dump_recipe = false;
    bool use_legacy_json = false;
    std::string clean_node_id;
    std::string bootanim_style = "carbon";
    uint32_t override_jobs = 0;
    uint32_t override_jvm_heap_mb = 0;
    uint32_t ram_budget_pct = 70;
    ota::OtaManifestOptions ota_opts;

    auto require_value = [&](int& i, const std::string& flag) -> const char* {
        if (i + 1 >= argc) {
            std::cerr << "[ERROR] Missing value for option: " << flag << "\n"
                      << "Run 'carbon-engine --help' for usage.\n";
            return nullptr;
        }
        return argv[++i];
    };

    for (int i = 1; i < argc; ++i) {
        std::string arg = argv[i];
        if (arg == "-h" || arg == "--help") {
            show_help = true;
        } else if (arg == "-V" || arg == "--version") {
            show_version = true;
        } else if (arg == "-q" || arg == "--quiet") {
            quiet = true;
        } else if (!subcommand_set && is_subcommand(arg)) {
            subcommand = arg;
            subcommand_set = true;
        } else if (arg == "-t" || arg == "--target") {
            const char* v = require_value(i, arg);
            if (!v) return 2;
            target_device = v;
        } else if (arg.rfind("--target=", 0) == 0) {
            target_device = arg.substr(9);
        } else if (arg == "-z" || arg == "--zip") {
            const char* v = require_value(i, arg);
            if (!v) return 2;
            ota_opts.zip_path = v;
        } else if (arg == "-o" || arg == "--output") {
            const char* v = require_value(i, arg);
            if (!v) return 2;
            ota_opts.output_path = v;
            if (ota_opts.output_path == "-") quiet = true;
        } else if (arg == "--url") {
            const char* v = require_value(i, arg);
            if (!v) return 2;
            ota_opts.download_url = v;
        } else if (arg == "--manifest-url") {
            const char* v = require_value(i, arg);
            if (!v) return 2;
            ota_opts.manifest_url = v;
        } else if (arg == "--rom-version") {
            const char* v = require_value(i, arg);
            if (!v) return 2;
            ota_opts.version = v;
        } else if (arg == "--patch") {
            const char* v = require_value(i, arg);
            if (!v) return 2;
            ota_opts.security_patch = v;
        } else if (arg == "--datetime") {
            const char* v = require_value(i, arg);
            if (!v) return 2;
            try {
                ota_opts.datetime = std::stoll(v);
            } catch (...) {
                std::cerr << "[ERROR] Invalid integer for --datetime: " << v << "\n";
                return 2;
            }
        } else if (arg == "--incremental") {
            ota_opts.incremental = true;
        } else if (arg == "--from-version") {
            const char* v = require_value(i, arg);
            if (!v) return 2;
            ota_opts.source_version = v;
        } else if (arg == "--from-datetime") {
            const char* v = require_value(i, arg);
            if (!v) return 2;
            try {
                ota_opts.source_datetime = std::stoll(v);
            } catch (...) {
                std::cerr << "[ERROR] Invalid integer for --from-datetime: " << v << "\n";
                return 2;
            }
        } else if (arg == "--append") {
            ota_opts.append = true;
        } else if (arg == "--dump-recipe") {
            dump_recipe = true;
            quiet = true;
        } else if (arg == "--json") {
            use_legacy_json = true;
        } else if (arg == "--no-cache" || arg == "--force" || arg == "-f" || arg == "--clean") {
            force_no_cache = true;
        } else if (arg == "--clean-node") {
            const char* v = require_value(i, arg);
            if (!v) return 2;
            clean_node_id = v;
        } else if (arg == "--bootanim") {
            const char* v = require_value(i, arg);
            if (!v) return 2;
            bootanim_style = v;
        } else if (arg.rfind("--bootanim=", 0) == 0) {
            bootanim_style = arg.substr(11);
        } else if (arg == "-j" || arg == "--jobs") {
            const char* v = require_value(i, arg);
            if (!v) return 2;
            override_jobs = static_cast<uint32_t>(std::stoul(v));
        } else if (arg == "--jvm-heap") {
            const char* v = require_value(i, arg);
            if (!v) return 2;
            override_jvm_heap_mb = static_cast<uint32_t>(std::stoul(v));
        } else if (arg == "--ram-budget") {
            const char* v = require_value(i, arg);
            if (!v) return 2;
            ram_budget_pct = static_cast<uint32_t>(std::stoul(v));
        } else {
            std::cerr << "[ERROR] Unknown option/argument: " << arg << "\n"
                      << "Run 'carbon-engine --help' for usage.\n";
            return 2;
        }
    }

    if (show_version) {
        std::cout << "carbon-engine " << CARBON_ENGINE_VERSION << " (UN1CA Carbon Engine)\n";
        return 0;
    }

    if (show_help) {
        if (!quiet) print_banner();
        if (subcommand_set) print_subcommand_help(subcommand);
        else print_help();
        return 0;
    }

    if (!quiet) {
        print_banner();
    }

    fs::path project_root = find_project_root();
    fs::path cache_dir = project_root / "out" / ".carbon_cache";
    fs::path ledger_path = cache_dir / "ledger.db";

    // =========================================================================
    // SUBCOMMANDS THAT DO NOT NEED THE SQLITE LEDGER (lazy init)
    // =========================================================================
    if (subcommand == "doctor") {
        return dsl::Doctor::Run(project_root);
    }

    if (subcommand == "plan") {
        if (dump_recipe) {
            auto man_res = dsl::CarbonfileLoader::BuildRecipeManifest(project_root);
            if (!man_res) {
                std::cerr << "\033[1;31m[ERROR] " << man_res.error().to_string() << "\033[0m\n";
                return 1;
            }
            const auto& man = man_res.value();
            json out;
            out["project"] = man.project_name;
            out["target"] = man.target_device;
            out["engine_version"] = man.engine_version;
            out["pipeline"] = json::array();
            for (const auto& s : man.steps) {
                json js;
                js["id"] = s.id;
                js["category"] = s.category;
                js["action"] = s.action;
                if (!s.credit.empty()) js["credit"] = s.credit;
                if (!s.source.empty()) js["source"] = s.source;
                if (!s.destination.empty()) js["destination"] = s.destination;
                if (!s.file.empty()) js["file"] = s.file;
                if (!s.key.empty()) js["key"] = s.key;
                if (!s.value.empty()) js["value"] = s.value;
                if (!s.script_path.empty()) js["script"] = s.script_path;
                if (!s.script_args.empty()) js["args"] = s.script_args;
                if (!s.condition.empty()) js["condition"] = s.condition;
                if (!s.apk.empty()) js["apk"] = s.apk;
                if (!s.patch.empty()) js["patch"] = s.patch;
                if (s.metadata) {
                    char mode_buf[16];
                    std::snprintf(mode_buf, sizeof(mode_buf), "0%o", s.metadata->mode);
                    js["metadata"] = {
                        {"uid", s.metadata->uid},
                        {"gid", s.metadata->gid},
                        {"mode", std::string(mode_buf)},
                        {"selabel", s.metadata->selabel}
                    };
                }
                out["pipeline"].push_back(std::move(js));
            }
            std::cout << out.dump(2) << "\n";
            return 0;
        }
        auto plan_res = dsl::CarbonfileLoader::LoadRoot(project_root);
        if (!plan_res) {
            std::cerr << "\033[1;31m[ERROR] " << plan_res.error().to_string() << "\033[0m\n";
            return 1;
        }
        dsl::CarbonfileLoader::PrintPlan(plan_res.value(), project_root);
        return 0;
    }

    if (subcommand == "verify") {
        return run_verify(project_root, ledger_path);
    }

    if (subcommand == "ota-manifest") {
        ota_opts.target_device = target_device;
        auto ota_res = ota::OtaManifestGenerator::Generate(project_root, ota_opts);
        if (!ota_res) {
            std::cerr << "\033[1;31m[ERROR] " << ota_res.error().to_string() << "\033[0m\n";
            return 1;
        }
        const auto& val = ota_res.value();
        if (val.output_path == "-") {
            std::cout << val.manifest_json;
        } else {
            std::cout << "\033[1;32m[OTA] Generated manifest:\033[0m " << val.output_path << "\n"
                      << "• Device:  " << target_device << "\n"
                      << "• Size:    " << val.zip_size << " bytes\n"
                      << "• SHA-256: " << val.zip_sha256 << "\n"
                      << "• ID:      " << val.release_id << "\n";
        }
        return 0;
    }

    if (subcommand == "keys") {
        security::KeyManager key_mgr(project_root);
        std::cout << "\033[1;33m[SECURITY] Inspecting Cryptographic Keys...\033[0m\n";
        auto keys_dir_opt = read_keys_dir_from_carbonfile(project_root);
        auto key_res = key_mgr.DiscoverActiveKeys(keys_dir_opt);
        if (!key_res) {
            std::cout << "\033[1;31m[ERROR] No keys found: " << key_res.error().to_string() << "\033[0m\n";
            return 1;
        }

        auto bundle = key_res.value();
        std::cout << "• Active Profile:   "
                  << (bundle.profile == security::KeyProfile::OFFICIAL_CARBON_KEYS ? "OFFICIAL_CARBON_KEYS" :
                      bundle.profile == security::KeyProfile::DEVELOPER_RELEASE_KEYS ? "DEVELOPER_RELEASE_KEYS" :
                      "AOSP_TEST_KEYS_FALLBACK") << "\n";
        std::cout << "• Platform PKCS#8:  " << bundle.platform_pk8 << "\n";
        std::cout << "• Platform X.509:   " << bundle.platform_pem << "\n";
        std::cout << "• DER Signature:    " << bundle.platform_der_hex.substr(0, 32) << "... (total: "
                  << bundle.platform_der_hex.size() / 2 << " bytes)\n\n";

        if (bundle.profile == security::KeyProfile::AOSP_TEST_KEYS_FALLBACK) {
            std::cout << "\033[1;33m[NOTICE] This build uses public AOSP test keys (test-keys).\n"
                      << "         For official production, place private keys in carbon_ours/security_keys/.\033[0m\n";
        }
        return 0;
    }

    // =========================================================================
    // SUBCOMMANDS THAT REQUIRE THE SQLITE LEDGER
    // =========================================================================
    ledger::SqliteLedger ledger(ledger_path);
    auto init_res = ledger.InitializeDatabase();
    if (!init_res) {
        std::cerr << "\033[1;31m[ERRO] " << init_res.error().to_string() << "\033[0m\n";
        return 1;
    }

    if (subcommand == "inspect") {
        std::cout << "\033[1;33m[CACHE] Inspecting Artifact Cache Ledger...\033[0m\n";
        std::cout << "• Database: " << ledger_path << "\n\n";

        fs::path manifest_path = project_root / "out" / "build_manifest.json";
        if (fs::exists(manifest_path)) {
            try {
                std::ifstream mf(manifest_path);
                json j = json::parse(mf);
                std::cout << "============================================================\n"
                          << "       LATEST BUILD FORENSIC MANIFEST (CARBON ENGINE)       \n"
                          << "============================================================\n"
                          << "• Build Fingerprint:   \033[1;36m" << j.value("composite_build_fingerprint", "N/A") << "\033[0m\n"
                          << "• Target Device:       " << j.value("target_device", "N/A") << "\n"
                          << "• PDA Version:         " << j.value("pda_version", "N/A") << "\n"
                          << "• Timestamp (ISO):     " << j.value("timestamp_iso", "N/A") << "\n"
                          << "• Key Profile:         " << j.value("key_profile", "N/A") << "\n";
                if (j.contains("summary")) {
                    auto s = j["summary"];
                    std::cout << "• Final Package:       " << s.value("final_zip_path", "N/A") << "\n"
                              << "• ZIP SHA-256:         \033[1;33m" << s.value("final_zip_sha256", "N/A") << "\033[0m\n"
                              << "• Package Size:        " << s.value("final_zip_size_bytes", 0ULL) / (1024 * 1024) << " MB\n";
                }
                std::cout << "============================================================\n\n";
            } catch (...) {}
        }

        fs::path artifacts_dir = cache_dir / "artifacts";
        if (fs::exists(artifacts_dir)) {
            size_t count = 0;
            uint64_t total_size = 0;
            std::error_code ec;
            for (const auto& entry : fs::directory_iterator(artifacts_dir, ec)) {
                if (entry.is_regular_file()) {
                    count++;
                    total_size += fs::file_size(entry.path(), ec);
                    std::cout << "  " << std::left << std::setw(60) << entry.path().filename().string()
                              << " (" << fs::file_size(entry.path(), ec) / (1024 * 1024) << " MB)\n";
                }
            }
            std::cout << "\n• Total in Cache: " << count << " artifacts ("
                      << total_size / (1024 * 1024) << " MB)\n";
        } else {
            std::cout << "• No cached physical artifacts currently stored.\n";
        }
        return 0;
    }

    if (subcommand == "clean") {
        std::cout << "\033[1;33m[CACHE] Purging Ledger database...\033[0m\n";
        ledger.PurgeAll();
        std::cout << "\033[1;32m[SUCCESS] Cache completely cleaned!\033[0m\n";
        return 0;
    }

    if (!clean_node_id.empty()) {
        ledger.InvalidateNode(clean_node_id);
        ledger.InvalidateNode("step:" + clean_node_id);
        std::cout << "\033[1;33m[CACHE] Invalidated cache for node:\033[0m " << clean_node_id << "\n";
    }

    // Apply adaptive CPU/RAM resource limits and export to child processes
    auto res_profile = dsl::Doctor::DetectResources(override_jobs, override_jvm_heap_mb, ram_budget_pct);
    dsl::Doctor::ApplyToEnvironment(res_profile);
    if (!quiet) {
        dsl::Doctor::PrintResources(res_profile);
        std::cout << "\n";
    }

    if (subcommand == "recipe") {
        if (force_no_cache) {
            ledger.PurgeAll();
        }
        fs::path recipe_path = use_legacy_json
            ? (project_root / "carbon_engine" / "Carbonfile.json")
            : (project_root / "Carbonfile");
        recipe::RecipeExecutor executor(project_root, recipe_path, ledger);
        std::unordered_map<std::string, std::string> env_vars = {
            { "TARGET", target_device },
            { "TARGET_CODENAME", target_device },
            { "BOOTANIMATION_STYLE", bootanim_style },
            { "DEBLOAT_TELEMETRY", "true" }
        };

        auto res = executor.ExecuteAll(env_vars);
        if (!res) {
            std::cerr << "\033[1;31m[ERRO] " << res.error().to_string() << "\033[0m\n";
            return 1;
        }
        return 0;
    }

    // =========================================================================
    // SUBCOMMAND: BUILD
    // =========================================================================
    if (force_no_cache) {
        ledger.PurgeAll();
    }

    pipeline::PipelineConfig p_cfg;
    p_cfg.target_device = target_device;
    p_cfg.bootanim_style = bootanim_style;
    p_cfg.force_rebuild = force_no_cache;
    p_cfg.debloat_telemetry = true;

    pipeline::PipelineOrchestrator orchestrator(project_root, p_cfg);
    auto run_res = orchestrator.RunPipeline();
    if (!run_res) {
        std::cerr << "\n\033[1;31m[BUILD FAILED] " << run_res.error().to_string() << "\033[0m\n\n";
        return 1;
    }

    std::cout << "\033[1;32m[BUILD SUCCESS] Pipeline executed and verified successfully by Carbon Engine!\033[0m\n\n";
    return 0;
}
