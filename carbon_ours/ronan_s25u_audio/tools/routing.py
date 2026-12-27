# SPDX-License-Identifier: GPL-3.0-or-later
"""Adapt only the device-connection callback to the active policy manager."""
import struct
from policy import require

NEW = b'l_device_connect'
CLASSIC = b'connect'
MANAGER = b'_ZN7android14AudioParameter16keyDeviceConnectE'
REGISTRATION = {-56:b'g_voice_booster_preset',-28:b'g_voice_booster_preset_all',28:b'g_hw_display_rotation'}


def signed(v,bits):
    return v - (1<<bits) if v & (1<<(bits-1)) else v


def section_map(b):
    require(b[:7]==b'\x7fELF\x02\x01\x01' and struct.unpack_from('<HH',b,16)==(3,183),'Expected ARM64 ELF')
    h=struct.unpack_from('<HHIQQQIHHHHHH',b,16)
    off,sz,n,idx=h[5],*h[-3:]
    require(sz==64 and 0<idx<n and off+sz*n<=len(b),'Malformed sections')
    sections=[struct.unpack_from('<IIQQQQIIQQ',b,off+sz*i) for i in range(n)]
    t=sections[idx]
    strings=b[t[4]:t[4]+t[5]]
    return {strings[s[0]:strings.index(b'\0',s[0])]:s for s in sections}


def key_for(manager):
    classic=MANAGER+b'\0' in manager
    modern=b'\0'+NEW+b'\0' in manager
    require(classic != modern, 'Ambiguous policy manager connection event')
    return CLASSIC if classic else NEW


def align_connection(binary, manager):
    key=key_for(manager)
    def has(name):
        return binary.count(b'\0'+name+b'\0')
    require(has(NEW)+has(CLASSIC)==1, 'Expected one device-connection callback')
    if has(key):
        return binary
    require(key==CLASSIC, 'Cannot expand a short connection key')
    sections=section_map(binary)
    ro,code=sections[b'.rodata'],sections[b'.text']
    start=binary.index(b'\0'+NEW+b'\0')+1
    require(ro[4]<=start and start+len(NEW)<ro[4]+ro[5] and not ro[2]&5, 'Expected read-only data')
    addr=start-ro[4]+ro[3]
    for va in range(addr,addr+len(NEW)+1):
        require(struct.pack('<Q',va) not in binary,'Unexpected pointer to the event name')
    def target(i):
        a,b=struct.unpack_from('<II',binary,code[4]+i-4)
        if a&0x9f00001f!=0x90000001 or b&0xffc003ff!=0x91000021:
            return -1
        page=((code[3]+i-4)&~4095)+4096*signed(((a>>5)&0x7ffff)*4+((a>>29)&3),21)
        return page+((b>>10)&4095)
    refs=[i for i in range(4,code[5],4) if addr<=target(i)<=addr+len(NEW)]
    require(len(refs)==1 and target(refs[0])==addr, 'Ambiguous callback references')
    at=refs[0]
    for offset,expected in REGISTRATION.items():
        p=target(at+offset)-ro[3]+ro[4]
        require(p>=ro[4] and binary[p:p+len(expected)+1]==expected+b'\0','Unexpected callback table')
    for s in [b'connection mConnectedDevice[%x]',b'l_a2dp_reconfig',b'bt reconfig case, do not update device connection time']:
        require(s in binary, 'Missing connection logic')
    result=binary[:start]+CLASSIC.ljust(len(NEW),b'\0')+binary[start+len(NEW):]
    require(len(binary)==len(result) and result[code[4]:code[4]+code[5]]==binary[code[4]:code[4]+code[5]],
            'Connection change affected code')
    return result
