#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Enable only the built-in LHDC V5 A2DP source in Samsung's codec selector."""
from pathlib import Path
import hashlib
import json
import re
import struct
import sys


def require(ok, msg):
    if not ok:
        raise ValueError(msg)


def sections(b):
    require(b[:7] == b'\x7fELF\x02\x01\x01' and struct.unpack_from('<HH', b, 16) == (3, 183),
            'Expected an AArch64 shared library')
    h = struct.unpack_from('<HHIQQQIHHHHHH', b, 16)
    off, width, count, idx = h[5], *h[-3:]
    require(width == 64 and 0 < idx < count and off+width*count <= len(b), 'Invalid ELF sections')
    sh = [struct.unpack_from('<IIQQQQIIQQ', b, off+width*i) for i in range(count)]
    names = sh[idx]
    strings = b[names[4]:names[4]+names[5]]
    return {strings[s[0]:strings.index(b'\0',s[0])]: s for s in sh}


def signed(v, bits):
    return (v ^ (1 << (bits-1))) - (1 << (bits-1))


def patch(b):
    sh = sections(b)
    text, ro = sh[b'.text'], sh[b'.rodata']
    lo, end = text[4], text[4]+text[5]
    require(text[2] & 4 and not ro[2] & 5 and end <= len(b), 'Unexpected ELF layout')
    strings = b[ro[4]:ro[4]+ro[5]]
    for s in (b'lhdcv5BT_init_encoder', b'lhdcv5_enc_ffi_set_bitrate_index',
              b'A2DP_VendorBuildCodecHeaderLhdcV5', b'A2DP_VendorInitCodecConfigLhdcV5',
              b'LHDC transmission bitrate', b'Switching BluetoothAudio HAL to Software'):
        require(s in strings, 'Missing encoder or software fallback marker '+s.decode())

    def word(p):
        require(lo <= p <= end-4 and not p % 4, 'Invalid code reference')
        return struct.unpack_from('<I', b, p)[0]

    def branch(at, cond):
        op = word(at)
        require(op & 0xff00001f == 0x54000000 | cond, 'Unexpected conditional branch')
        return at+4*signed((op >> 5) & 0x7ffff, 19)

    def string_at(i, reg):
        a, c = word(i), word(i+4)
        if a & 0x9f00001f != 0x90000000 | reg or c & 0xffc003ff != 0x91000000 | reg << 5 | reg:
            return b''
        va = i + text[3] - lo
        addr = (va & ~4095) + 4096*signed((a >> 5 & 0x7ffff)*4+(a >> 29 & 3), 21)
        x = addr+(c >> 10 & 4095)-ro[3]
        return strings[x:x+128].split(b'\0',1)[0] if 0 <= x < len(strings) else b''

    # Check Samsung's comparison tree, including the shared success return,
    # and the message at the original LHDC-only logging block.
    matches = []
    cmp7 = re.compile(re.escape(struct.pack('<I', 0x71001d1f)))
    for m in cmp7.finditer(b, lo, end):
        p = m.start()
        if p%4 or p < lo+128 or p+384 >= end:
            continue
        if [word(p+i) for i in (8,16)] != [0x7100391f, 0x71003d1f]:
            continue
        if word(p+4) & 0xff00001f != 0x54000000 or word(p+20) & 0xff00001f != 0x54000001:
            continue
        success = branch(p+20, 1)
        if word(success-4) != 0x2a1f03e0 or word(success-8) & 0xfc000000 != 0x94000000:
            continue
        starts = [i for i in range(p-128,p-16,4) if word(i)==0x52800020 and
                  word(i+4)&0xff00001f==0x5400000c and branch(i+4,12)==p]
        if len(starts) != 1:
            continue
        start = starts[0]
        if word(start-12)!=0x7100181f or word(start+24)!=0x7100191f or branch(start+28,1)!=success:
            continue
        aptx = branch(start+12,0)
        lc3 = branch(start+20,0)
        if not (p < aptx < lc3 < success):
            continue
        blocks = [i for i in range(aptx,lc3,4) if string_at(i,3)==b'Disable LHDCV5']
        if len(blocks)!=1:
            continue
        anchor=blocks[0]
        reject=anchor-40
        require(string_at(anchor-24,8)==b'isSupportedCodecSs' and
                string_at(anchor-36,9).endswith(b'/a2dp_codec_config.cc') and
                string_at(aptx+40,3)==b'Disable APTX HD' and string_at(lc3+40,3)==b'Disable LC3',
                'Unrecognized Samsung A2DP selector')
        tail = word(anchor+24)
        require(tail & 0xfc000000 == 0x14000000 and
                anchor+24+4*signed(tail & 0x3ffffff,26)==success-8, 'Wrong rejection path')
        require(branch(p+4,0) in (reject,success), 'Unrecognized LHDC branch')
        matches.append((p+4,reject,success))
    require(len(matches)==1, 'Expected one recognized LHDC V5 selector')
    at, reject, success = matches[0]
    # Only codec 7 changes destination. Use the same true return as the
    # already-supported codecs, preserving all other comparisons and logging.
    result = b[:at]+struct.pack('<I', 0x54000000|((success-at)//4 << 5))+b[at+4:]
    return result, dict(codec='LHDCV5', source_index=7, branch=at, previous_reject=reject,
                        enabled_return=success, before=b[at:at+4].hex(), after=result[at:at+4].hex(),
                        source_sha256=hashlib.sha256(b).hexdigest(),
                        output_sha256=hashlib.sha256(result).hexdigest())


if __name__ == '__main__':
    require(len(sys.argv)==3 and sys.argv[1] in ('apply','check'), 'Usage: lhdc.py apply|check LIB')
    lib=Path(sys.argv[2])
    require(lib.is_file() and not lib.is_symlink(), 'Missing or unsafe Bluetooth JNI input')
    original=lib.read_bytes()
    output,report=patch(original)
    require(patch(output)[0]==output, 'Non-idempotent selector')
    if sys.argv[1]=='apply' and original!=output:
        lib.write_bytes(output)
    require(lib.read_bytes()==output,'LHDC V5 is not enabled')
    print(json.dumps(report,sort_keys=True))
