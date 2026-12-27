#include "carbon/carbonfile.hpp"
#include "carbon/key_manager.hpp"

#include <algorithm>
#include <cstdlib>
#include <fstream>
#include <iomanip>
#include <iostream>
#include <sstream>
#include <thread>
#include <unistd.h>

namespace carbon::dsl {

namespace {

std::string trim(const std::string& s) {
    const std::string ws = " \t\r\n";
    auto start = s.find_first_not_of(ws);
    if (start == std::string::npos) return "";
    auto end = s.find_last_not_of(ws);
    return s.substr(start, end - start + 1);
}

std::vector<std::string> split_char(const std::string& s, char delim) {
    std::vector<std::string> out;
    std::stringstream ss(s);
    std::string item;
    while (std::getline(ss, item, delim)) {
        out.push_back(trim(item));
    }
    return out;
}

std::vector<std::string> split_csv(const std::string& s) {
    std::vector<std::string> out;
    for (auto& item : split_char(s, ',')) {
        if (!item.empty()) out.push_back(item);
    }
    return out;
}

bool command_exists(const std::string& cmd) {
    const char* path_env = std::getenv("PATH");
    if (!path_env) return false;
    std::stringstream ss(path_env);
    std::string dir;
    while (std::getline(ss, dir, ':')) {
        if (dir.empty()) continue;
        std::error_code ec;
        fs::path candidate = fs::path(dir) / cmd;
        if (fs::is_regular_file(candidate, ec) || fs::is_symlink(candidate, ec)) {
            if (::access(candidate.c_str(), X_OK) == 0) return true;
        }
    }
    return false;
}

// Parse optional trailing metadata tokens (uid= gid= mode= selabel=) and optional if=
// from the destination tail of a [copy] line.
void parse_copy_tail(const std::string& tail,
                     std::string& dst_out,
                     std::optional<recipe::StepMetadata>& meta_out,
                     std::string& cond_out) {
    std::string work = trim(tail);

    // Strip trailing "if=..." segment if present (when passed inline after spaces)
    std::string inline_cond;
    auto if_pos = work.find(" if=");
    if (if_pos != std::string::npos) {
        inline_cond = trim(work.substr(if_pos + 4));
        work = trim(work.substr(0, if_pos));
    }

    std::istringstream iss(work);
    std::vector<std::string> tokens;
    std::string tok;
    while (iss >> tok) tokens.push_back(tok);

    if (tokens.empty()) {
        dst_out.clear();
        if (!inline_cond.empty()) cond_out = inline_cond;
        return;
    }

    dst_out = tokens[0];
    recipe::StepMetadata meta;
    bool has_meta = false;

    for (std::size_t i = 1; i < tokens.size(); ++i) {
        const std::string& t = tokens[i];
        if (t.rfind("uid=", 0) == 0) {
            meta.uid = static_cast<uint32_t>(std::stoul(t.substr(4)));
            has_meta = true;
        } else if (t.rfind("gid=", 0) == 0) {
            meta.gid = static_cast<uint32_t>(std::stoul(t.substr(4)));
            has_meta = true;
        } else if (t.rfind("mode=", 0) == 0) {
            meta.mode = static_cast<uint32_t>(std::stoul(t.substr(5), nullptr, 8));
            has_meta = true;
        } else if (t.rfind("selabel=", 0) == 0) {
            meta.selabel = t.substr(8);
            has_meta = true;
        }
    }

    if (has_meta) meta_out = meta;
    if (!inline_cond.empty()) cond_out = inline_cond;
}

std::string slugify_key(const std::string& k) {
    std::string out;
    out.reserve(k.size());
    for (char c : k) {
        if (std::isalnum(static_cast<unsigned char>(c))) {
            out.push_back(static_cast<char>(std::tolower(static_cast<unsigned char>(c))));
        } else {
            out.push_back('_');
        }
    }
    return out;
}

void parse_module_steps(const DiscoveredModule& mod,
                        const IniDocument& doc,
                        uint32_t& step_seq,
                        std::vector<recipe::RecipeStep>& steps_out) {
    const std::string mod_category = doc.Get("module", "category", doc.Get("module", "name", mod.id));
    const std::string mod_credit = doc.Get("module", "author", "");
    const std::string mod_cond = doc.Get("module", "if", "");

    auto make_base = [&](const std::string& action, const std::string& id) {
        recipe::RecipeStep s;
        s.step_number = step_seq++;
        s.id = id;
        s.category = mod_category;
        s.credit = mod_credit;
        s.action = action;
        s.condition = mod_cond;
        return s;
    };

    // [copy]: "id | src -> dst [uid= gid= mode= selabel=] [| if=...]"
    //     or: "src -> dst [uid= gid= mode= selabel=] [| if=...]"
    if (const auto* sec = doc.FindSection("copy")) {
        std::size_t idx = 1;
        for (const auto& raw : sec->raw_lines) {
            auto parts = split_char(raw, '|');
            if (parts.empty()) continue;

            std::string id;
            std::string body;
            std::string cond = mod_cond;
            std::string cat = mod_category;

            // Pull trailing directive segments (if=..., cat=...)
            while (parts.size() > 1) {
                const std::string& last = parts.back();
                if (last.rfind("if=", 0) == 0) {
                    cond = trim(last.substr(3));
                    parts.pop_back();
                } else if (last.rfind("cat=", 0) == 0) {
                    cat = trim(last.substr(4));
                    parts.pop_back();
                } else {
                    break;
                }
            }

            if (parts.size() >= 2 && parts[0].find("->") == std::string::npos) {
                id = parts[0];
                body = parts[1];
            } else {
                id = mod.id + "_copy_" + std::to_string(idx);
                body = parts[0];
            }
            ++idx;

            auto arrow = body.find("->");
            if (arrow == std::string::npos) continue;

            std::string src = trim(body.substr(0, arrow));
            std::string tail = trim(body.substr(arrow + 2));

            recipe::RecipeStep s = make_base("fs.copy", id);
            s.category = cat;
            s.condition = cond;
            s.source = src;
            parse_copy_tail(tail, s.destination, s.metadata, s.condition);
            steps_out.push_back(std::move(s));
        }
    }

    // [delete]: "id | path [| if=...]"
    if (const auto* sec = doc.FindSection("delete")) {
        std::size_t idx = 1;
        for (const auto& raw : sec->raw_lines) {
            auto parts = split_char(raw, '|');
            if (parts.empty()) continue;

            std::string cond = mod_cond;
            std::string cat = mod_category;
            while (parts.size() > 1) {
                const std::string& last = parts.back();
                if (last.rfind("if=", 0) == 0) {
                    cond = trim(last.substr(3));
                    parts.pop_back();
                } else if (last.rfind("cat=", 0) == 0) {
                    cat = trim(last.substr(4));
                    parts.pop_back();
                } else {
                    break;
                }
            }

            std::string id;
            std::string path;
            if (parts.size() >= 2) {
                id = parts[0];
                path = parts[1];
            } else {
                id = mod.id + "_delete_" + std::to_string(idx);
                path = parts[0];
            }
            ++idx;

            recipe::RecipeStep s = make_base("fs.delete", id);
            s.category = cat;
            s.condition = cond;
            s.file = path;
            steps_out.push_back(std::move(s));
        }
    }

    // [prop]: "id | key = value [| file=...] [| if=...]"
    if (const auto* sec = doc.FindSection("prop")) {
        std::size_t idx = 1;
        for (const auto& raw : sec->raw_lines) {
            auto parts = split_char(raw, '|');
            if (parts.empty()) continue;

            std::string file = "${WORK_DIR}/system/system/build.prop";
            std::string cond = mod_cond;
            std::string cat = mod_category;
            while (parts.size() > 1) {
                const std::string& last = parts.back();
                if (last.rfind("file=", 0) == 0) {
                    file = trim(last.substr(5));
                    parts.pop_back();
                } else if (last.rfind("if=", 0) == 0) {
                    cond = trim(last.substr(3));
                    parts.pop_back();
                } else if (last.rfind("cat=", 0) == 0) {
                    cat = trim(last.substr(4));
                    parts.pop_back();
                } else {
                    break;
                }
            }

            std::string id;
            std::string kv_str;
            if (parts.size() >= 2) {
                id = parts[0];
                kv_str = parts[1];
            } else {
                id = mod.id + "_prop_" + std::to_string(idx);
                kv_str = parts[0];
            }
            ++idx;

            auto eq = kv_str.find('=');
            if (eq == std::string::npos) continue;

            recipe::RecipeStep s = make_base("prop.set", id);
            s.category = cat;
            s.condition = cond;
            s.file = file;
            s.key = trim(kv_str.substr(0, eq));
            s.value = trim(kv_str.substr(eq + 1));
            steps_out.push_back(std::move(s));
        }
    }

    // [floating_feature]: "id | KEY = VALUE [| file=...] [| if=...]"
    //                 or: "KEY = VALUE [| file=...] [| if=...]"
    if (const auto* sec = doc.FindSection("floating_feature")) {
        for (const auto& raw : sec->raw_lines) {
            auto parts = split_char(raw, '|');
            if (parts.empty()) continue;

            std::string file = "${WORK_DIR}/system/system/etc/floating_feature.xml";
            std::string cond = mod_cond;
            std::string cat = mod_category;
            while (parts.size() > 1) {
                const std::string& last = parts.back();
                if (last.rfind("file=", 0) == 0) {
                    file = trim(last.substr(5));
                    parts.pop_back();
                } else if (last.rfind("if=", 0) == 0) {
                    cond = trim(last.substr(3));
                    parts.pop_back();
                } else if (last.rfind("cat=", 0) == 0) {
                    cat = trim(last.substr(4));
                    parts.pop_back();
                } else {
                    break;
                }
            }

            std::string id;
            std::string kv_str;
            if (parts.size() >= 2) {
                id = parts[0];
                kv_str = parts[1];
            } else {
                kv_str = parts[0];
            }

            auto eq = kv_str.find('=');
            if (eq == std::string::npos) continue;

            std::string key = trim(kv_str.substr(0, eq));
            std::string val = trim(kv_str.substr(eq + 1));
            if (id.empty()) {
                id = "ff_" + slugify_key(key);
            }

            recipe::RecipeStep s = make_base("floating_feature.set", id);
            s.category = cat;
            s.condition = cond;
            s.file = file;
            s.key = key;
            s.value = val;
            steps_out.push_back(std::move(s));
        }
    }

    // [apk_patch]: "id | apk | patch [| if=...]"
    if (const auto* sec = doc.FindSection("apk_patch")) {
        for (const auto& raw : sec->raw_lines) {
            auto parts = split_char(raw, '|');
            if (parts.size() < 3) continue;

            std::string cond = mod_cond;
            std::string cat = mod_category;
            while (parts.size() > 3) {
                const std::string& last = parts.back();
                if (last.rfind("if=", 0) == 0) {
                    cond = trim(last.substr(3));
                    parts.pop_back();
                } else if (last.rfind("cat=", 0) == 0) {
                    cat = trim(last.substr(4));
                    parts.pop_back();
                } else {
                    break;
                }
            }

            recipe::RecipeStep s = make_base("apk.patch", parts[0]);
            s.category = cat;
            s.condition = cond;
            s.apk = parts[1];
            s.patch = parts[2];
            steps_out.push_back(std::move(s));
        }
    }

    // [script]: "id | executable [| arg1 | arg2 ...] [| if=...]"
    if (const auto* sec = doc.FindSection("script")) {
        for (const auto& raw : sec->raw_lines) {
            auto parts = split_char(raw, '|');
            if (parts.size() < 2) continue;

            std::string cond = mod_cond;
            std::string cat = mod_category;
            while (parts.size() > 2) {
                const std::string& last = parts.back();
                if (last.rfind("if=", 0) == 0) {
                    cond = trim(last.substr(3));
                    parts.pop_back();
                } else if (last.rfind("cat=", 0) == 0) {
                    cat = trim(last.substr(4));
                    parts.pop_back();
                } else {
                    break;
                }
            }

            recipe::RecipeStep s = make_base("script.run", parts[0]);
            s.category = cat;
            s.condition = cond;
            s.script_path = parts[1];
            for (std::size_t i = 2; i < parts.size(); ++i) {
                s.script_args.push_back(parts[i]);
            }
            steps_out.push_back(std::move(s));
        }
    }
}

void add_module_from_dir(const std::string& stage,
                         const fs::path& dir,
                         std::vector<DiscoveredModule>& out,
                         std::vector<recipe::RecipeStep>* steps_out = nullptr,
                         uint32_t* step_seq = nullptr) {
    DiscoveredModule mod;
    mod.stage = stage;
    mod.id = dir.filename().string();
    mod.path = dir;

    std::error_code ec;
    if (!fs::is_directory(dir, ec)) {
        mod.kind = ModuleKind::Missing;
        out.push_back(std::move(mod));
        return;
    }

    mod.has_customize_sh = fs::is_regular_file(dir / "customize.sh", ec);
    mod.has_disable_flag = fs::exists(dir / "disable", ec);

    fs::path cf = dir / "Carbonfile";
    if (fs::is_regular_file(cf, ec)) {
        auto parsed = CarbonfileLoader::ParseFile(cf);
        if (parsed) {
            const auto& doc = parsed.value();
            if (const auto* subdirs = doc.FindSection("subdirs")) {
                for (const auto& [_, rel] : subdirs->entries) {
                    add_module_from_dir(stage, dir / rel, out, steps_out, step_seq);
                }
                return;
            }
            std::string declared_id = doc.Get("module", "id");
            if (!declared_id.empty()) mod.id = declared_id;
            if (const auto* s = doc.FindSection("copy"))             mod.copy_ops = s->raw_lines.size();
            if (const auto* s = doc.FindSection("delete"))           mod.delete_ops = s->raw_lines.size();
            if (const auto* s = doc.FindSection("prop"))             mod.prop_ops = s->raw_lines.size();
            if (const auto* s = doc.FindSection("floating_feature")) mod.floating_feature_ops = s->raw_lines.size();
            if (const auto* s = doc.FindSection("apk_patch"))        mod.apk_patch_ops = s->raw_lines.size();
            if (const auto* s = doc.FindSection("script"))           mod.script_ops = s->raw_lines.size();
            mod.kind = mod.has_disable_flag ? ModuleKind::Disabled : ModuleKind::NativeCarbonfile;

            if (!mod.has_disable_flag && steps_out && step_seq) {
                parse_module_steps(mod, doc, *step_seq, *steps_out);
            }
            out.push_back(std::move(mod));
            return;
        }
    }

    if (mod.has_disable_flag) {
        mod.kind = ModuleKind::Disabled;
    } else if (mod.has_customize_sh) {
        mod.kind = ModuleKind::UnicaCompatScript;
    } else {
        mod.kind = ModuleKind::Missing;
    }
    out.push_back(std::move(mod));
}

} // namespace

const IniSection* IniDocument::FindSection(const std::string& name) const {
    for (const auto& sec : sections) {
        if (sec.name == name) return &sec;
    }
    return nullptr;
}

std::string IniDocument::Get(const std::string& section,
                             const std::string& key,
                             const std::string& fallback) const {
    const auto* sec = FindSection(section);
    if (!sec) return fallback;
    for (const auto& [k, v] : sec->entries) {
        if (k == key) return v;
    }
    return fallback;
}

CarbonResult<IniDocument> CarbonfileLoader::ParseFile(const fs::path& file_path) {
    std::ifstream in(file_path);
    if (!in.is_open()) {
        return CarbonError(ErrorCode::ERR_HASH_IO_ERROR, "Cannot open Carbonfile: " + file_path.string());
    }

    IniDocument doc;
    std::string line;
    std::size_t current_sec = static_cast<std::size_t>(-1);

    while (std::getline(in, line)) {
        std::string t = trim(line);
        if (t.empty() || t[0] == '#' || t[0] == ';') continue;

        if (t.front() == '[' && t.back() == ']') {
            IniSection sec;
            sec.name = trim(t.substr(1, t.size() - 2));
            doc.sections.push_back(std::move(sec));
            current_sec = doc.sections.size() - 1;
            continue;
        }

        if (current_sec == static_cast<std::size_t>(-1)) {
            IniSection sec;
            sec.name = "global";
            doc.sections.push_back(std::move(sec));
            current_sec = doc.sections.size() - 1;
        }

        doc.sections[current_sec].raw_lines.push_back(t);

        // Also populate simple key=value or src->dst lookup table
        auto eq = t.find('=');
        auto arrow = t.find("->");
        if (arrow != std::string::npos && (eq == std::string::npos || arrow < eq)) {
            doc.sections[current_sec].entries.emplace_back(trim(t.substr(0, arrow)), trim(t.substr(arrow + 2)));
        } else if (eq != std::string::npos) {
            doc.sections[current_sec].entries.emplace_back(trim(t.substr(0, eq)), trim(t.substr(eq + 1)));
        } else {
            doc.sections[current_sec].entries.emplace_back(t, "");
        }
    }

    return doc;
}

CarbonResult<RootPlan> CarbonfileLoader::LoadRoot(const fs::path& project_root) {
    fs::path root_cf = project_root / "Carbonfile";
    auto doc_res = ParseFile(root_cf);
    if (!doc_res) return doc_res.error();

    RootPlan plan;
    plan.root_doc = std::move(doc_res.value());
    plan.rom_name = plan.root_doc.Get("rom", "name", "UN1CA Carbon");
    plan.edition  = plan.root_doc.Get("rom", "edition", "IX");
    plan.version  = plan.root_doc.Get("rom", "version", "1.3");
    plan.target   = plan.root_doc.Get("rom", "target", "dm1q");
    plan.base_pda = plan.root_doc.Get("rom", "base_pda", "");
    plan.sdk      = plan.root_doc.Get("rom", "sdk", "37");

    if (const auto* order = plan.root_doc.FindSection("order")) {
        for (const auto& [stage, raw_dirs] : order->entries) {
            for (const auto& rel : split_csv(raw_dirs)) {
                add_module_from_dir(stage, project_root / rel, plan.modules);
            }
        }
    }

    return plan;
}

CarbonResult<recipe::RecipeManifest> CarbonfileLoader::BuildRecipeManifest(const fs::path& project_root) {
    fs::path root_cf = project_root / "Carbonfile";
    auto doc_res = ParseFile(root_cf);
    if (!doc_res) return doc_res.error();

    const auto& root_doc = doc_res.value();
    recipe::RecipeManifest manifest;
    manifest.project_name = root_doc.Get("rom", "name", "UN1CA Carbon") + " " + root_doc.Get("rom", "edition", "IX");
    manifest.target_device = root_doc.Get("rom", "target", "dm1q");
    manifest.engine_version = "1.0.0-PROD";

    std::vector<DiscoveredModule> modules;
    uint32_t step_seq = 1;

    if (const auto* order = root_doc.FindSection("order")) {
        for (const auto& [stage, raw_dirs] : order->entries) {
            for (const auto& rel : split_csv(raw_dirs)) {
                add_module_from_dir(stage, project_root / rel, modules, &manifest.steps, &step_seq);
            }
        }
    }

    return manifest;
}

void CarbonfileLoader::PrintPlan(const RootPlan& plan, const fs::path& project_root) {
    std::cout << "\033[1;33m[PLAN] Hierarchical Carbonfile Execution Tree\033[0m\n"
              << "• ROM:      " << plan.rom_name << " " << plan.edition << " v" << plan.version << "\n"
              << "• Target:   " << plan.target << " (SDK " << plan.sdk << ", PDA " << plan.base_pda << ")\n"
              << "• Kernel:   " << plan.root_doc.Get("kernel", "provider", "default") << "\n"
              << "• Signing:  " << plan.root_doc.Get("signing", "profile", "auto") << "\n"
              << "• OTA URL:  " << plan.root_doc.Get("ota", "manifest_url", "N/A") << "\n\n";

    std::size_t native_count = 0;
    std::size_t compat_count = 0;
    std::size_t disabled_count = 0;
    std::size_t total_steps = 0;

    std::string last_stage;
    for (const auto& m : plan.modules) {
        if (m.stage != last_stage) {
            std::cout << "\033[1;36m[" << m.stage << "]\033[0m\n";
            last_stage = m.stage;
        }
        std::string rel = fs::relative(m.path, project_root).string();
        std::string badge;
        switch (m.kind) {
            case ModuleKind::NativeCarbonfile:
                badge = "\033[1;32m[CARBONFILE]\033[0m";
                ++native_count;
                total_steps += m.total_ops();
                break;
            case ModuleKind::UnicaCompatScript:
                badge = "\033[1;34m[UN1CA-SH]  \033[0m";
                ++compat_count;
                break;
            case ModuleKind::Disabled:
                badge = "\033[1;33m[DISABLED]  \033[0m";
                ++disabled_count;
                break;
            case ModuleKind::Missing:
                badge = "\033[0;37m[CONTAINER] \033[0m";
                break;
        }
        std::cout << "  " << badge << " " << std::left << std::setw(28) << m.id << " -> " << rel;
        if (m.kind == ModuleKind::NativeCarbonfile) {
            std::cout << " (steps:" << m.total_ops()
                      << " | cp:" << m.copy_ops
                      << " rm:" << m.delete_ops
                      << " prop:" << m.prop_ops
                      << " ff:" << m.floating_feature_ops
                      << " patch:" << m.apk_patch_ops
                      << " sh:" << m.script_ops << ")";
            if (m.has_customize_sh) std::cout << " [+compat customize.sh]";
        }
        std::cout << "\n";
    }

    std::cout << "\n• Summary: " << native_count << " native Carbonfile (" << total_steps << " declarative steps), "
              << compat_count << " UN1CA customize.sh, "
              << disabled_count << " disabled.\n";
}

ResourceProfile Doctor::DetectResources(uint32_t override_jobs,
                                         uint32_t override_jvm_heap_mb,
                                         uint32_t ram_budget_pct) {
    ResourceProfile rp;
    rp.cpu_threads = std::max(1u, std::thread::hardware_concurrency());
    rp.ram_budget_pct = std::clamp(ram_budget_pct, 25u, 90u);

    std::ifstream meminfo("/proc/meminfo");
    std::string key;
    uint64_t val_kb = 0;
    std::string unit;
    while (meminfo >> key >> val_kb >> unit) {
        if (key == "MemTotal:") rp.total_ram_mb = val_kb / 1024;
        else if (key == "MemAvailable:") rp.avail_ram_mb = val_kb / 1024;
    }
    if (rp.avail_ram_mb == 0) rp.avail_ram_mb = rp.total_ram_mb / 2;

    uint64_t usable_mb = (rp.avail_ram_mb * rp.ram_budget_pct) / 100;

    if (override_jvm_heap_mb > 0) {
        rp.jvm_heap_mb = std::max(512u, override_jvm_heap_mb);
    } else if (rp.total_ram_mb >= 49152) {
        rp.jvm_heap_mb = 4096;
    } else if (rp.total_ram_mb >= 24576) {
        rp.jvm_heap_mb = 2560;
    } else if (rp.total_ram_mb >= 12288) {
        rp.jvm_heap_mb = 2048;
    } else {
        rp.jvm_heap_mb = 1536;
    }

    if (override_jobs > 0) {
        rp.max_jobs = std::max(1u, override_jobs);
    } else {
        uint64_t by_ram = std::max<uint64_t>(1, usable_mb / rp.jvm_heap_mb);
        rp.max_jobs = static_cast<uint32_t>(std::min<uint64_t>(rp.cpu_threads, by_ram));
    }
    return rp;
}

void Doctor::PrintResources(const ResourceProfile& rp) {
    std::cout << "Adaptive Resource Profile:\n"
              << "  • CPU threads:     " << rp.cpu_threads << "\n"
              << "  • RAM total/avail: " << (rp.total_ram_mb / 1024) << " GiB / " << (rp.avail_ram_mb / 1024) << " GiB\n"
              << "  • RAM budget:      " << rp.ram_budget_pct << "%\n"
              << "  • Max parallel:    " << rp.max_jobs << " job(s)\n"
              << "  • JVM heap / job:  -Xmx" << rp.jvm_heap_mb << "m\n";
}

void Doctor::ApplyToEnvironment(const ResourceProfile& rp) {
    std::string java_opts = "-Xmx" + std::to_string(rp.jvm_heap_mb) + "m";
    ::setenv("_JAVA_OPTIONS", java_opts.c_str(), 1);
    ::setenv("CARBON_MAX_JOBS", std::to_string(rp.max_jobs).c_str(), 1);
    ::setenv("CARBON_JVM_HEAP_MB", std::to_string(rp.jvm_heap_mb).c_str(), 1);
    ::setenv("CARBON_RAM_BUDGET_PCT", std::to_string(rp.ram_budget_pct).c_str(), 1);
}

int Doctor::Run(const fs::path& project_root) {
    std::cout << "\033[1;33m[DOCTOR] Checking Build Environment & Project Readiness\033[0m\n"
              << "• Project Root: " << project_root.string() << "\n\n";

    std::vector<std::string> tools = {
        "cmake", "g++", "python3", "apktool", "aapt2",
        "mkfs.erofs", "erofsfuse", "lpmake", "avbtool",
        "adb", "samloader", "llvm-objdump", "objdump"
    };

    std::cout << "Tools:\n";
    int missing = 0;
    for (const auto& t : tools) {
        if (command_exists(t)) {
            std::cout << "  \033[1;32m[OK]\033[0m      " << t << "\n";
        } else {
            std::cout << "  \033[1;31m[MISSING]\033[0m " << t << "\n";
            ++missing;
        }
    }

    std::cout << "\nProject Assets:\n";
    auto check_path = [&](const std::string& label, const fs::path& p, bool required) {
        std::error_code ec;
        bool exists = fs::exists(p, ec);
        if (exists) {
            std::cout << "  \033[1;32m[OK]\033[0m      " << label << " (" << fs::relative(p, project_root).string() << ")\n";
        } else {
            std::cout << (required ? "  \033[1;31m[MISSING]\033[0m " : "  \033[1;33m[PENDING]\033[0m ")
                      << label << " (" << fs::relative(p, project_root).string() << ")\n";
        }
    };

    auto plan_res = CarbonfileLoader::LoadRoot(project_root);
    fs::path fw_dir = project_root / (plan_res ? plan_res.value().root_doc.Get("paths", "fw_dir", "out/fw") : "out/fw");
    fs::path ota_trust = project_root / (plan_res ? plan_res.value().root_doc.Get("signing", "ota_trust", "carbon_ours/carbon_ota/ota/trust.der") : "carbon_ours/carbon_ota/ota/trust.der");

    check_path("Root Carbonfile", project_root / "Carbonfile", true);
    check_path("Extracted Firmware", fw_dir, false);
    check_path("OTA trust.der", ota_trust, false);

    security::KeyManager key_mgr(project_root);
    std::optional<fs::path> keys_dir_opt;
    if (plan_res) {
        std::string kd = plan_res.value().root_doc.Get("paths", "keys_dir");
        if (!kd.empty()) keys_dir_opt = project_root / kd;
    }
    auto key_res = key_mgr.DiscoverActiveKeys(keys_dir_opt);
    if (key_res) {
        std::string profile = (key_res.value().profile == security::KeyProfile::OFFICIAL_CARBON_KEYS)
                                  ? "OFFICIAL_CARBON_KEYS"
                                  : (key_res.value().profile == security::KeyProfile::DEVELOPER_RELEASE_KEYS
                                         ? "DEVELOPER_RELEASE_KEYS"
                                         : "AOSP_TEST_KEYS_FALLBACK");
        std::cout << "  \033[1;32m[OK]\033[0m      Signing profile: " << profile << "\n";
    } else {
        std::cout << "  \033[1;31m[MISSING]\033[0m Signing keys\n";
    }

    std::error_code ec;
    auto sp = fs::space(project_root, ec);
    if (!ec) {
        uint64_t avail_gb = sp.available / (1024ULL * 1024ULL * 1024ULL);
        std::cout << "\n• Free disk space: " << avail_gb << " GiB\n";
    }
    std::cout << "• Missing CLI tools: " << missing << "\n\n";
    PrintResources(DetectResources());
    return 0;
}

} // namespace carbon::dsl
