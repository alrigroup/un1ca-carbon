#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Reproduce the dm3q S25 Ultra audio stack from the original GZK4 and DZL1 trees."""
from pathlib import Path
import argparse, hashlib, json
from policy import require, registrations, split_policy
import routing, port_speaker_curves, speaker_eq

ROOT = Path(__file__).resolve().parents[1]
P = 'system/system/lib64/libaudiopolicymanagerdefault.so'
C = 'system/system/etc/audio_effects_common.conf'
T = 'vendor/etc/SoundBoosterParam.txt'
S = 'system/system/etc/stage_policy.conf'
H = ['system/system/bin/audioserver','system/system/lib64/libaudioflinger.so']

def sha(b):
    return hashlib.sha256(b).hexdigest()

def verified(folder, keys):
    result = {}
    for n,h in keys.items():
        path = folder / n
        require(path.resolve() == path and path.is_file(), 'Bad path ' + n)
        b = path.read_bytes()
        require(sha(b) == h, 'Unexpected input ' + n)
        result[n] = b
    return result

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('stock',type=Path)
    parser.add_argument('donor',type=Path)
    parser.add_argument('output',type=Path)
    args = parser.parse_args()
    stock, donor, output = (x.resolve() for x in (args.stock,args.donor,args.output))
    for root in (stock, donor, ROOT):
        require(root not in output.parents and output != root, 'Use a new directory outside the trees')
    spec = json.loads((ROOT/'manifest.json').read_text())
    target = verified(stock,{**spec['target'],**spec['keep']})
    source = verified(donor,spec['donor'])
    for config in (source[C],target[C]):
        require(registrations(config.decode()) == json.loads((ROOT/'reference/effects.json').read_text()), 'UUID mismatch')
    audio = {n:b for n,b in source.items() if n not in (P,C,S)}
    require(len(audio) == 35, 'Unexpected number of donor files')
    for n in H:
        audio[n] = routing.align_connection(source[n],target[P])
    policy, changes = split_policy(target[S].decode(),source[S].decode())
    require(changes['changed'] == json.loads((ROOT/'reference/CoreFx-edits.json').read_text()), 'Policy edits differ')
    audio[P] = port_speaker_curves.patch(target[P],source[P])
    speaker_eq.update(audio, target, policy)
    require({n:sha(b) for n,b in audio.items()} == spec['audio'], 'Audio output mismatch')
    output.mkdir(parents=True,exist_ok=False)
    for n,b in audio.items():
        dest = output/'payload'/n
        dest.parent.mkdir(parents=True,exist_ok=True)
        dest.write_bytes(b)
        dest.chmod(int(spec['metadata'][n][4],8))
        require(dest.read_bytes() == (ROOT/'payload'/n).read_bytes(), 'Prebuilt mismatch ' + n)
    print('Reproduced all 40 audio files.')

if __name__ == '__main__':
    main()
