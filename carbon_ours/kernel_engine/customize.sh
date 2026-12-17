#!/usr/bin/env bash
#
# Copyright (c) 2026 ALRIGROUP and its affiliates.
# Engineered and maintained by ALRI Development.
#
# This code is licensed under the ARGLP - ALRI GROUP LICENSE PERMISSIVE
# found in the LICENSE file in the root directory of this source tree
# and at: https://github.com/alrigroup/licenses
#
# Applied by scripts/internal/apply_modules.sh during make_rom.
SKIPUNZIP=1

if [ "$TARGET_CODENAME" != "dm1q" ]; then
    LOG "- Skipping Carbon Kernel Engine (target is not dm1q: ${TARGET_CODENAME:-unknown})"
    return 0 2>/dev/null || exit 0
fi

# Select kernel provider:
#   - "gorhanhee" (default): GoRhanHee 5.15.220 + SUSFS + vendor_boot/vendor_dlkm/system_dlkm
#   - "s23-ksu-next": Rezoss-Reza/s23-ksu-next GKI 5.15.226+ Image.gz + KernelSU-Next LKM (init_boot)
KERNEL_PROVIDER="${CARBON_KERNEL_PROVIDER:-gorhanhee}"

# Locate magiskboot
MAGISKBOOT=""
for candidate in \
    "$MODPATH/tools/magiskboot" \
    "$SRC_DIR/prebuilts/tools/linux-x86/magiskboot" \
    "$TOOLS_DIR/bin/magiskboot" \
    "$(command -v magiskboot 2>/dev/null || true)"; do
    if [ -n "$candidate" ] && [ -x "$candidate" ]; then
        MAGISKBOOT="$(realpath "$candidate")"
        break
    fi
done

_CARBON_APPLY_S23_KSU_NEXT() (
    local CACHE_DIR="$MODPATH/ksu-next"
    local KERNEL_VERSION KERNEL_ASSET KERNEL_ZIP TMP_DIR KSU_KSUD KSU_MODULE
    local -a KERNEL_ZIPS PATCHED_IMAGES

    [ -d "$CACHE_DIR" ] || {
        LOGE "s23-ksu-next cache directory not found: $CACHE_DIR"
        return 1
    }
    [ -n "$MAGISKBOOT" ] && [ -x "$MAGISKBOOT" ] || {
        LOGE "magiskboot binary not found; required for s23-ksu-next boot.img repack"
        return 1
    }
    if [ "$(uname -m)" != "x86_64" ]; then
        LOGE "Cached ksud and magiskboot require an x86_64 build host"
        return 1
    fi

    if [ "${CARBON_KERNEL_OFFLINE:-false}" != "true" ]; then
        python3 "$CACHE_DIR/update.py" "$CACHE_DIR" || {
            LOGE "Invalid KernelSU-Next cache/version configuration"
            return 1
        }
    fi

    KERNEL_VERSION="$(sed -n 's/^kernel=//p' "$CACHE_DIR/version" | tr -d '\r')"
    KERNEL_VERSION="${KERNEL_VERSION#5.15.}"
    if [[ ! "$KERNEL_VERSION" =~ ^[0-9]+$ ]]; then
        LOGE "Invalid cached s23-ksu-next kernel version: $KERNEL_VERSION"
        return 1
    fi

    KERNEL_ASSET="$(sed -n 's/^kernel_asset=//p' "$CACHE_DIR/version" | tr -d '\r')"
    if [ -n "$KERNEL_ASSET" ]; then
        if [[ "$KERNEL_ASSET" != "${KERNEL_ASSET##*/}" || "$KERNEL_ASSET" != common-5.15."$KERNEL_VERSION"-*.zip || ! -f "$CACHE_DIR/$KERNEL_ASSET" ]]; then
            LOGE "Invalid selected s23-ksu-next kernel asset: $KERNEL_ASSET"
            return 1
        fi
        KERNEL_ZIPS=("$CACHE_DIR/$KERNEL_ASSET")
    else
        mapfile -t KERNEL_ZIPS < <(find "$CACHE_DIR" -maxdepth 1 -type f -name "common-5.15.${KERNEL_VERSION}-*.zip" | sort)
    fi
    if [ "${#KERNEL_ZIPS[@]}" -ne 1 ]; then
        LOGE "Expected exactly one cached kernel ZIP for 5.15.$KERNEL_VERSION"
        return 1
    fi
    KERNEL_ZIP="${KERNEL_ZIPS[0]}"

    TMP_DIR="$(mktemp -d "${TMP_DIR:-/tmp}/s23_ksu_next.XXXXXX")" || return 1
    trap 'rm -rf -- "$TMP_DIR"' EXIT

    python3 - "$CACHE_DIR" "$KERNEL_ZIP" <<'PY_CACHE' || return 1
import importlib.util
from pathlib import Path
import sys
sys.dont_write_bytecode = True
cache = Path(sys.argv[1])
spec = importlib.util.spec_from_file_location('ksu_update', cache / 'update.py')
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)
module.validate(Path(sys.argv[2]), 'Image.gz')
for name, member in module.ARTIFACTS.items():
    module.validate(cache / (name + '.zip'), member)
PY_CACHE

    cp -f "$MAGISKBOOT" "$TMP_DIR/magiskboot" || return 1
    chmod +x "$TMP_DIR/magiskboot" || return 1
    unzip -p "$KERNEL_ZIP" Image.gz > "$TMP_DIR/replacement-kernel" || return 1

    KSU_KSUD="$TMP_DIR/ksud"
    KSU_MODULE="$TMP_DIR/android13-5.15_kernelsu.ko"
    unzip -p "$CACHE_DIR/ksud-x86_64-unknown-linux-musl.zip" x86_64-unknown-linux-musl/release/ksud > "$KSU_KSUD" || return 1
    unzip -p "$CACHE_DIR/aarch64-android13-5.15-ksu-lkm.zip" android13-5.15_kernelsu.ko > "$KSU_MODULE" || return 1
    chmod +x "$KSU_KSUD" || return 1
    "$KSU_KSUD" --help >/dev/null || return 1

    [ -f "$WORK_DIR/kernel/boot.img" ] || {
        LOGE "Target boot.img not found at $WORK_DIR/kernel/boot.img"
        return 1
    }
    [ -f "$WORK_DIR/kernel/init_boot.img" ] || {
        LOGE "Target init_boot.img not found at $WORK_DIR/kernel/init_boot.img"
        return 1
    }

    # Note: common-5.15.*.zip ships dm3q driver/*.ko (Kiwi WCN7850) which are
    # intentionally NOT injected on dm1q (stock qca6490); GKI KMI uses stock DLKMs.
    LOG "- Replacing boot.img kernel with $(basename "$KERNEL_ZIP")"
    cp -f "$WORK_DIR/kernel/boot.img" "$TMP_DIR/boot.img" || return 1
    (
        cd "$TMP_DIR" || exit 1
        ./magiskboot unpack -n -h boot.img || exit 1
        cp -f replacement-kernel kernel || exit 1
        PATCHVBMETAFLAG=false ./magiskboot repack boot.img new-boot.img || exit 1
        [ -s new-boot.img ] || exit 1
        cp -f new-boot.img "$WORK_DIR/kernel/boot.img" || exit 1
    ) || return 1

    mkdir -p "$TMP_DIR/ksu" || return 1
    cp -f "$WORK_DIR/kernel/init_boot.img" "$TMP_DIR/ksu/init_boot.img" || return 1
    (
        cd "$TMP_DIR/ksu" || exit 1
        LOG "- Patching init_boot.img with KernelSU-Next $(sed -n 's/^ksu-next-CI=//p' "$CACHE_DIR/version" | tr -d '\r')"
        "$KSU_KSUD" boot-patch -b init_boot.img --module "$KSU_MODULE" --kmi android13-5.15 || exit 1
        mapfile -t PATCHED_IMAGES < <(find . -maxdepth 1 -type f -name '*.img' ! -name init_boot.img)
        if [ "${#PATCHED_IMAGES[@]}" -ne 1 ] || [ ! -s "${PATCHED_IMAGES[0]}" ]; then
            LOGE "Expected exactly one newly patched init_boot image"
            exit 1
        fi
        cp -f "${PATCHED_IMAGES[0]}" "$WORK_DIR/kernel/init_boot.img" || exit 1
        cmp -s "${PATCHED_IMAGES[0]}" "$WORK_DIR/kernel/init_boot.img" || exit 1
    ) || return 1

    LOG "  ✔ s23-ksu-next Image.gz and KernelSU-Next LKM applied (SHA-256 init_boot: $(sha256sum "$WORK_DIR/kernel/init_boot.img" | cut -d ' ' -f 1))"
    return 0
)

case "$KERNEL_PROVIDER" in
    s23-ksu-next)
        LOG_STEP_IN "- Integrating Rezoss s23-ksu-next GKI Kernel + KernelSU-Next LKM for dm1q"
        _CARBON_APPLY_S23_KSU_NEXT || ABORT "Failed to integrate s23-ksu-next kernel"
        LOG_STEP_OUT
        LOG "✔ s23-ksu-next Kernel integrated successfully for dm1q."
        return 0 2>/dev/null || exit 0
        ;;
    gorhanhee)
        ;;
    *)
        ABORT "Unsupported CARBON_KERNEL_PROVIDER: $KERNEL_PROVIDER (expected gorhanhee or s23-ksu-next)"
        ;;
esac

LOG_STEP_IN "- Integrating GoRhanHee Kernel (Linux 5.15.220 + KernelSU-Next + SUSFS) for Galaxy S23 (dm1q)"

GORHANHEE_DIR="$SRC_DIR/carbon_ours/kernel_gorhanhee"
[ -d "$GORHANHEE_DIR" ] || ABORT "GoRhanHee kernel directory not found: $GORHANHEE_DIR"

IMAGE_SRC="$GORHANHEE_DIR/Image"
VENDOR_DLKM_SRC="$GORHANHEE_DIR/vendor_dlkm.img"
SYSTEM_DLKM_SRC="$GORHANHEE_DIR/system_dlkm.img"
RAMDISK_MODULES_SRC="$GORHANHEE_DIR/sm8550_ramdisk/ramdisk/lib/modules"

# Ensure all assets are extracted
if [ ! -f "$IMAGE_SRC" ] || [ ! -f "$VENDOR_DLKM_SRC" ] || [ ! -f "$SYSTEM_DLKM_SRC" ] || [ ! -d "$RAMDISK_MODULES_SRC" ]; then
    if [ -f "$GORHANHEE_DIR/GoRhanHee_Kernel.zip" ]; then
        LOG "- Extracting missing GoRhanHee assets from zip..."
        unzip -qo "$GORHANHEE_DIR/GoRhanHee_Kernel.zip" -d "$GORHANHEE_DIR" "Image" "vendor_dlkm.img" "system_dlkm.img" "sm8550_ramdisk/*" || ABORT "Failed to extract GoRhanHee assets from zip"
    else
        ABORT "Missing GoRhanHee assets and GoRhanHee_Kernel.zip not found in $GORHANHEE_DIR"
    fi
fi

[ -f "$IMAGE_SRC" ] || ABORT "GoRhanHee Image not found at $IMAGE_SRC"
[ -f "$VENDOR_DLKM_SRC" ] || ABORT "GoRhanHee vendor_dlkm.img not found at $VENDOR_DLKM_SRC"
[ -f "$SYSTEM_DLKM_SRC" ] || ABORT "GoRhanHee system_dlkm.img not found at $SYSTEM_DLKM_SRC"
[ -d "$RAMDISK_MODULES_SRC" ] || ABORT "GoRhanHee ramdisk modules not found at $RAMDISK_MODULES_SRC"

mkdir -p "${TMP_DIR:-/tmp}"
ENGINE_TMP="$(mktemp -d "${TMP_DIR:-/tmp}/kernel_engine.XXXXXX")"

# =============================================================================
# 1. REPACK BOOT.IMG WITH GORHANHEE IMAGE
# =============================================================================
TARGET_BOOT="$WORK_DIR/kernel/boot.img"
if [ -f "$TARGET_BOOT" ]; then
    LOG "- Repacking boot.img with GoRhanHee Linux 5.15.220 kernel Image..."
    BOOT_TMP="$ENGINE_TMP/boot"
    mkdir -p "$BOOT_TMP"
    cp -f "$TARGET_BOOT" "$BOOT_TMP/boot.img"

    REPACK_BOOT_OK=false
    if [ -n "$MAGISKBOOT" ]; then
        (
            cd "$BOOT_TMP" || exit 1
            "$MAGISKBOOT" unpack -n -h boot.img || exit 1
            cp -f "$IMAGE_SRC" kernel || exit 1
            PATCHVBMETAFLAG=false "$MAGISKBOOT" repack boot.img new-boot.img || exit 1
            [ -f new-boot.img ] || exit 1
            cp -f new-boot.img "$TARGET_BOOT" || exit 1
        ) && REPACK_BOOT_OK=true
    fi

    if [ "$REPACK_BOOT_OK" != true ] && command -v unpack_bootimg >/dev/null 2>&1 && command -v mkbootimg >/dev/null 2>&1; then
        LOG "- Falling back to unpack_bootimg / mkbootimg for boot.img..."
        (
            cd "$BOOT_TMP" || exit 1
            rm -rf unpack_out
            mkdir -p unpack_out
            unpack_bootimg --boot_img boot.img --out unpack_out --format=mkbootimg -0 > unpack_out/args || exit 1
            declare -a MKBOOTIMG_ARGS=()
            while IFS= read -r -d '' ARG; do
                MKBOOTIMG_ARGS+=("${ARG}")
            done < unpack_out/args
            cp -f "$IMAGE_SRC" unpack_out/kernel || exit 1
            mkbootimg "${MKBOOTIMG_ARGS[@]}" -o new-boot.img || exit 1
            [ -f new-boot.img ] || exit 1
            cp -f new-boot.img "$TARGET_BOOT" || exit 1
        ) && REPACK_BOOT_OK=true
    fi

    if [ "$REPACK_BOOT_OK" != true ]; then
        ABORT "Failed to repack boot.img with GoRhanHee kernel Image"
    fi
    LOG "  ✔ boot.img successfully repacked with GoRhanHee Kernel."
else
    LOGW "Target boot.img not found at $TARGET_BOOT; skipping boot.img repack."
fi

# =============================================================================
# 2. REPACK VENDOR_BOOT.IMG WITH GORHANHEE RAMDISK MODULES
# =============================================================================
TARGET_VBOOT="$WORK_DIR/kernel/vendor_boot.img"
if [ -f "$TARGET_VBOOT" ]; then
    LOG "- Repacking vendor_boot.img with GoRhanHee ramdisk modules & patched fstab..."
    VBOOT_TMP="$ENGINE_TMP/vendor_boot"
    mkdir -p "$VBOOT_TMP"
    cp -f "$TARGET_VBOOT" "$VBOOT_TMP/vendor_boot.img"

    REPACK_VBOOT_OK=false
    if [ -n "$MAGISKBOOT" ]; then
        (
            cd "$VBOOT_TMP" || exit 1
            "$MAGISKBOOT" unpack -n -h vendor_boot.img
            vb_status=$?
            case "$vb_status" in 0|3) ;; *) exit 1 ;; esac

            # Find vendor ramdisk fragment
            RAMDISK_RAW=""
            for cand in ramdisk.cpio vendor_ramdisk/*.cpio vendor_ramdisk/ramdisk.cpio; do
                if [ -f "$cand" ]; then
                    RAMDISK_RAW="$cand"
                    break
                fi
            done
            [ -n "$RAMDISK_RAW" ] || exit 1

            # Decompress ramdisk
            if cpio -it -F "$RAMDISK_RAW" >/dev/null 2>&1; then
                cp -f "$RAMDISK_RAW" platform.cpio
            else
                "$MAGISKBOOT" decompress "$RAMDISK_RAW" platform.cpio || exit 1
            fi

            # Extract first_stage_ramdisk/fstab.qcom if present and patch DLKM AVB flags
            if "$MAGISKBOOT" cpio platform.cpio "exists first_stage_ramdisk/fstab.qcom"; then
                "$MAGISKBOOT" cpio platform.cpio "extract first_stage_ramdisk/fstab.qcom fstab.qcom" || exit 1
                awk '
                    BEGIN { OFS = "\t" }
                    $1 == "vendor_dlkm" || $1 == "system_dlkm" {
                        count = split($5, flags, ",")
                        value = ""
                        for (i = 1; i <= count; i++) {
                            if (flags[i] ~ /^avb(=|$)/)
                                continue
                            value = value (value == "" ? "" : ",") flags[i]
                        }
                        $5 = value
                    }
                    { print }
                ' fstab.qcom > fstab.qcom.tmp && mv -f fstab.qcom.tmp fstab.qcom
            fi

            # Build list of old module entries to remove from cpio
            cpio -it -F platform.cpio > module-entries || exit 1
            CPIO_ACTIONS=()
            while IFS= read -r entry; do
                case "$entry" in
                    lib/modules|lib/modules/*|./lib/modules|./lib/modules/*)
                        CPIO_ACTIONS+=("rm $entry")
                        ;;
                esac
            done < module-entries

            # Add new directories and modules
            CPIO_ACTIONS+=("mkdir 0755 lib" "mkdir 0755 lib/modules")
            for mod in "$RAMDISK_MODULES_SRC"/*; do
                [ -f "$mod" ] || continue
                mod_name="${mod##*/}"
                CPIO_ACTIONS+=("add 0644 lib/modules/$mod_name $mod")
            done

            if [ -f fstab.qcom ]; then
                CPIO_ACTIONS+=("add 0644 first_stage_ramdisk/fstab.qcom fstab.qcom")
            fi

            "$MAGISKBOOT" cpio platform.cpio "${CPIO_ACTIONS[@]}" || exit 1
            "$MAGISKBOOT" compress=lz4_legacy platform.cpio "$RAMDISK_RAW" || exit 1
            PATCHVBMETAFLAG=false "$MAGISKBOOT" repack vendor_boot.img new-vendor_boot.img || exit 1
            [ -f new-vendor_boot.img ] || exit 1
            cp -f new-vendor_boot.img "$TARGET_VBOOT" || exit 1
        ) && REPACK_VBOOT_OK=true
    fi

    if [ "$REPACK_VBOOT_OK" != true ]; then
        ABORT "Failed to repack vendor_boot.img with GoRhanHee ramdisk modules"
    fi
    LOG "  ✔ vendor_boot.img successfully repacked with GoRhanHee ramdisk modules."
else
    LOGW "Target vendor_boot.img not found at $TARGET_VBOOT; skipping vendor_boot repack."
fi

# =============================================================================
# 3. EXTRACT GORHANHEE DLKM MODULES & UPDATE FS_CONFIG / FILE_CONTEXTS
# =============================================================================
LOG "- Extracting GoRhanHee vendor_dlkm and system_dlkm..."

DLKM_EXTRACT_TMP="$ENGINE_TMP/dlkm_extract"
mkdir -p "$DLKM_EXTRACT_TMP/vendor_dlkm" "$DLKM_EXTRACT_TMP/system_dlkm"

if command -v fsck.erofs >/dev/null 2>&1; then
    fsck.erofs --extract="$DLKM_EXTRACT_TMP/vendor_dlkm" "$VENDOR_DLKM_SRC" || ABORT "Failed to extract vendor_dlkm.img"
    fsck.erofs --extract="$DLKM_EXTRACT_TMP/system_dlkm" "$SYSTEM_DLKM_SRC" || ABORT "Failed to extract system_dlkm.img"
else
    ABORT "fsck.erofs not found in PATH; required for extracting GoRhanHee DLKM images"
fi

# Update $WORK_DIR/vendor_dlkm
mkdir -p "$WORK_DIR/vendor_dlkm/lib/modules"
LOG "- Replacing modules in $WORK_DIR/vendor_dlkm/lib/modules..."
rm -rf "$WORK_DIR/vendor_dlkm/lib/modules"
mkdir -p "$WORK_DIR/vendor_dlkm/lib/modules"
cp -a "$DLKM_EXTRACT_TMP/vendor_dlkm/lib/modules/"* "$WORK_DIR/vendor_dlkm/lib/modules/"
if [ -d "$DLKM_EXTRACT_TMP/vendor_dlkm/etc" ]; then
    mkdir -p "$WORK_DIR/vendor_dlkm/etc"
    cp -a "$DLKM_EXTRACT_TMP/vendor_dlkm/etc/"* "$WORK_DIR/vendor_dlkm/etc/"
fi

# Update $WORK_DIR/system_dlkm
mkdir -p "$WORK_DIR/system_dlkm/lib/modules"
LOG "- Replacing modules in $WORK_DIR/system_dlkm/lib/modules..."
rm -rf "$WORK_DIR/system_dlkm/lib/modules"
mkdir -p "$WORK_DIR/system_dlkm/lib/modules"
cp -a "$DLKM_EXTRACT_TMP/system_dlkm/lib/modules/"* "$WORK_DIR/system_dlkm/lib/modules/"
if [ -d "$DLKM_EXTRACT_TMP/system_dlkm/etc" ]; then
    mkdir -p "$WORK_DIR/system_dlkm/etc"
    cp -a "$DLKM_EXTRACT_TMP/system_dlkm/etc/"* "$WORK_DIR/system_dlkm/etc/"
fi

# Regenerate fs_config and file_contexts for vendor_dlkm and system_dlkm
REBUILD_PARTITION_CONFIGS() {
    local PART="$1"
    local PART_DIR="$WORK_DIR/$PART"
    local FSC="$WORK_DIR/configs/fs_config-$PART"
    local FC="$WORK_DIR/configs/file_context-$PART"

    [ -d "$PART_DIR" ] || return 0

    LOG "- Regenerating fs_config and file_contexts for $PART..."
    mkdir -p "$WORK_DIR/configs"

    echo " 0 0 755 capabilities=0x0" > "$FSC"
    if [ "$PART" = "system_dlkm" ]; then
        echo "/$PART u:object_r:system_dlkm_file:s0" > "$FC"
    else
        echo "/$PART u:object_r:vendor_file:s0" > "$FC"
        echo "/$PART/etc u:object_r:vendor_configs_file:s0" >> "$FC"
    fi

    while IFS= read -r item; do
        rel="${item#$PART_DIR/}"
        [ -n "$rel" ] || continue
        esc_rel="$(echo "$rel" | sed -e 's/[.[\*^$()+?{|]/\\&/g')"
        if [ -d "$item" ]; then
            if [ "$PART" = "system_dlkm" ]; then
                echo "$PART/$rel 0 0 755 capabilities=0x0" >> "$FSC"
                echo "/$PART/$esc_rel u:object_r:system_dlkm_file:s0" >> "$FC"
            else
                if [[ "$rel" == "etc"* ]]; then
                    echo "$PART/$rel 0 0 755 capabilities=0x0" >> "$FSC"
                    echo "/$PART/$esc_rel u:object_r:vendor_configs_file:s0" >> "$FC"
                else
                    echo "$PART/$rel 0 0 755 capabilities=0x0" >> "$FSC"
                    echo "/$PART/$esc_rel u:object_r:vendor_file:s0" >> "$FC"
                fi
            fi
        else
            if [ "$PART" = "system_dlkm" ]; then
                echo "$PART/$rel 0 0 644 capabilities=0x0" >> "$FSC"
                echo "/$PART/$esc_rel u:object_r:system_dlkm_file:s0" >> "$FC"
            else
                if [[ "$rel" == "etc"* ]]; then
                    echo "$PART/$rel 0 0 644 capabilities=0x0" >> "$FSC"
                    echo "/$PART/$esc_rel u:object_r:vendor_configs_file:s0" >> "$FC"
                else
                    echo "$PART/$rel 0 0 644 capabilities=0x0" >> "$FSC"
                    echo "/$PART/$esc_rel u:object_r:vendor_file:s0" >> "$FC"
                fi
            fi
        fi
    done < <(find "$PART_DIR" -mindepth 1 | sort)
}

REBUILD_PARTITION_CONFIGS "vendor_dlkm"
REBUILD_PARTITION_CONFIGS "system_dlkm"

rm -rf "$ENGINE_TMP"
LOG_STEP_OUT
LOG "✔ GoRhanHee Kernel and matching DLKMs integrated successfully for dm1q."
