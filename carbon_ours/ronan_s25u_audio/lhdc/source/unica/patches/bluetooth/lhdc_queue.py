#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Keep LHDCv5 packets on the primary Samsung A2DP queue on dm3q GZK4.

Apply after lhdc_mask.py. Only LHDC's temporary layer_specific layout
changes. The shared dual-play callback and the transmitted bytes stay stock.
Revert restores the exact r3 JNI, including the two previous routing fixes.
"""
import argparse
import hashlib
import json
import os
from pathlib import Path
import stat
import tempfile


R3 = "5df4dcc23f1da6f010b83f1b3a242a10695063aefbebe803a1688d5f148fb11a"
R4 = "70981659d8257edd36eb0d6455ba3336a76e6ce4275825df362629e0d31892a8"
SIZE = 15857224

# Stock BT_HDR +6 carries (seq << 8) | (frame_count << 2). Samsung tests
# bit 8 as the secondary-device flag, diverting every odd LHDCv5 packet.
# Queue (seq & 255) | (frame_count << 10) instead. The upper byte now
# always has its low two bits zero. Emit that byte first, then the sequence.
# Masking the sequence before OR is essential when the counter wraps.
EDITS = (
    (0x988860, "095d1853", "091d0053"),  # lsl w9,w8,#8 -> uxtb w9,w8
    (0x988878, "2909162a", "2929162a"),  # orr w9,w9,w22,lsl #2 -> lsl #10
    (0x982BF4, "022100390a250039", "0a21003902250039"),  # send w10 then w2
)

ANCHORS = {
    0x64B780: "1f1c00710400885284009f1a",  # r3 Samsung mask correction
    0x85357C: "1f1d00710b0a005418df3391002d00541f210071ec050054",  # r3 PCM
    0x988470: "00028252aa961194a03d00b42803a052f40300aaff1f00b9082000b8",  # allocate, offset=25
    0x98873C: "ea1f40b96a010a0bea1f00b9",  # accumulate sent frames
    0x988844: "f61f40b9488340b9",  # w22=frame count, w8=sequence
    0x988864: "0805001183b7fff063643291488300b9c4018052",  # sequence increment and save
    0x98887C: "890e0079",  # layer_specific
    0x988884: "481b40b9e94b00b9880a00b9",  # store timestamp at +8
    0x9888C4: "0825161b",  # timestamp += samples_per_frame * frame_count
    0x9888E8: "481b00b9",
    0x9889D8: "480340f9e00314aa210080525f8700b900013fd6",  # callback(buf,1,bytes)
    0x6901CC: "080c407988064037",  # shared enqueue checks bit 8
    0x6902D8: "680e407908791712680e0079",  # secondary consumes bit 8
    0x690884: "201341f926000014",  # queue 2
    0x690908: "282755a9200340f99f0209eb0801148b8982899a282715a9e10313aaa97f1d94",
    0x68C864: "744400d094620891f30300aa880240f9e00308aa6e8f1d94",  # primary dequeue
    0x64ED70: "68460090001141f92e861e9480f8ffb5",  # secondary dequeue
    0x64EE08: "16200091e00313aae20314aae10316aaa7380c9440030036a20e4079e10315aae00313aa30390c94",
    0x96E2B8: "dfea1471a1010054a88689521f21206b41010054",  # vendor pair 053a:4c35
    0x96E2EC: "2d520014",  # LHDCv5 header builder
    0x982B20: "280040b9480000b9",  # 32-bit timestamp copy
    0x982BD4: "28084079290440794a7c08530809005129090011280800792820288b29040079",
}


def require(ok, message):
    if not ok:
        raise ValueError(message)


def validate(data):
    require(len(data) == SIZE and data.startswith(b"\x7fELF\x02\x01")
            and data[18:20] == b"\xb7\x00", "expected the dm3q GZK4 AArch64 Bluetooth JNI")
    digest = hashlib.sha256(data).hexdigest()
    require(digest in (R3, R4), "unrecognized JNI SHA-256 " + digest)
    for pos, expected in ANCHORS.items():
        require(data.startswith(bytes.fromhex(expected), pos), f"anchor mismatch at {pos:#x}")
    for pos, before, after in EDITS:
        expected = after if digest == R4 else before
        require(data.startswith(bytes.fromhex(expected), pos), f"LHDCv5 mismatch at {pos:#x}")
    return digest


def patch(data, *, revert=False):
    """Apply or undo the temporary LHDC layout. Already-correct input stays intact."""
    source = validate(data)
    target = R3 if revert else R4
    if source != target:
        buf = bytearray(data)
        for pos, before, after in EDITS:
            replacement = bytes.fromhex(before if revert else after)
            buf[pos:pos + len(replacement)] = replacement
        data = bytes(buf)
    require(validate(data) == target, "unexpected output JNI")
    return data, {"source_sha256": source, "output_sha256": target,
                  "changed": source != target, "codec_index": 7,
                  "lhdcv5_primary_queue": target == R4, "wire_header_preserved": True,
                  "dual_play_dispatch_unchanged": True, "seh_software_pcm": True}


def update(path, action):
    info = path.lstat()
    require(stat.S_ISREG(info.st_mode) and info.st_nlink == 1 and info.st_size == SIZE,
            "expected one extracted regular JNI file without links")
    old = path.read_bytes()
    if action == "check":
        require(validate(old) == R4, "LHDCv5 primary queue correction missing")
    new, audit = patch(old, revert=action == "revert")
    if audit["changed"]:
        stage = None
        try:
            with tempfile.NamedTemporaryFile(dir=path.parent, prefix=".queue-", delete=False) as f:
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
        parser.exit(1, f"LHDCv5 queue: {exc}\n")


if __name__ == "__main__":
    main()
