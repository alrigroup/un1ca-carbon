#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""dm3q GZK4 LHDC V5 automatic rate control, after lhdc_queue.py.
For 48k stereo 24-bit Auto on a 770-byte link, a 10 ms local feed timer
and 660-byte encoded budget keep 400k pairs small. The encoder retains
a 20 ms internal window. Its original bitrate setter defers switching
until the preceding packet drains. The delay is a hint, not a game flag.
Existing r4 wire framing and Samsung's dual-output code are unchanged.
No extended page permissions or file size changes. Reversible by digest.
"""
import argparse,hashlib,json,os,stat,tempfile
from pathlib import Path
SIZE=15857224
R4="70981659d8257edd36eb0d6455ba3336a76e6ce4275825df362629e0d31892a8"
R6="eda773ec53cfacf4e7e03d383dddb17286570d13c924b15292a9ffe79467ad9b"
# Static source for the three direct calls compiled by clang/ld.lld 18.
ASM = r"""
// dm3q GZK4, LHDC v5 auto 48/24. All three entries are direct calls.
// A 10ms host wake feeds two 5ms frames. Keep the 20ms internal
// accumulation window so lower rates can use 3 or 4 frames per packet.
// Encoded MTU=660 plus 2 LHDC + 12 RTP + 4 L2CAP fits one 2-DH5.
// All addresses below are link-time, position-independent references.
.text
.p2align 2
.global init, reset, tick
init:
    adrp x8, state
    add x8,x8,:lo12:state
    stp xzr,xzr,[x8]
    stp xzr,xzr,[x8,#16]
    cbz x0, iend
    mov w9,#48000
    cmp w1,w9
    ccmp w2,#24,#0,eq
    ccmp w3,#13,#0,eq
    b.ne iend
    cmp w4,#768
    ccmp w5,#20,#0,eq
    b.ne iend
    adrp x9,lhdc
    add x9,x9,:lo12:lhdc
    ldr w10,[x9,#0x4c]
    cmp w10,#5
    b.lo iend
    cmp w10,#8
    b.hi iend
    ldr w11,[x9,#0x50]
    cmp w11,#3
    b.hi iend
    ldrh w11,[x9,#0x54]
    cbnz w11,iend
    ldr w11,[x9,#0x10]
    cmp w11,#770
    b.ne iend
    // Select only the local 10ms feeding timer, after w5 was set.
    mov w11,#1
    strb w11,[x9,#0x54]
    mov w4,#660
    str x0,[x8]
iend:
    b init_stock

reset:
    adrp x9,state
    add x9,x9,:lo12:state
    stp xzr,xzr,[x9,#8]
    str xzr,[x9,#24]
    b reset_stock

// Send thread, after the queue callback, just before get_block_Size.
// State: handle, clean ticks, pressure, hold, hint age, current hint,
// penalty. No peer lookup, lock, IPC, or global audio adjustment.
tick:
    cbz x0,done
    adrp x9,state
    add x9,x9,:lo12:state
    ldr x8,[x9]
    cmp x8,x0
    b.ne done
    adrp x10,lhdc
    add x10,x10,:lo12:lhdc
    ldr w11,[x10,#0x44]
    cmp w11,#13
    b.ne done
    ldr w11,[x0,#0x17e0]
    cmp w11,#1
    b.ne done
    ldr w11,[x0,#0x1794]
    mov w12,#48000
    cmp w11,w12
    b.ne done
    ldr w11,[x0,#0x17c4]
    cmp w11,#660
    b.ne done
    ldr w11,[x0,#0x17b8]
    cmp w11,#50
    b.ne done
    ldr x11,[x0,#0x1788]
    cmp x11,#15
    b.ne done
    ldr x11,[x0,#0x1780]
    adrp x12,table48
    add x12,x12,:lo12:table48
    cmp x11,x12
    b.ne done
    ldr w12,[x0,#0x17ac]
    cmp w12,#5
    b.lo done
    cmp w12,#12
    b.hi done
    ldr w13,[x0,#0x17b0]
    cmp w13,#3
    b.hi done
    add x8,x0,#1,lsl #12
    ldrb w8,[x8,#0x7d8]
    cbnz w8,done
    ldr w14,[x0,#0x17a0]
    // Map requested kbps through the actual 48k encoder table.
    mov w15,#1
scan:
    ldr w8,[x11,w15,uxtw #2]
    cmp w14,w8
    b.eq mapped
    add w15,w15,#1
    cmp w15,#6
    b.ls scan
    b done
mapped:
    cmp w15,w12
    b.hi done
    cmp w15,w13
    b.lo done
    // A sustained 200 ms target is a low-delay hint on these buds.
    // 400 ms clears it. Short fluctuating values do not force a rate.
    adrp x8,delay
    ldrh w8,[x8,:lo12:delay]
    ldp w14,w16,[x9,#20]
    cmp w8,#2000
    b.ne normalcheck
    cmp w14,#110
    b.hs hintdone
    add w14,w14,#1
    cmp w14,#110
    b.lo hintdone
    mov w16,#1
    b hintdone
normalcheck:
    cmp w8,#4000
    b.eq normal
    cbz w16,normal
    subs w14,w14,#1
    b.hi hintdone
normal:
    mov w14,wzr
    mov w16,wzr
hintdone:
    stp w14,w16,[x9,#20]
    ldr w10,[x10,#0x14]
    ldp w11,w14,[x9,#8]
    ldr w8,[x9,#16]
    // A negative counter is a hard retry hold. It applies even at depth 11+.
    tbz w8,#31,regular_hold
    add w8,w8,#1
    str w8,[x9,#16]
    b done
regular_hold:
    cbz w8,pressure
    sub w8,w8,#1
    str w8,[x9,#16]
pressure:
    // Earlier intervention under a sustained short delay. Normal
    // scheduling jitter of 0-2 packets must never reduce quality.
    mov w17,#5
    sub w17,w17,w16
    cmp w10,w17
    b.lo healthy
    // A single busy tick costs 240 ms of clean credit. Genuine
    // congestion still triggers a full reset when the rate drops.
    subs w11,w11,#24
    csel w11,w11,wzr,hs
    str w11,[x9,#8]
    add w14,w14,#1
    str w14,[x9,#12]
    cmp w10,#11
    b.hs down
    cbnz w8,done
    mov w17,#10
    sub w17,w17,w16,lsl #2
    cmp w14,w17
    b.lo done
down:
    cmp w15,#1
    b.ls done
    cmp w15,w13
    b.ls done
    sub w14,w15,#1
    // Save airtime promptly on deep backlogs, never undercut min.
    cmp w10,#11
    b.lo fallback
    cmp w14,#3
    b.ls fallback
    mov w14,#3
fallback:
    ldr w12,[x9,#28]
    cmp w12,#3
    b.hs penalty
    add w12,w12,#1
penalty:
    str w12,[x9,#28]
    mov w11,#22
    b adjust
healthy:
    str wzr,[x9,#12]
    cmp w10,#2
    b.hi noisy
    cbnz w8,done
    // In a clear link, retain the highest proven 48k target.
    // Above 400 only if the negotiated maximum advertises it.
    cmp w15,#6
    b.hs ceiling
    cmp w15,w12
    b.hs ceiling
    add w11,w11,#1
    str w11,[x9,#8]
    ldr w8,[x9,#28]
    mov w17,#250
    cmp w15,#4
    b.lo threshold
    mov w17,#400
    // Add two seconds per recent drop, capped at ten seconds total.
    mov w14,#200
    madd w17,w8,w14,w17
threshold:
    cmp w11,w17
    b.lo done
    add w14,w15,#1
    mov w11,#10
    b adjust
noisy:
    // Charge for transient pressure without forgetting the entire window.
    // Persistent backlog cannot earn upward credit.
    cmp w10,#3
    mov w14,#8
    mov w17,#16
    csel w14,w14,w17,eq
    subs w11,w11,w14
    csel w11,w11,wzr,hs
    str w11,[x9,#8]
    b done
ceiling:
    add w11,w11,#1
    cmp w11,#3000
    b.lo count
    str wzr,[x9,#28]
    mov w11,#0
count:
    str w11,[x9,#8]
    b done
adjust:
    ldr w12,[x0,#0x17ac]
    cmp w14,w12
    b.hi done
    cmp w14,w13
    b.lo done
    stp wzr,wzr,[x9,#8]
    str w11,[x9,#16]
    stp x29,x30,[sp,#-48]!
    mov x29,sp
    stp x0,x1,[sp,#16]
    str x9,[sp,#32]
    mov w1,w14
    mov w2,wzr
    bl rate_stock
    cbz w0,ok
    ldr x9,[sp,#32]
    mov w8,#-200
    str w8,[x9,#16]
ok:
    ldp x0,x1,[sp,#16]
    ldp x29,x30,[sp],#48
done:
    b block_stock
"""
LD = r"""
ENTRY(init)
SECTIONS {
 . = 0xe62730;
 .text : { *(.text*) }
 /DISCARD/ : { *(.comment*) *(.note*) }
}
state = 0xfcc600;
lhdc = 0xf3ec40;
delay = 0xf2eb78;
table48 = 0x12e0f0;
init_stock = 0x989a68;
reset_stock = 0x989514;
block_stock = 0x989ca4;
rate_stock = 0x3c308c;
"""
EDITS = (
    (0xd0, bytes.fromhex("30d7b10000000000"), bytes.fromhex("8cdab10000000000")),
    (0xd8, bytes.fromhex("30d7b10000000000"), bytes.fromhex("8cdab10000000000")),
    (0x148, bytes.fromhex("e895120000000000"), bytes.fromhex("2096120000000000")),
    (0x9878f4, bytes.fromhex("5d080094"), bytes.fromhex("8f6b1394")),
    (0x987e2c, bytes.fromhex("ba050094"), bytes.fromhex("626a1394")),
    (0x988124, bytes.fromhex("e0060094"), bytes.fromhex("a9691394")),
    (0xe62730,bytes(860),bytes.fromhex(
        "480b00d0080118911f7d00a91f7d01a9800300b4097097523f00096b4008587a60084d7ae10200549f000c71"
        "a008547a81020054e9060090290131912a4d40b95f150071e30100545f210071a80100542b5140b97f0d0071"
        "480100542ba940790b0100352b1140b97f090c71a10000542b0080522b51013984528052000100f9ae9cec17"
        "490b00d0290118913ffd00a93f0d00f9549bec17001600b4490b00d029011891280140f91f0100eb61150054"
        "ea0600904a0131914b4540b97f350071c11400540be057b97f050071611400540b9457b90c7097527f010c6b"
        "e11300540bc457b97f510a71811300540bb857b97fc90071211300540bc44bf97f3d00f1c11200540bc04bf9"
        "6c96ff908cc103917f010ceb211200540cac57b99f150071c31100549f310071881100540db057b9bf0d0071"
        "281100540804409108615f39c81000350ea057b92f00805268596fb8df01086ba0000054ef050011ff190071"
        "69ffff547d000014ff010c6b680f0054ff010d6b230f00546806009008f156792ec142291f411f7101010054"
        "dfb90171a2010054ce050011dfb901714301005430008052080000141f813e718000005470000034ce050071"
        "68000054ee031f2af0031f2a2ec102294a1540b92b394129281140b98800f83608050011281100b95e000014"
        "6800003408050051281100b9b10080523102104b5f01116bc30300546b6100716b219f1a2b0900b9ce050011"
        "2e0d00b95f2d0071c2000054e809003551018052310a104bdf01116b63090054ff05007129090054ff010d6b"
        "e9080054ee0500515f2d007183000054df0d0071490000546e0080522c1d40b99f0d0071420000548c050011"
        "2c1d00b9cb028052260000143f0d00b95f09007188020054c8060035ff19007122030054ff010c6be2020054"
        "6b0500112b0900b9281d40b9511f8052ff11007183000054113280520e19805211450e1b7f01116be3040054"
        "ee0500114b018052100000145f0d00710e01805211028052ce01911a6b010e6b6b219f1a2b0900b91c000014"
        "6b0500117fe12e71630000543f1d00b90b0080522b0900b9150000140cac57b9df010c6b48020054df010d6b"
        "030200543f7d01292b1100b9fd7bbda9fd030091e00701a9e91300f9e1030e2ae2031f2a8881d59780000034"
        "e91340f9e8188012281100b9e00741a9fd7bc3a8879cec17"
    )),
    (0xf1f5a8, bytes.fromhex("6849120000000000"), bytes.fromhex("a049120000000000")),
)
def require(test,why):
    if not test:raise ValueError(why)
def validate(data):
    h=hashlib.sha256(data).hexdigest()
    require(len(data)==SIZE and h in (R4,R6),'unsupported GZK4 LHDC base')
    for off,x,y in EDITS:
        require(data.startswith(y if h==R6 else x,off),'change differs at %x'%off)
    return h
def patch(data,*,revert=False):
    old=validate(data)
    new=R4 if revert else R6
    if old!=new:
        b=bytearray(data)
        for off,x,y in EDITS:b[off:off+len(x)]=x if revert else y
        data=bytes(b)
    require(validate(data)==new,'unexpected result')
    return data,dict(source_sha256=old,output_sha256=new,changed=old!=new,adaptive_lhdc=new==R6)

def update(path, action):
    info = path.lstat()
    require(stat.S_ISREG(info.st_mode) and info.st_nlink == 1 and info.st_size == SIZE,
            "expected one extracted regular JNI file without links")
    old = path.read_bytes()
    if action == "check":
        require(validate(old) == R6, "LHDCv5 adaptive correction missing")
    new, audit = patch(old, revert=action == "revert")
    if audit["changed"]:
        stage = None
        try:
            with tempfile.NamedTemporaryFile(dir=path.parent, prefix=".rate-", delete=False) as f:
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
        parser.exit(1, f"LHDCv5 rate: {exc}\n")


if __name__ == "__main__":
    main()
