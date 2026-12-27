#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Use the existing Samsung A2DP software PCM provider for LHDC V5 only.

Run on the extracted, already selector-enabled dm3q GZK4 Bluetooth JNI after
the upstream UN1CA compatibility edit. Neither the radio nor the vendor
offload masks gain a new advertised codec. Revert restores the exact r2 JNI.
"""
import argparse
import hashlib
import json
import os
from pathlib import Path
import stat
import tempfile

R2 = "849b5bd89ca3fdc93f96ea3d4361cd5af491e3df43482ba4249c82edb69145b1"
R3 = "0ac6e1f0e33e5373745ff88df0b08cbd7299f9241067c9c0dc7d3afcde08f3b4"
SIZE = 15857224

# All addresses are file offsets and virtual addresses in this exact .text.
# The Samsung setup_codec routine tries to translate every codec into an
# offload structure before evaluating offload eligibility. LHDC V5 has no
# SehCodecConfiguration case. Use the same software branch as other codecs.
#
# The software switch and its PCM error paths use callee-saved x24 as the
# source filename. The original code sets it only after the hardware codec
# conversion. Prepare its page early by folding the peer address ADD into
# the two load offsets. The loads still read 4 + 2 bytes at 0xf1a6d0.
# The ADD x24 below preserves flags. The x24 pair matches the existing
# instructions at 0x85376c. All three are in one 4 KiB instruction page.
#
# The six-instruction dispatch has a single incoming branch for signed > 5.
# 6 -> same handler, 7 -> software with initialized logger, 8 -> fall through,
# >8 -> existing 13/14/unknown switch. Unknown types still fail closed.
EDITS = (
    (0x8533E4, "08411b9100e4006f09094079080140b9", "98c0ff9000e4006f09a94d7908d146b9"),
    (0x85357C, "1f3100716c0600541f190071c00900541f21007141180054",
               "1f1d00710b0a005418df3391002d00541f210071ec050054"),
)
ANCHORS = {
    0x7AC274: "885652392a000014",  # UN1CA compatibility
    0x959950: "a00d0054",          # LHDC V5 source selector
    0x8533E0: "283600f0",          # peer address page
    0x853410: "e87340b91f1500712c0b0054",  # load codec, cmp #5, b.gt
    0x85364C: "1f390071e00000541f350071400100548f000014",  # 14,13,else error
    0x85376C: "98c0ff9018df3391",  # existing filename register setup
    0x853B28: "6857805281c0ff9021443591e87300b9",  # software log
    0x853B64: "c83600f008612d91",  # software provider
    0x853C08: "e035009000800d9122d0f797e00400b4",  # selected codec -> PCM
}


def require(ok, message):
    if not ok:
        raise ValueError(message)


def sha(data):
    return hashlib.sha256(data).hexdigest()


def validate(data):
    require(len(data) == SIZE and data[:6] == b"\x7fELF\x02\x01"
            and data[18:20] == b"\xb7\x00", "expected the dm3q GZK4 AArch64 Bluetooth JNI")
    digest = sha(data)
    require(digest in (R2, R3), "unrecognized JNI SHA-256 " + digest)
    for position, expected in ANCHORS.items():
        require(data.startswith(bytes.fromhex(expected), position), f"anchor mismatch at {position:#x}")
    for position, before, after in EDITS:
        expected = after if digest == R3 else before
        require(data.startswith(bytes.fromhex(expected), position), f"dispatch mismatch at {position:#x}")
    require(data.startswith(b"packages/modules/Bluetooth/system/audio_hal_interface/seh_aidl/"
                            b"a2dp/a2dp_encoding_aidl.cc\0", 0x63CF7), "unexpected log context")
    require(data.startswith(b"Switching BluetoothAudio HAL to Software\0", 0x92FF2), "missing software path")
    return digest


def patch(data, *, revert=False):
    """Return checked bytes and audit information, preserving already-correct inputs."""
    source = validate(data)
    target = R2 if revert else R3
    if source != target:
        buf = bytearray(data)
        for pos, before, after in EDITS:
            replacement = bytes.fromhex(before if revert else after)
            buf[pos:pos + len(replacement)] = replacement
        data = bytes(buf)
    require(validate(data) == target, "unexpected output JNI")
    return data, {"source_sha256": source, "output_sha256": target,
                  "changed": source != target, "codec_index": 7,
                  "seh_software_pcm": target == R3}


def update(path, action):
    info = path.lstat()
    require(stat.S_ISREG(info.st_mode) and info.st_size == SIZE,
            "expected one extracted regular JNI file")
    old = path.read_bytes()
    if action == "check":
        require(validate(old) == R3, "LHDC V5 PCM routing is absent")
    new, audit = patch(old, revert=action == "revert")
    if audit["changed"]:
        # Never leave a partial JNI in the extracted build payload.
        with tempfile.NamedTemporaryFile(dir=path.parent, prefix=".lhdc-", delete=False) as tmp:
            stage = Path(tmp.name)
            try:
                tmp.write(new)
                tmp.flush()
                os.fsync(tmp.fileno())
                tmp.close()
                if stat.S_IMODE(stage.stat().st_mode) != stat.S_IMODE(info.st_mode):
                    stage.chmod(stat.S_IMODE(info.st_mode))
                require(validate(stage.read_bytes()) == audit["output_sha256"], "staging check failed")
                require(not path.is_symlink() and path.read_bytes() == old,
                        "input changed during patch")
                os.replace(stage, path)
            finally:
                stage.unlink(missing_ok=True)
    require(validate(path.read_bytes()) == audit["output_sha256"], "installed JNI verification failed")
    return audit


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--info", action="store_true")
    parser.add_argument("args", nargs="*", metavar="[apply|check|revert] FILE")
    args = parser.parse_args()
    if args.info and not args.args:
        print(json.dumps({"input": R2, "output": R3, "bytes": SIZE}))
        return
    if len(args.args) == 1:
        args.args.insert(0, "apply")
    if args.info or len(args.args) != 2 or args.args[0] not in ("apply", "check", "revert"):
        parser.error("use --info or [apply|check|revert] EXTRACTED_JNI")
    try:
        print(json.dumps(update(Path(args.args[1]), args.args[0]), sort_keys=True))
    except (OSError, ValueError) as exc:
        parser.exit(1, f"LHDC V5 PCM: {exc}\n")


if __name__ == "__main__":
    main()
