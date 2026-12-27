#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Correct the reported Samsung LHDCv5 mask on the dm3q GZK4 post-PCM JNI.

Apply after lhdc_pcm.py. Revert restores the post-PCM input, not the stock
library. Bluetooth.apk and the per-peer selectable capabilities stay intact.
"""
import argparse
import hashlib
import json
import os
from pathlib import Path
import stat
import tempfile


PCM = "0ac6e1f0e33e5373745ff88df0b08cbd7299f9241067c9c0dc7d3afcde08f3b4"
MASK = "5df4dcc23f1da6f010b83f1b3a242a10695063aefbebe803a1688d5f148fb11a"
SIZE = 15857224
START = 0x64B780
ORIGINAL = bytes.fromhex("1f0c0071e4031f2a8c0800541f040071400900541f080071610900540401805249000014")
CORRECTED = bytes.fromhex("1f1c00710400885284009f1a1f040071400900541f080071010800540401805249000014")

# ReportSourceCodecState obtains the active codec index in w0. The callback
# takes a Samsung current-codec mask in w4 and a separate peer mask in w5.
# Seed w4=0x4000 (Samsung's non-offload fallback) only for type 7 and zero
# otherwise. Preserve the AAC and aptX cases. Let all remaining indices reach
# the existing LDAC and SSC comparisons, which retain w4 for other indices.
# No other codec previously acquired a nonzero mask from the default case.
#
# 64b780  cmp  w0, #7
# 64b784  mov  w4, #0x4000
# 64b788  csel w4, w4, wzr, eq
# 64b78c  cmp  w0, #1
# 64b790  b.eq 64b8b8      AAC
# 64b794  cmp  w0, #2
# 64b798  b.ne 64b898      existing checks for 4 and 8
# 64b79c  mov  w4, #8      aptX
# 64b7a0  b    64b8c4
ANCHORS = {
    0x959950: "a00d0054",  # enabled native LHDCv5
    0x85357C: "1f1d00710b0a005418df3391002d00541f210071ec050054",  # PCM guard
    0x64B770: "000900b4f50300aa00001091433a0c94",  # null peer, lookup 0x95a088
    0x95A110: "3a510014",  # vendor index lookup at 0x96e5f8
    0x96E684: "7fea1471c1000054a88689521f21206b61000054e000805208000014",  # 053a:4c35 -> 7
    0x95E184: "00008852",  # A2DP_GetCodecBitForBigdata fallback
    0x64B890: "e4031f2a0c0000141f100071200100541f20007101010054a0021091d30b0d94"
              "e403002a04000014440080520200001404088052",
    0x64B8C4: "65664879e1430191e2e30091e3830091e00313aa8a4f0194",  # w5, callback
    0x69F730: "f303052a481740f9f403042a",  # park peer and current masks
    0x69F890: "d4420179d3460179",          # post masks unchanged as 16-bit values
    0x3F5254: "f303052af403042a",          # JNI callback
    0x3F56A8: "e9234429e40318aae50317aae60316aa083d0012273d0012e80300b9eeedff97",
    0x64BA24: "99390c94e803002a1f0c0071e0031f2aec000054",  # separate native query left intact
}


def require(ok, message):
    if not ok:
        raise ValueError(message)


def validate(data):
    require(len(data) == SIZE and data.startswith(b"\x7fELF\x02\x01")
            and data[18:20] == b"\xb7\x00", "expected the dm3q GZK4 AArch64 Bluetooth JNI")
    digest = hashlib.sha256(data).hexdigest()
    require(digest in (PCM, MASK), "unrecognized JNI SHA-256 " + digest)
    require(data.startswith(b"ReportSourceCodecState\0", 0x2BA53), "unexpected callback")
    for pos, expected in ANCHORS.items():
        require(data.startswith(bytes.fromhex(expected), pos), f"anchor mismatch at {pos:#x}")
    require(data.startswith(CORRECTED if digest == MASK else ORIGINAL, START),
            "unexpected current-codec dispatch")
    return digest


def patch(data, *, revert=False):
    """Apply or undo the single reporting change. Already-correct input is unchanged."""
    source = validate(data)
    target = PCM if revert else MASK
    if source != target:
        block = ORIGINAL if revert else CORRECTED
        data = bytes(data[:START]) + block + bytes(data[START + len(ORIGINAL):])
    require(validate(data) == target, "unexpected output JNI")
    return data, {"source_sha256": source, "output_sha256": target,
                  "changed": source != target, "codec_index": 7,
                  "current_codec_mask": 0x4000 if target == MASK else 0,
                  "peer_mask_unchanged": True, "seh_software_pcm": True}


def update(path, action):
    info = path.lstat()
    require(stat.S_ISREG(info.st_mode) and info.st_nlink == 1 and info.st_size == SIZE,
            "expected one extracted regular JNI file without links")
    old = path.read_bytes()
    if action == "check":
        require(validate(old) == MASK, "LHDCv5 mask correction missing")
    new, audit = patch(old, revert=action == "revert")
    if audit["changed"]:
        stage = None
        try:
            with tempfile.NamedTemporaryFile(dir=path.parent, prefix=".mask-", delete=False) as f:
                stage = Path(f.name)
                f.write(new)
                f.flush()
                os.fsync(f.fileno())
            if stat.S_IMODE(stage.stat().st_mode) != stat.S_IMODE(info.st_mode):
                stage.chmod(stat.S_IMODE(info.st_mode))
            require(validate(stage.read_bytes()) == audit["output_sha256"], "staging check failed")
            require(not path.is_symlink() and path.read_bytes() == old, "input changed during patch")
            os.replace(stage, path)
        finally:
            if stage is not None:
                stage.unlink(missing_ok=True)
    require(validate(path.read_bytes()) == audit["output_sha256"], "installed JNI verification failed")
    return audit


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("action", choices=("apply", "check", "revert"))
    parser.add_argument("jni", type=Path)
    args = parser.parse_args()
    try:
        print(json.dumps(update(args.jni, args.action), sort_keys=True))
    except (OSError, ValueError) as exc:
        parser.exit(1, f"LHDCv5 mask: {exc}\n")


if __name__ == "__main__":
    main()
