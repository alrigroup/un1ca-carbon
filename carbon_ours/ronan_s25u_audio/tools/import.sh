#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Source inside UN1CA with the absolute path of a fresh stage directory.
_s25_import() {
    local src part file uid gid mode label
    [[ "$TARGET_CODENAME" == dm3q && -n "$WORK_DIR" && -d "$WORK_DIR/configs" ]] || return 1
    declare -F ADD_TO_WORK_DIR >/dev/null || return 1
    src="$(realpath -e -- "$1")" || return 1
    [[ -s "$src/files.tsv" && -s "$src/SHA256SUMS" && -f "$src/review.tsv" ]] || return 1
    if [[ -s "$src/review.tsv" ]]; then
        echo 'Resolve existing donor files in the build recipe and stage again.' >&2
        cat "$src/review.tsv" >&2
        return 1
    fi
    (cd "$src" && sha256sum --strict -c SHA256SUMS --quiet) || return 1
    while IFS=$'\t' read -r part file uid gid mode label; do
        [[ "$part" == system || "$part" == vendor ]] || return 1
        [[ "$file" != /* && "$file" != *..* && -f "$src/$part/$file" && ! -L "$src/$part/$file" ]] || return 1
        ADD_TO_WORK_DIR "$src" "$part" "$file" "$uid" "$gid" "$mode" "$label" || return 1
    done < "$src/files.tsv"
    (cd "$WORK_DIR" && sha256sum --strict -c "$src/SHA256SUMS" --quiet) || return 1
    echo 'Staged audio files matched the work tree.'
}
if ! _s25_import "$1"; then
    unset -f _s25_import
    return 1
fi
unset -f _s25_import
