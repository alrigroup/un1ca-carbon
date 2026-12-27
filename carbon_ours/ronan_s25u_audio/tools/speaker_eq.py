#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Build the default dm3q speaker profile. Inputs are hash-checked by rebuild_audio.py."""
import struct
from policy import require, parse, BOOST, EQ

LIB = 'system/system/lib64/'
ENGINE = LIB + 'lib_SAG_EQ_ver2060.so'
BOOSTER = LIB + 'lib_SoundBooster_ver1100.so'
WRAPPER = LIB + 'libsamsungSoundbooster_plus_legacy.so'
POLICY = LIB + 'libaudiopolicymanagerdefault.so'
PARAM = 'vendor/etc/SoundBoosterParam.txt'
STAGE = 'system/system/etc/stage_policy.conf'


def eq_table(original):
    """Preserve every original calibration row, including channel differences."""
    require(original.endswith(b'\n') and not any(l.startswith(b'E') for l in original.splitlines()),
            'Expected the original GZK4 calibration table')
    rows = []
    for side in 'AB':
        for mode in 'FM':
            for bank in 'ABCDE':
                values = [0] * 24
                if bank != 'E':
                    values = [1, 1,120,100,2, 1,650,620,0, 1,2100,1300,0,
                              1,5000,1800,0, 1,8000,2000,0, -1,-1,-1]
                    if bank in 'ABC':
                        values[4:9] = [3, 1,95,108,1]
                        if mode == 'M':
                            values[9:17] = [1,176,78,1, 1,220,92,1]
                tag = 'E' + side + mode + bank
                require(len(values) == 24, tag)
                rows.append(tag + ',' + ','.join(map(str, values)) + '\n')
    return original + ''.join(rows).encode('ascii')


def selector(data, offset, end):
    original = (0,0,0,0,0,0,1,1,1,2,2,3,3,3,4,4)
    require(struct.unpack_from('<16i', data, offset) == original, 'Unexpected bank map')
    return data[:offset] + struct.pack('<16i', *([0]*12 + end)) + data[offset+64:]


def routes(text):
    tree = parse(text)
    lines = text.splitlines(True)
    edits = []
    for path,device in [('a2dp','ALL_A2DP'), ('suboutput','BLE_HEADSET'), ('usb','ALL_USB')]:
        out = tree.child(path).child('output')
        require(out.fields['opendevice'][0] == 'AUDIO_DEVICE_OUT_' + device, path)
        node = out.child('main').child('dynamic')
        require([x.name for x in node.children] == ['sub1'], path)
        sub = node.child('sub1')
        require(sub.fields['streamtype'][0] == 'AUDIO_STREAM_MUSIC', path)
        edits.append((sub.start+1, sub.end, '                    streamtype AUDIO_STREAM_MUSIC\n'
                                           '                    prefx STAGE_EFFECT_NONE\n'
                                           '                    postfx STAGE_EFFECT_NONE\n'))
    for path in ('primary','media','low','low_media','fast_media','fastmixer'):
        out = tree.child(path).child('output')
        require(out.fields['opendevice'][0] == 'AUDIO_DEVICE_OUT_SPEAKER', path)
        node = out.child('main').child('normal')
        require(node.fields['postfx'][0] == BOOST + '|' + EQ, path)
        block = ''
        for kind in ('SYSTEM','RING','NOTIFICATION'):
            block += ('                speaker_' + kind.lower() + ' {\n'
                      '                    streamtype AUDIO_STREAM_' + kind + '\n'
                      '                    prefx STAGE_EFFECT_NONE\n'
                      '                    postfx STAGE_EFFECT_NONE\n'
                      '                    integ-pre ' + BOOST + ':lazy\n'
                      '                    integ-post ' + EQ + ':lazy\n'
                      '                }\n')
        edits.append((node.end, node.end, block))
    for start, end, value in sorted(edits, reverse=True):
        lines[start:end] = [value]
    result = ''.join(lines)
    parse(result)
    return result.encode()


def update(audio, target, policy):
    audio[STAGE] = routes(policy)
    audio[PARAM] = eq_table(target[PARAM])
    audio[ENGINE] = selector(audio[ENGINE], 0xd7a8, [3,3,4,4])
    audio[BOOSTER] = selector(target[BOOSTER], 0x45720, [2,3,4,4])
    # Align the private detector with the music row used by the policy manager.
    detector = audio[POLICY][0x117114:0x117114+68]
    original = target[WRAPPER]
    require(original[0x50cc:0x50cc+68] == target[POLICY][0x117114:0x117114+68],
            'Unexpected GZK4 detector')
    audio[WRAPPER] = original[:0x50cc] + detector + original[0x50cc+68:]
