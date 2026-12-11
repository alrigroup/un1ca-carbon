# [CARBON ENGINE] — TECHNICAL SPECIFICATION & SOFTWARE ARCHITECTURE CONTRACT
**Canonical Document:** `specs.md`  
**Project:** Carbon Engine (Next-Generation Modular ROM Build & Pipeline Orchestrator)  
**Organization:** ALRI Development (ALRIGROUP)  
**Architecture & Systems Engineering:** AlexsAR (@alexsanderalri) & Platform Team  
**Classification:** Industrial Engineering Specification & Architecture Contract  
**Language Standard:** C++20 (ISO/IEC 14882:2020) with POSIX.1-2017 Extensions and Linux Syscalls  
**Specification Version:** 1.0.0-PROD  
**Date:** October 2026  

---

## 1. SCOPE, OBJECTIVES & NON-FUNCTIONAL REQUIREMENTS (SLOS)

### 1.1 System Mission
The **Carbon Engine** is a native mass compilation, dependency management, and input-addressed cache orchestrator (*Input-Addressed DAG Engine*), designed to replace legacy sequential Bash scripts. It serves as the core build system for **UN1CA Carbon** and any Android distribution based on ports (One UI, AOSP, PixelOS).

### 1.2 Non-Functional Requirements & Quantitative Targets (Service Level Objectives - SLOs)
* **SLO-1 (Cold Build Latency):** Full clean build (without prior cache) of all 7 logical partitions on 28-thread hardware: $\le 18 \text{ minutes}$.
* **SLO-2 (Incremental Build Latency - Single File/String):** Total rebuild duration after editing a single XML string or smali file: $\le 45 \text{ seconds}$ (compared to ~25 min on legacy scripts).
* **SLO-3 (Stat-Cache Traversal):** Full scan of 250,000 filesystem nodes for `mtime`/`inode` validation: $\le 15 \text{ milliseconds}$.
* **SLO-4 (SIMD Hashing Throughput):** In-memory SHA-256 compute throughput: $\ge 1.8 \text{ GB/s}$ per core using hardware acceleration (Intel SHA Extensions / ARMv8 Crypto Extensions).
* **SLO-5 (Transaction Reliability):** $0\%$ cache corruption in abrupt termination scenarios (`SIGINT`, `SIGKILL`, `OOM Killer`).
* **SLO-6 (Orchestrator Memory Consumption):** Own RAM memory overhead of the `carbon-engine` binary: $\le 64 \text{ MB}$ (excluding spawned child processes like Java/Apktool).

### 1.3 Target Platform
* **Host OS:** Linux (Kernel $\ge 5.10$, native support for `epoll`, `pidfd`, `renameat2`, `fallocate`).
* **Supported Architectures:** x86_64 (Intel Core 12th+ gen, AMD Zen 3+), aarch64 (ARM64 Neoverse, Apple Silicon on Linux).
* **Compilation Toolchain:** Clang $\ge 18.0$ or GCC $\ge 14.0$ with `libc++` / `libstdc++` with full support for C++20 Ranges, Concepts, Coroutines and `<filesystem>`.

---

## 2. TECHNOLOGY RATIONALE & DEPENDENCY MATRIX

### 2.1 Why C++20?
The choice of C++20 over interpreted languages (Python, Node.js) or modern alternatives (Rust, Go) is based on four rigid invariants of the project:
1. **Zero-Overhead Syscall Interface:** Direct access without FFI to critical Linux system calls (`statx(2)`, `renameat2(2)`, `clone3(2)`, `pidfd_open(2)`).
2. **Strict Memory Control on Massive Workloads:** Absence of a Garbage Collector, avoiding GC pauses during the indexing of hundreds of thousands of files.
3. **Native Interoperability with the Android Toolchain:** The AOSP/UN1CA ecosystem already depends on native C/C++ binaries (`aapt2`, `simg2img`, `mkfs.erofs`, `brotli`). C++20 allows direct static linking against these libraries when necessary.
4. **Highly Concurrent Allocation:** Transparent integration with high-performance allocators (`mimalloc` or `jemalloc`) to eliminate heap contention among 28+ worker threads.

### 2.2 Canonical External Dependencies

| Library | Minimum Version | Purpose in Carbon Engine | Technical Rationale |
| :--- | :--- | :--- | :--- |
| **SQLite3** | `3.46.0+` | Local Ledger database and Metadata Cache | WAL (Write-Ahead Logging) mode, Mmap I/O, ACID transactions with rigorous atomicity. |
| **OpenSSL / libcrypto** | `3.3.0+` | SHA-256 cryptographic hashing and X.509/PKCS#8 parsing | Assembly implementation with hardware acceleration (AVX-512 / ARM Neon). |
| **xxHash** | `0.8.2+` | Ultra-fast 64/128-bit hashing for the Stat-Cache | Speed of $\approx 15 \text{ GB/s}$ for hashing internal identifiers and path names. |
| **nlohmann/json** | `3.11.3+` | Reading and writing of `build_manifest.json` | Safe, modern, leak-free parsing for serializing forensic reports. |
| **CLI11** | `2.4.2+` | Command-Line Parser (CLI) | Header-only, strict subcommand support, typed parameter validation. |
| **spdlog + libfmt** | `1.14.0+` | High-speed structured asynchronous logging | Zero-allocation in the main loop; concurrent writing to console and log file. |
| **mimalloc** | `2.1.7+` | Global Memory Allocator | Replacement for glibc's default `malloc`; reduces fragmentation and speeds up concurrent allocations by $30\%$. |

---

## 3. BUILD SYSTEM SPECIFICATION (CMAKE & TOOLCHAIN)

The Carbon Engine is compiled with maximum static linking of third-party dependencies to guarantee that the resulting binary is portable across Linux distributions (Fedora, Ubuntu, Arch, Debian) without glibc or so-hell issues.

### 3.1 Official `CMakeLists.txt`

```cmake
cmake_minimum_required(VERSION 3.25)
project(CarbonEngine 
    VERSION 1.0.0 
    LANGUAGES C CXX
    DESCRIPTION "High-Performance Next-Generation Android ROM Build Engine"
    HOMEPAGE_URL "https://github.com/alrigroup/un1ca-carbon"
)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

# Strict Compilation Optimizations
if(CMAKE_CXX_COMPILER_ID MATCHES "Clang|GNU")
    add_compile_options(
        -Wall -Wextra -Wpedantic -Wshadow -Wconversion -Wnon-virtual-dtor
        -Wold-style-cast -Wcast-align -Wunused -Woverloaded-virtual
        -Wformat=2 -Wimplicit-fallthrough -pipe
    )
    
    # Release Flags
    set(CMAKE_CXX_FLAGS_RELEASE "-O3 -DNDEBUG -flto=thin -march=native -fno-math-errno")
    
    # Sanitizer Flags for Debug
    set(CMAKE_CXX_FLAGS_DEBUG "-O0 -g3 -fno-omit-frame-pointer -fsanitize=address,undefined")
endif()

# Public Includes
include_directories(include)

# System Package Discovery
find_package(PkgConfig REQUIRED)
find_package(OpenSSL REQUIRED)
find_package(Threads REQUIRED)

# SQLite3 with concurrency optimizations
find_package(SQLite3 REQUIRED)

# High-Performance Allocator Configuration
find_package(mimalloc QUIET)
if(mimalloc_FOUND)
    message(STATUS "Linking against mimalloc for high-performance concurrent allocation")
    set(EXTRA_ALLOCATOR_LIBS mimalloc)
    add_compile_definitions(CARBON_USE_MIMALLOC=1)
else()
    message(STATUS "mimalloc not found; using the operating system default allocator")
endif()

# Source Collection
file(GLOB_RECURSE CARBON_SOURCES 
    "src/common/*.cpp"
    "src/fingerprint/*.cpp"
    "src/dag/*.cpp"
    "src/scheduler/*.cpp"
    "src/ledger/*.cpp"
    "src/supervisor/*.cpp"
    "src/security/*.cpp"
    "src/fs/*.cpp"
    "src/cli/*.cpp"
)

# Main Executable Target
add_executable(carbon-engine src/main.cpp ${CARBON_SOURCES})

target_link_libraries(carbon-engine PRIVATE
    OpenSSL::Crypto
    SQLite::SQLite3
    Threads::Threads
    ${EXTRA_ALLOCATOR_LIBS}
    stdc++fs
)

target_include_directories(carbon-engine PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}/include
    ${CMAKE_CURRENT_SOURCE_DIR}/src
)

# Binary Install Directive
install(TARGETS carbon-engine DESTINATION bin)
```

---

## 4. LEDGER DATA SCHEMA (SQLITE SCHEMA DDL)

The cache state and the execution history are persisted in a SQLite file located at `out/.carbon_cache/ledger.db`.

### 4.1 Mandatory Pragmas Configuration
Every connection to `ledger.db` must mandatorily execute before any query:
```sql
PRAGMA journal_mode = WAL;
PRAGMA synchronous = NORMAL;
PRAGMA foreign_keys = ON;
PRAGMA mmap_size = 268435456; -- 256 MB of memory-mapped I/O
PRAGMA temp_store = MEMORY;
PRAGMA cache_size = -64000;   -- 64 MB of SQLite page cache
PRAGMA busy_timeout = 5000;   -- 5 seconds of wait before SQLITE_BUSY
```

### 4.2 Relational Table Schema (DDL)

```sql
-- Database migration version
CREATE TABLE IF NOT EXISTS schema_version (
    version_id INTEGER PRIMARY KEY,
    applied_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL
);

-- Table of Components Registered in the Build Tree
CREATE TABLE IF NOT EXISTS build_nodes (
    node_id TEXT PRIMARY KEY,               -- E.g.: "apk:SecSettings", "fs:system", "jar:services"
    layer_level INTEGER NOT NULL,            -- 0 (Base), 1 (Core JAR), 2 (Apps), 3 (Media), 4 (FS)
    description TEXT NOT NULL,              -- Human-readable label
    toolchain_signature TEXT NOT NULL       -- Hash of the compiler tool (e.g.: Apktool v2.10 SHA)
);

-- Graph Dependency Table (Directed Edges)
CREATE TABLE IF NOT EXISTS node_dependencies (
    consumer_node_id TEXT NOT NULL,         -- Dependent node (e.g.: "apk:SecSettings")
    provider_node_id TEXT NOT NULL,         -- Provider node (e.g.: "apk:framework-res")
    is_hard_dependency BOOLEAN NOT NULL DEFAULT 1,
    PRIMARY KEY (consumer_node_id, provider_node_id),
    FOREIGN KEY (consumer_node_id) REFERENCES build_nodes(node_id) ON DELETE CASCADE,
    FOREIGN KEY (provider_node_id) REFERENCES build_nodes(node_id) ON DELETE CASCADE
);

-- Historical Table of Executions and Cache Snapshots
CREATE TABLE IF NOT EXISTS execution_cache (
    node_id TEXT NOT NULL,
    input_fingerprint TEXT NOT NULL,        -- Composite SHA-256 of the inputs
    env_fingerprint TEXT NOT NULL,          -- SHA-256 of flags and environment variables
    artifact_path TEXT NOT NULL,            -- Relative path in work_dir (e.g.: "system/priv-app/SecSettings/SecSettings.apk")
    artifact_size_bytes INTEGER NOT NULL,
    artifact_sha256 TEXT NOT NULL,          -- Hash of the generated file for integrity verification
    execution_duration_ms INTEGER NOT NULL, -- Time it took to compile
    last_build_timestamp INTEGER NOT NULL,  -- Unix Epoch timestamp
    is_valid BOOLEAN NOT NULL DEFAULT 1,
    PRIMARY KEY (node_id, input_fingerprint),
    FOREIGN KEY (node_id) REFERENCES build_nodes(node_id) ON DELETE CASCADE
);

-- Table of Environment Flags and CLI Parameters
CREATE TABLE IF NOT EXISTS build_runs (
    run_id INTEGER PRIMARY KEY AUTOINCREMENT,
    start_timestamp INTEGER NOT NULL,
    finish_timestamp INTEGER,
    target_device TEXT NOT NULL,            -- E.g.: "dm1q"
    target_pda TEXT NOT NULL,               -- E.g.: "S911BXXUAZZI8"
    cli_flags_json TEXT NOT NULL,           -- Full JSON dump of the arguments passed
    total_nodes_processed INTEGER DEFAULT 0,
    nodes_cached INTEGER DEFAULT 0,
    nodes_rebuilt INTEGER DEFAULT 0,
    total_time_saved_ms INTEGER DEFAULT 0,
    exit_code INTEGER DEFAULT -1
);

-- High-Performance Indexes
CREATE INDEX IF NOT EXISTS idx_exec_lookup 
    ON execution_cache(node_id, input_fingerprint, is_valid);

CREATE INDEX IF NOT EXISTS idx_deps_consumer 
    ON node_dependencies(consumer_node_id);
```

---

## 5. COMPOSITE FINGERPRINTING ALGORITHM & SPECIFICATION

### 5.1 The Mathematical Formula of the Composite Hash
The Carbon Engine defines the uniqueness of a compilation task through an immutable signature $H_{composite}$:

$$H_{composite} = \mathcal{H}\Big( H_{tree} \parallel H_{patches} \parallel H_{script} \parallel H_{env} \parallel H_{toolchain} \Big)$$

Where:
* $\mathcal{H}$ is the cryptographic function $\text{SHA-256}$.
* $\parallel$ denotes binary concatenation without ambiguous delimiters.
* $H_{tree}$ is the ordered canonical hash of the component directory.
* $H_{patches}$ is the sequential SHA-256 hash of the linked smali/diff patch files.
* $H_{script}$ is the hash of the customization script (e.g.: `customize.sh`).
* $H_{env}$ is the canonical JSON hash (keys ordered lexicographically) of the environment variables and CLI flags.
* $H_{toolchain}$ is the SHA-256 hash of the compiler binary/JAR executed (`apktool.jar`, `aapt2`, `mkfs.erofs`).

### 5.2 The Canonical Directory Scan Procedure (Canonical Tree Hashing)
To guarantee that two different filesystems (e.g.: local ext4 vs Btrfs in a container) produce the same fingerprint over the same files, directory traversal strictly obeys the following algorithmic pseudocode routine:

```text
Procedure HashCanonicalTree(root_path):
  1. Initialize OpenSSL EVP_MD_CTX buffer for SHA-256.
  2. Collect all relative file paths inside root_path.
  3. Filter out items matching the fixed exclusion list:
     - .git/**
     - **/*.bak
     - **/*.orig
     - **/*.rej
     - **/*.tmp
     - **/.DS_Store
     - build/**
     - dist/**
  4. Sort the relative path list using strict binary ordering (strcmp / LC_ALL=C).
  5. For each relative_path in the sorted list:
     a. Run statx() to read size, permission mode and file type.
     b. Update the Hash with relative_path.
     c. Update the Hash with mode (normalized to 0755 or 0644).
     d. If it is a Symbolic Link:
        - Read the link target via readlinkat().
        - Update the Hash with the target string.
     e. If it is a Regular File:
        - Open the file with O_RDONLY | O_NOATIME.
        - Read the file in 64 KB blocks (aligned buffer).
        - For each block: EVP_DigestUpdate(ctx, buffer, bytes_read).
        - Close the file descriptor.
  6. Finalize EVP_DigestFinal_ex(ctx, digest).
  7. Return hex_string(digest).
```

---

## 6. DIRECTED ACYCLIC GRAPH (DAG) ARCHITECTURE & SCHEDULER

### 6.1 Task Node Data Model (`TaskNode`)
Each build step is represented in memory as an isolated structure with explicit contracts:

```cpp
namespace carbon::dag {

enum class NodeState : uint8_t {
    PENDING = 0,
    EVALUATING_CACHE,
    SKIPPED_CACHE_HIT,
    ENQUEUED_FOR_BUILD,
    RUNNING,
    COMPLETED_SUCCESS,
    FAILED_ABORT
};

enum class LayerLevel : uint8_t {
    LAYER_0_BASE_FIRMWARE = 0,
    LAYER_1_CORE_FRAMEWORK = 1,
    LAYER_2_SYSTEM_APPS    = 2,
    LAYER_3_MEDIA_BRANDING = 3,
    LAYER_4_FILESYSTEM_IMG = 4,
    LAYER_5_FLASHABLE_ZIP  = 5
};

struct ArtifactMetadata {
    std::string relative_path;
    uint32_t uid;
    uint32_t gid;
    uint32_t mode;
    std::string selinux_context;
    uint64_t size_bytes;
    std::string sha256_checksum;
};

class TaskNode {
public:
    std::string node_id;
    LayerLevel layer;
    std::string display_name;
    
    // Direct dependencies
    std::vector<std::string> upstream_dependencies;
    std::vector<std::string> downstream_dependents;
    
    // Input and output contracts
    std::vector<std::string> input_paths;
    std::vector<ArtifactMetadata> output_artifacts;
    std::unordered_map<std::string, std::string> environment_flags;
    
    // Execution state
    std::atomic<NodeState> state{NodeState::PENDING};
    std::string calculated_fingerprint;
    uint64_t execution_duration_ms{0};
    int exit_code{0};
    std::string error_message;
};

} // namespace carbon::dag
```

### 6.2 Topological Resolution and Cycle Detection
Before any compilation thread is launched, the graph undergoes validation through Kahn's Algorithm:
1. All nodes with in-degree zero are identified ($\text{in-degree} = 0$).
2. The nodes are processed and removed from the queue, decrementing the in-degree of their dependents.
3. If the final ordered list does not contain all registered nodes, there is a **circular dependency** in the project. The Carbon Engine aborts immediately, emitting error `E_CYCLIC_DEPENDENCY` and listing the nodes that cause the cycle.

### 6.3 The OOM Guard Mechanism (JVM Concurrency Token Bucket)
`apktool` and `aapt2` use Java virtual machines that allocate between 1.5 GB and 4 GB of Heap memory each. On a machine with 28 threads, launching 28 simultaneous `apktool b` instances would result in a consumption of $\approx 80 \text{ GB}$ of RAM, triggering the dreaded **Linux OOM Killer**.

To prevent this deterministically, the Scheduler implements a **Token-Based Load Limiter**:
* The engine calculates the actual free memory of the system via `/proc/meminfo` (`MemAvailable`).
* It defines a maximum memory quota allowed for concurrent JVM instances:
  $$\text{MaxTokens} = \min\left(\text{AvailableThreads}, \frac{\text{AvailableMemory} \times 0.70}{2048 \text{ MB}}\right)$$
* A node that is going to run `apktool b` only starts if it manages to withdraw 1 heavy execution token.
* Light pure-I/O nodes (copying prebuilts, quick smali patches with sed/python, metadata) use the normal thread queue without token restriction.

---

## 7. PROCESS SUPERVISOR SPECIFICATION (SUBPROCESS & I/O ENGINE)

### 7.1 Process Creation with Group Isolation
`ProcessSupervisor` does not use `system(3)` or `popen(3)`. It executes processes through `posix_spawn` / `fork` configured strictly with `setpgid(0, 0)`:
* Each child process receives its own Process Group ID (`PGID`).
* If the process hangs or times out, the interruption is sent to the entire process group (`kill(-pgid, SIGTERM)`), preventing zombie processes or Java child tools from getting stuck in the background.

### 7.2 Non-Blocking Asynchronous I/O with `epoll(7)`
* The supervisor creates unidirectional pipes for the subprocess's `stdout` and `stderr` with the `O_NONBLOCK` flag.
* An `epoll` descriptor monitors the arrival of data in real time.
* The data read is transmitted immediately to the Carbon Engine's central log file and to the terminal log window in a structured format.

### 7.3 Atomic Output Transactions (`AtomicFileStaging`)
To guarantee physical integrity on disk:
1. The command is instructed to generate the output in an isolated temporary directory:
   `out/.staging/<node_id>/<filename>.tmp`
2. The supervisor verifies:
   - Process return code $== 0$.
   - File size $> 0$ bytes.
   - Magic signature of the file (e.g.: PKzip magic `50 4B 03 04` for APKs and ZIPs).
3. Performs the atomic promotion via Linux syscall:
   ```c
   renameat2(AT_FDCWD, staging_path, AT_FDCWD, destination_path, 0);
   ```
4. If the process fails or is interrupted, the staging directory is purged completely. The final destination never receives incomplete files.

---

## 8. SECURITY ARCHITECTURE & KEY MANAGEMENT

### 8.1 Cryptographic Signing Standard
The Carbon Engine manages three signing profiles of the Android ecosystem:
* **`platform`:** Maximum operating system privileges (`UID 0` and `UID 1000`). Used to sign `SecSettings`, `SystemUI`, `framework-res`, `SettingsProvider`.
* **`media`:** Gallery and system media provider privileges.
* **`releasekey` / `ota`:** Signing of the final flashable ZIP package consumed by TWRP / Recovery.

### 8.2 Key Resolution Matrix
The engine adopts the following strict decision algorithm:

```text
┌────────────────────────────────────────────────────────┐
│              Check whether a CLI Flag exists           │
│                 --keys=<custom_path>                   │
└───────────────────────────┬────────────────────────────┘
                            │
               ┌────────────┴────────────┐
               ▼                         ▼
            [Exists]                [Does Not Exist]
     Load keys from            Look in:
     <custom_path>             security/keys/platform.pk8
                                          │
                             ┌────────────┴────────────┐
                             ▼                         ▼
                          [Exists]                [Does Not Exist]
                   Load keys from          Safe Fallback:
                   security/keys/          carbon_ours/security_keys/aosp_*
                   ro.build.tags =         ro.build.tags = "test-keys"
                   "release-keys"          Emit Visual Warning in the Terminal
```

### 8.3 Automatic Signature Injection into `services.jar`
In modern Samsung Android, `PackageManagerService` validates whether system apps have the same platform signature before granting privileged access.
The Carbon Engine automates the injection of the developer key:
1. Reads the active `platform.x509.pem` certificate.
2. Extracts the binary DER sequence of the certificate:
   ```bash
   CERT_DER_HEX="$(openssl x509 -in platform.x509.pem -outform DER | xxd -p -c 0)"
   ```
3. Locates in the Smali code of `services.jar` the initializer method `InstallPackageHelper`:
   ```smali
   # Replacement target
   const-string v0, "CONFIG_CUSTOM_PLATFORM_SIGNATURE"
   ```
4. Replaces the string with the actual `CERT_DER_HEX` value of the developer key.
5. **Result:** Any application modified or recompiled with the maintainer's key is accepted as legitimate by Android on the first boot.

---

## 9. SYSTEM IMAGE COMPOSER (FS COMPOSER: EROFS & BROTLI)

### 9.1 Partition Immutability Validation
An entire partition (e.g.: `vendor.img`) weighs between 2 GB and 3 GB. Recompiling and compressing an unchanged partition costs **5 to 7 minutes of CPU and disk**.
The Carbon Engine's `FsComposer` solves this at the root:
* The entire file tree of `/system`, `/vendor`, `/product`, etc., has an **Aggregate Partition Fingerprint**:
  $$H_{partition} = \mathcal{H}\left(\sum_{f \in \text{PartitionFiles}} \text{SHA256}(f) + \text{fs\_config} + \text{file\_contexts}\right)$$
* If $H_{partition}$ is identical to the previous compilation:
  - **Skips** `mkfs.erofs`.
  - **Skips** the conversion to `.new.dat`.
  - **Skips** the multi-threaded Brotli compression (`.new.dat.br`).
  - Reuses the pre-existing transfer blocks. Time spent on the partition: **0.00 seconds**.

### 9.2 Multi-Core Optimization of Brotli Compression
When a partition actually needs to be recompiled:
* The Carbon Engine implements concurrent block compression (Chunked Multi-Stream Compression).
* The `.new.dat` file is sliced into logical blocks proportional to the number of available threads (e.g.: 28 chunks on the current hardware).
* Each thread compresses its chunk with quality level `brotli -q 6` (a perfect balance between compression ratio and decompression speed in TWRP).
* The compressed streams are linked sequentially into the final `.new.dat.br` file.

---

## 10. C++20 PROGRAMMING INTERFACES (HEADER SPECIFICATIONS)

Below are the formal software contracts that the engineering team must implement.

### 10.1 `include/carbon/fingerprint.hpp`
```cpp
#pragma once
#include <string>
#include <vector>
#include <unordered_map>
#include <filesystem>
#include "carbon/error.hpp"

namespace carbon::fingerprint {

struct StatMetadata {
    uint64_t inode;
    uint64_t size_bytes;
    int64_t  mtime_seconds;
    int64_t  mtime_nanoseconds;
    uint32_t permissions_mode;
};

class InputHasher {
public:
    explicit InputHasher(std::filesystem::path root_directory);
    ~InputHasher();

    // Ultra-fast metadata hashing (Tier 1)
    CarbonResult<std::string> ComputeStatHash(const std::vector<std::string>& exclusions = {});

    // Full cryptographic content hashing (Tier 2 - SHA-256)
    CarbonResult<std::string> ComputeDeepContentHash(const std::vector<std::string>& exclusions = {});

    // Adds command-line flags or environment variables to the composite hash
    void AppendEnvironmentVariable(const std::string& key, const std::string& value);
    void AppendToolchainChecksum(const std::string& tool_name, const std::string& sha256_hex);

    // Returns the final composite fingerprint
    std::string FinalizeCompositeFingerprint();

private:
    struct Impl;
    std::unique_ptr<Impl> pimpl_;
};

} // namespace carbon::fingerprint
```

### 10.2 `include/carbon/dag.hpp`
```cpp
#pragma once
#include <string>
#include <vector>
#include <memory>
#include <functional>
#include "carbon/error.hpp"

namespace carbon::dag {

class DependencyGraph {
public:
    DependencyGraph();
    ~DependencyGraph();

    // Adds a node to the graph
    CarbonResult<void> RegisterNode(std::shared_ptr<TaskNode> node);

    // Creates a dependency edge (consumer depends on provider)
    CarbonResult<void> AddDependency(const std::string& consumer_id, 
                                     const std::string& provider_id, 
                                     bool is_hard_dependency = true);

    // Runs Kahn's algorithm and returns the topological execution order
    CarbonResult<std::vector<std::shared_ptr<TaskNode>>> ResolveTopologicalOrder();

    // Cascades invalidation to all descendant nodes of a node that changed
    void InvalidateDownstreamCascade(const std::string& changed_node_id);

    // Returns all nodes ready for immediate execution (in-degree zero)
    std::vector<std::shared_ptr<TaskNode>> GetExecutableNodes();

private:
    struct Impl;
    std::unique_ptr<Impl> pimpl_;
};

} // namespace carbon::dag
```

### 10.3 `include/carbon/scheduler.hpp`
```cpp
#pragma once
#include <thread>
#include <vector>
#include <queue>
#include <mutex>
#include <condition_variable>
#include "carbon/dag.hpp"

namespace carbon::scheduler {

struct SchedulerConfig {
    uint32_t max_concurrency_threads{std::thread::hardware_concurrency()};
    uint64_t max_jvm_memory_mb{16384}; // Total limit for Java processes
    uint32_t jvm_token_capacity{4};    // Maximum simultaneous heavy apktool instances
};

class WorkStealingScheduler {
public:
    explicit WorkStealingScheduler(SchedulerConfig config);
    ~WorkStealingScheduler();

    // Starts graph execution in parallel
    CarbonResult<void> ExecuteGraph(std::shared_ptr<dag::DependencyGraph> graph,
                                    std::function<void(const std::string& node_id, float progress)> progress_callback);

    // Heavy token control for Java/Apktool processes
    bool TryAcquireJvmToken(uint32_t timeout_ms = 10000);
    void ReleaseJvmToken();

    // Immediately interrupts all threads (used on fatal error or SIGINT)
    void RequestEarlyAbort();

private:
    struct Impl;
    std::unique_ptr<Impl> pimpl_;
};

} // namespace carbon::scheduler
```

### 10.4 `include/carbon/ledger.hpp`
```cpp
#pragma once
#include <string>
#include <optional>
#include "carbon/error.hpp"

namespace carbon::ledger {

struct CacheRecord {
    std::string node_id;
    std::string input_fingerprint;
    std::string artifact_path;
    uint64_t artifact_size;
    std::string artifact_sha256;
    uint64_t execution_duration_ms;
    int64_t timestamp_epoch;
};

class SqliteLedger {
public:
    explicit SqliteLedger(const std::filesystem::path& database_path);
    ~SqliteLedger();

    CarbonResult<void> InitializeDatabase();

    // Queries whether a task already has a valid cached result
    CarbonResult<std::optional<CacheRecord>> QueryCache(const std::string& node_id, 
                                                        const std::string& input_fingerprint);

    // Records the success of a freshly compiled task
    CarbonResult<void> CommitExecution(const CacheRecord& record);

    // Explicitly invalidates cache entries
    CarbonResult<void> InvalidateNode(const std::string& node_id);
    CarbonResult<void> PurgeAll();

    // Starts and ends a build session
    CarbonResult<int64_t> BeginBuildRun(const std::string& target_device, const std::string& flags_json);
    CarbonResult<void> CompleteBuildRun(int64_t run_id, int exit_code, uint64_t time_saved_ms);

private:
    struct Impl;
    std::unique_ptr<Impl> pimpl_;
};

} // namespace carbon::ledger
```

### 10.5 `include/carbon/supervisor.hpp`
```cpp
#pragma once
#include <string>
#include <vector>
#include <chrono>
#include "carbon/error.hpp"

namespace carbon::supervisor {

struct CommandSpec {
    std::string executable_path;
    std::vector<std::string> arguments;
    std::filesystem::path working_directory;
    std::unordered_map<std::string, std::string> environment_overrides;
    std::chrono::milliseconds timeout{std::chrono::minutes(15)};
};

struct ExecutionOutput {
    int exit_code;
    std::string standard_output;
    std::string standard_error;
    std::chrono::milliseconds elapsed_time;
};

class ProcessSupervisor {
public:
    ProcessSupervisor();
    ~ProcessSupervisor();

    // Runs a command asynchronously with epoll and pipe monitoring
    CarbonResult<ExecutionOutput> ExecuteSynchronous(const CommandSpec& spec);

    // Creation and promotion of atomic files
    static CarbonResult<void> AtomicRename(const std::filesystem::path& source_tmp, 
                                           const std::filesystem::path& final_destination);

private:
    struct Impl;
    std::unique_ptr<Impl> pimpl_;
};

} // namespace carbon::supervisor
```

### 10.6 `include/carbon/key_manager.hpp`
```cpp
#pragma once
#include <string>
#include <filesystem>
#include "carbon/error.hpp"

namespace carbon::security {

enum class KeyProfile : uint8_t {
    DEVELOPER_RELEASE_KEYS = 0,
    OFFICIAL_CARBON_KEYS = 1,
    AOSP_TEST_KEYS_FALLBACK = 2
};

struct KeyBundle {
    KeyProfile profile;
    std::filesystem::path platform_pk8;
    std::filesystem::path platform_pem;
    std::filesystem::path ota_pk8;
    std::filesystem::path ota_pem;
    std::string platform_der_hex;
};

class KeyManager {
public:
    explicit KeyManager(std::filesystem::path project_root);
    ~KeyManager();

    // Locates and determines the keys to be used
    CarbonResult<KeyBundle> DiscoverActiveKeys(const std::optional<std::filesystem::path>& custom_keys_dir = std::nullopt);

    // Generates a new RSA 4096-bit key pair in the Android standard
    CarbonResult<void> GenerateNewKeyPair(const std::filesystem::path& output_dir, 
                                         const std::string& organization_name, 
                                         const std::string& common_name);

    // Injects the active key directly into the Smali bytecode of services.jar
    CarbonResult<void> InjectPlatformSignature(const std::filesystem::path& decoded_services_dir, 
                                              const std::string& platform_der_hex);

private:
    struct Impl;
    std::unique_ptr<Impl> pimpl_;
};

} // namespace carbon::security
```

### 10.7 `include/carbon/recipe.hpp` (The Declarative Recipe Engine)
```cpp
#pragma once
#include <string>
#include <vector>
#include <filesystem>
#include <optional>
#include "carbon/common.hpp"
#include "carbon/ledger.hpp"

namespace carbon::recipe {

struct StepMetadata {
    uint32_t uid{0};
    uint32_t gid{0};
    uint32_t mode{0644};
    std::string selabel{"u:object_r:system_file:s0"};
};

struct RecipeStep {
    uint32_t step_number{0};
    std::string id;
    std::string category;
    std::string description;
    std::string credit;
    std::string action;

    std::string source;
    std::string destination;
    std::string file;
    std::string key;
    std::string value;
    std::string search_pattern;
    std::string replace_pattern;
    std::string script_path;
    std::vector<std::string> script_args;
    std::string condition;
    std::string apk;
    std::string patch;

    std::optional<StepMetadata> metadata;
};

struct RecipeManifest {
    std::string project_name{"UN1CA Carbon IX"};
    std::string target_device{"dm1q"};
    std::string engine_version{"1.0.0-PROD"};
    std::vector<RecipeStep> steps;
};

class RecipeExecutor {
public:
    explicit RecipeExecutor(fs::path project_root, fs::path recipe_file, ledger::SqliteLedger& ledger);
    ~RecipeExecutor();

    CarbonResult<RecipeManifest> LoadRecipe();
    CarbonResult<void> ExecuteAll(const std::unordered_map<std::string, std::string>& env_vars);
    CarbonResult<bool> ExecuteStep(const RecipeStep& step, const std::unordered_map<std::string, std::string>& env_vars);

private:
    fs::path project_root_;
    fs::path recipe_file_;
    ledger::SqliteLedger& ledger_;

    CarbonResult<void> ActionFsCopy(const RecipeStep& step);
    CarbonResult<void> ActionFsDelete(const RecipeStep& step);
    CarbonResult<void> ActionPropSet(const RecipeStep& step);
    CarbonResult<void> ActionFloatingFeatureSet(const RecipeStep& step);
    CarbonResult<void> ActionSmaliPatch(const RecipeStep& step);
    CarbonResult<void> ActionScriptRun(const RecipeStep& step);
    CarbonResult<void> ActionApkPatch(const RecipeStep& step);
};

} // namespace carbon::recipe
```

---

## 11. ERROR SYSTEM & FORENSIC DIAGNOSTIC CODES

The Carbon Engine uses a monadic result-type class `CarbonResult<T>` inspired by the `std::expected` pattern (C++23) and Rust's `Result<T, E>`, eliminating uncontrolled exceptions in compilation threads.

### 11.1 Standardized Error Code Table

| Enum Code | Numeric Value | Category | Description / Corrective Action |
| :--- | :--- | :--- | :--- |
| `E_SUCCESS` | `0` | Success | Operation completed successfully. |
| `E_STAT_SCAN_FAILED` | `101` | Fingerprint | `statx` syscall failure when reading file metadata. |
| `E_HASH_IO_ERROR` | `102` | Fingerprint | File disappeared or block read error during SHA-256. |
| `E_CYCLE_DETECTED` | `201` | DAG | Circular dependency detected between compilation nodes. |
| `E_NODE_NOT_FOUND` | `202` | DAG | Reference to a nonexistent node in the task graph. |
| `E_JVM_TOKEN_TIMEOUT`| `301` | Scheduler | Timeout while waiting for a JVM memory token. |
| `E_SUBPROCESS_FAIL` | `302` | Supervisor | The compiler command returned a non-zero exit code. |
| `E_SUBPROCESS_TIMEOUT`| `303`| Supervisor | The process exceeded the configured time limit and was aborted. |
| `E_ATOMIC_RENAME_FAIL`| `304`| Supervisor | Failure to promote the temporary file via `renameat2`. |
| `E_SQLITE_ERROR` | `401` | Ledger | Error executing an SQL statement or database corruption. |
| `E_KEY_INVALID` | `501` | Security | Malformed/invalid PKCS#8 private key or X.509 certificate. |
| `E_EROFS_BUILD_FAIL` | `601` | Filesystem | Failure in the `mkfs.erofs` tool when building the partition image. |
| `E_BROTLI_FAIL` | `602` | Filesystem | Stream error during the compression of `.new.dat.br` blocks. |
| `E_SUPER_OVERFLOW` | `603` | Filesystem | Total size of the partitions exceeds the device's physical `super` partition. |

---

## 12. COMMAND-LINE INTERFACE SPECIFICATION (CLI)

The compiled binary executable is named `carbon-engine` and exposes the following command tree:

```text
USAGE:
  carbon-engine [SUBCOMMAND] [OPTIONS]

SUBCOMMANDS:
  build       Starts the ROM compilation pipeline (default)
  clean       Clears temporary artifacts and/or the cache database
  keys        Cryptographic key management and generation wizard
  inspect     Inspects the cache, fingerprints and component history
  diff        Compares the current tree with the fingerprint of the last build

OPTIONS OF THE 'build' SUBCOMMAND:
  -t, --target <device>        Sets the codename of the target device (default: "dm1q")
  -j, --jobs <n>               Sets the number of parallel threads (default: CPU Cores)
  --keys <path>                Custom path for private signing keys
  --clean-node <node_id>       Forces invalidation and recompilation of a specific node
  --no-cache                   Completely disables the cache (forces a cold build from scratch)
  --dry-run                    Computes fingerprints and shows actions without running commands
  --bootanim <carbon|rezoss>   Sets the factory default boot animation (default: carbon)
  --telemetry-debloat <bool>   Enables or disables the telemetry debloat module (default: true)
  --manifest-out <path>        Custom path for writing build_manifest.json

OPTIONS OF THE 'keys' SUBCOMMAND:
  --generate                   Triggers the interactive key generation wizard
  --out <dir>                  Destination directory for the newly generated keys
  --org <name>                 Organization Name (e.g.: "ALRI Development")
  --cn <name>                  Certificate Common Name (e.g.: "AlexsAR")
```

---

## 13. FORMAL BUILD MANIFEST SCHEMA (`build_manifest.json`)

Every compilation generates and preserves the `out/build_manifest.json` file, structured according to the following JSON schema specification:

```json
{
  "$schema": "https://json-schema.org/draft/2020-12/schema",
  "title": "CarbonEngineBuildManifest",
  "type": "object",
  "required": [
    "engine_version",
    "build_run_id",
    "timestamp_iso",
    "target_device",
    "pda_version",
    "key_profile",
    "summary",
    "layers"
  ],
  "properties": {
    "engine_version": { "type": "string", "example": "1.0.0-PROD" },
    "build_run_id": { "type": "integer", "example": 42 },
    "timestamp_iso": { "type": "string", "format": "date-time" },
    "target_device": { "type": "string", "example": "dm1q" },
    "pda_version": { "type": "string", "example": "S911BXXUAZZI8" },
    "key_profile": { "type": "string", "enum": ["DEVELOPER_RELEASE_KEYS", "OFFICIAL_CARBON_KEYS", "AOSP_TEST_KEYS_FALLBACK"] },
    "summary": {
      "type": "object",
      "properties": {
        "total_nodes": { "type": "integer" },
        "nodes_cached": { "type": "integer" },
        "nodes_rebuilt": { "type": "integer" },
        "wall_time_ms": { "type": "integer" },
        "time_saved_ms": { "type": "integer" },
        "cache_hit_ratio": { "type": "number", "minimum": 0.0, "maximum": 1.0 }
      }
    },
    "layers": {
      "type": "array",
      "items": {
        "type": "object",
        "properties": {
          "layer_level": { "type": "integer" },
          "layer_name": { "type": "string" },
          "nodes": {
            "type": "array",
            "items": {
              "type": "object",
              "properties": {
                "node_id": { "type": "string" },
                "status": { "type": "string", "enum": ["CACHE_HIT", "REBUILT", "FAILED", "SKIPPED"] },
                "input_fingerprint": { "type": "string" },
                "output_sha256": { "type": "string" },
                "execution_duration_ms": { "type": "integer" },
                "artifacts": {
                  "type": "array",
                  "items": { "type": "string" }
                }
              }
            }
          }
        }
      }
    }
  }
}
```

---

## 14. THREE-PHASE IMPLEMENTATION ROADMAP

The transition from the current Bash infrastructure to the native `carbon-engine` engine will be executed in a strictly modular fashion:

```
┌────────────────────────────────────────────────────────┐
│  PHASE 1: The Smart Cache Wrapper (Hybrid)             │
│  - Carbon Engine binary runs in C++ only:              │
│    * Stat-Cache and SHA-256 Fingerprinting             │
│    * Per-APK cache (SecSettings, etc.)                 │
│  - make_carbon.sh consumes the cache by calling it.    │
│  - Expected time reduction: from 25 min to 8 min.      │
└───────────────────────────┬────────────────────────────┘
                            │
┌───────────────────────────┴────────────────────────────┐
│  PHASE 2: Partition Orchestration & Concurrent Brotli  │
│  - Carbon Engine takes over Layers 4 and 5:            │
│    * Detection of unchanged partitions (skip EROFS)    │
│    * Multithreaded parallel Brotli compression         │
│  - Expected time reduction: from 8 min to 2 min.       │
└───────────────────────────┬────────────────────────────┘
                            │
┌───────────────────────────┴────────────────────────────┐
│  PHASE 3: Complete Autonomous Native Engine            │
│  - Carbon Engine takes over the Complete Graph (DAG).  │
│  - Eliminates legacy sequential calls in make_rom.sh.  │
│  - Incremental compilation completed in: < 60 seconds. │
└────────────────────────────────────────────────────────┘
```

---

## 15. TEST PLAN & CONTINUOUS VERIFICATION PROTOCOL

The Carbon Engine is accompanied by an automated stress and compliance test suite before each version release:

### 15.1 Cryptographic Determinism Test (Bit-for-Bit Determinism)
```bash
# Runs two consecutive identical builds from scratch
carbon-engine build --target=dm1q --out=/tmp/build_A
carbon-engine build --target=dm1q --out=/tmp/build_B

# Validates whether the hashes of the final files are 100% identical
sha256sum /tmp/build_A/UN1CA_Carbon_IX_1.0_dm1q_ZZI8.zip
sha256sum /tmp/build_B/UN1CA_Carbon_IX_1.0_dm1q_ZZI8.zip
# Acceptance Criteria: Hashes must match exactly.
```

### 15.2 Fault Injection and Abrupt Interruption Test (`Fault Injection`)
```bash
# Starts the build in the background
carbon-engine build --target=dm1q &
PID=$!

# Waits until reaching the heaviest APK write phase (SecSettings)
sleep 45

# Sends a violent, unhandleable interruption
kill -9 $PID

# Immediately runs a new build
carbon-engine build --target=dm1q
# Acceptance Criteria:
# 1. The SQLite database must not report corruption (PRAGMA integrity_check == OK).
# 2. No orphan .tmp file may be linked as if it were valid.
# 3. The build completes successfully from the recovery point.
```

### 15.3 Selective Cache Invalidation Test (Single-Node Invalidation)
```bash
# Modifies a string in SecSettings
echo "<!-- test comment -->" >> carbon_ours/branding_settings/SecSettings.apk/res/values/strings.xml

# Runs an incremental build while monitoring time
time carbon-engine build --target=dm1q
# Acceptance Criteria:
# - Only SecSettings.apk and system.img must be rebuilt.
# - vendor.img, product.img, odm.img, etc., must record CACHE_HIT (0.00s).
# - Total execution time: < 45 seconds.
```

---

## 16. IMPLEMENTATION ACCEPTANCE CRITERIA

1. **Absolute Functional Parity:** The final `.zip` file produced by `carbon-engine` must be bit-for-bit compatible with the TWRP installer and boot the operating system with the same behavior as the original pipeline.
2. **Cache Determinism:** Two consecutive executions of `carbon-engine build` with no changes to the source files must result in **$100\%$ Cache HIT** and finish in less than **15 seconds**.
3. **Security Isolation:** No private key provided in `security/keys/` may leak into logs, public manifests, or repository artifacts.
4. **Failure Resilience:** Interrupting the compilation with `SIGINT` (`Ctrl+C`) at any instant of execution must not corrupt the `ledger.db` database nor leave usable partial files in the build tree.

---
*End of the Technical Specification `specs.md` — Approved for Implementation by the ALRIGROUP Platform Team.*
