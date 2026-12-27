#!/usr/bin/env python3
"""Build a new ARM64 libaudiopolicymanagerdefault.so with DZL1 speaker curves on GZK4."""

import argparse
import hashlib
from pathlib import Path
import struct

STOCK = "bcfc866410e086855e76cc44955e525adbbbdd1fb50dba559f4bd9196877f0be"
DONOR = "139748b307caa5c33ee05613bf0e638bb275e386aaa91ea03c5b847a7b1a88de"
TABLE_ONLY = "060f17b4862c8d98c4659b310ef818be763b745161c47dc4a4ae02532b8699ab"
MEDIA = "25d199579eebf5f26be00818658810fa7ac47973c2b3f21970e1df5939e8fca5"

FINAL = "ab2949c45047f392c1e5a5f7ea5b39a94e37f57a62b6e3c54cd903b3f9c5a2a1"

# File offsets of the 816-byte spkVolume object in the two pinned ELF files.
GZK4 = 0x117048
DZL1 = 0x11C048
ROW = struct.Struct("<17f")
LENGTH = 12 * ROW.size
WORD = struct.Struct("<I")


def check(ok, reason):
    if not ok:
        raise ValueError(reason)


def verify(data, expected, label):
    digest = hashlib.sha256(data).hexdigest()
    check(digest == expected, f"{label} SHA-256 mismatch. Got {digest}, expected {expected}")


def patch(stock, donor):
    verify(stock, STOCK, "GZK4 stock")
    verify(donor, DONOR, "DZL1 donor")
    before = stock[GZK4:GZK4 + LENGTH]
    after = donor[DZL1:DZL1 + LENGTH]
    old = list(ROW.iter_unpack(before))
    new = list(ROW.iter_unpack(after))

    # Stream numbers 2, 3, 4 and 5 are ring, music, alarm and notification.
    counts = {}
    for stream, (x, y) in enumerate(zip(old, new)):
        if x == y:
            continue
        check(x[0] == y[0] == 0 and x[15:] == y[15:] and y[16] == 1, "Unexpected endpoints or slope")
        check(all(y[j] <= y[j + 1] for j in range(15)), "Nonmonotonic speaker curve")
        counts[stream] = sum(a != b for a, b in zip(x, y))
    check(counts == {2: 14, 3: 14, 4: 14, 5: 11}, "Unexpected set of speaker changes")
    check(old[3] == old[10] == new[10] and old[3][9] == 76 and new[3][9] != 76,
          "The fixed ringtone reference is incompatible")

    out = bytearray(stock)
    out[GZK4:GZK4 + LENGTH] = after
    verify(out, TABLE_ONLY, "Speaker table intermediate")

    # Fixed ringtone defaults reuse music step 9. Use the accessibility
    # row at the same step to keep GZK4's -24 dB value instead of -14.1 dB.
    def word(offset):
        return WORD.unpack_from(stock, offset)[0]

    # VolumeCustomizer::createVolumeTables, LDR S0 from X20 plus a scaled offset.
    offset = 0x57270
    check((word(offset), word(offset + 4)) == (0xBD40F280, 0x2D0A0260), "Unexpected ring cache load/store")
    mask = 0xFFF << 10
    check((word(offset) & mask) >> 10 == 3 * 17 + 9, "Unexpected ring cache index")
    updated = (word(offset) & ~mask) | ((10 * 17 + 9) << 10)
    check(updated == 0xBD42CE80, "Unexpected new ring cache load")
    WORD.pack_into(out, offset, updated)

    # AudioPolicyManager::initialize, two getStreamVolume(speaker, 9, stream)
    # calls. Only change the W3 immediates. Keep the calls and stores intact.
    for offset, store in ((0xFC1FC, 0xBD04BE60), (0xFC220, 0xBD04C260)):
        check((word(offset - 8), word(offset - 4), word(offset)) ==
              (0x2A1F03E1, 0x52800122, 0x52800063), "Unexpected fixed ring arguments")
        call = word(offset + 4)
        check(call >> 26 == 0x25 and offset + 4 + (call & 0x03FFFFFF) * 4 == 0x10F970,
              "Unexpected fixed ring call target")
        check(word(offset + 12) == store, "Unexpected fixed ring output")
        WORD.pack_into(out, offset, 0x52800143)

    check(sum(x != y for x, y in zip(stock, out)) == 81, "Unexpected byte count")
    verify(out, MEDIA, "Media curve intermediate")
    position = GZK4 + 10 * ROW.size
    check(ROW.unpack_from(out, position)[9:16] == (76, 78, 80, 83, 86, 91, 100),
          "Unexpected speaker accessibility curve")
    struct.pack_into('<5f', out, position+40, 79, 82, 85.5, 89.5, 94.75)
    verify(out, FINAL, "Patched library")
    return bytes(out)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("stock", type=Path, help="SM-S918B GZK4 original library")
    parser.add_argument("donor", type=Path, help="SM-S938B DZL1 original library")
    parser.add_argument("output", type=Path, help="New file in an existing directory")
    args = parser.parse_args()
    try:
        result = patch(args.stock.read_bytes(), args.donor.read_bytes())
        with args.output.open("xb") as file:
            file.write(result)
        verify(args.output.read_bytes(), FINAL, "Written library")
    except (OSError, ValueError) as error:
        parser.error(str(error))
    print(f"{FINAL}  {args.output}")


if __name__ == "__main__":
    main()
