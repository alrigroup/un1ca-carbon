#!/usr/bin/env python3
"""Stage a dm3q overlay outside the UN1CA work tree. No edits to the source tree."""
import argparse,hashlib,json,sys
from pathlib import Path
import audio_features

root=Path(__file__).resolve().parents[1]
spec=json.loads((root/'manifest.json').read_text())
def check(ok,why):
    if not ok: raise ValueError(why)
def digest(b):return hashlib.sha256(b).hexdigest()
def get(folder,n):
    p=folder/n
    check(p.resolve()==p and p.is_relative_to(folder) and p.is_file(),'Missing or redirected '+n)
    return p.read_bytes()
def fields(n):
    v=spec['metadata'][n]
    check(v[0]+'/'+v[1]==n and v[0] in ('system','vendor') and '..' not in n.split('/'),'Bad path')
    return v
def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('work',type=Path)
    parser.add_argument('out',type=Path)
    parser.add_argument('--signed-lhdc',action='store_true',help='Use only if the Bluetooth package and payload keys match')
    args=parser.parse_args()
    w=args.work.resolve(strict=True)
    dst=args.out.resolve()
    check(all(dst!=f and f not in dst.parents for f in (root,w)) and not dst.exists(),'Use a new directory outside the kit and work tree')
    check(b'S918BXXSAGZK4' in get(w,'system/system/build.prop') or b'S918BXXSAGZK4' in get(w,'vendor/build.prop'),'Check actual GZK4 target')
    for n,h in spec['keep'].items():
        check(digest(get(w,n))==h,'Resolve target difference first: '+n)
    for n,h in spec['target'].items():
        if n.endswith('.so') or n.endswith('SoundBoosterParam.txt'):
            check(digest(get(w,n)) in (h,spec['audio'][n]), 'Review the existing speaker file '+n)
    engine='system/system/lib64/lib_SAG_EQ_ver2060.so'
    if (w/engine).exists():
        check(digest(get(w,engine)) in (spec['donor'][engine],spec['audio'][engine]),'Review the existing EQ engine')
    sets=[('payload','audio')]
    if args.signed_lhdc:sets.append(('LHDC/payload','bluetooth'))
    stage={}
    for folder,key in sets:
        for n,h in spec[key].items():
            b=get(root/folder,n)
            check(digest(b)==h,'Check '+n)
            stage[n]=b
    for n in spec['features']:
        stage[n]=audio_features.transform(get(w,n),audio_features.FEATURES[n])
    for n in stage:
        fields(n)
        check((w/n).resolve()==w/n,'Redirected target '+n)
    obsolete=[]
    for n,h in spec['remove_if_exact'].items():
        if not (w/n).exists() and not (w/n).is_symlink(): continue
        check(digest(get(w,n))==h,'Review different existing provider '+n)
        obsolete.append(n)
    dst.mkdir(parents=True)
    for n in sorted(stage):
        f=dst/n
        f.parent.mkdir(parents=True,exist_ok=True)
        f.write_bytes(stage[n])
        f.chmod(int(fields(n)[4],8))
    (dst/'files.tsv').write_text(''.join('\t'.join(fields(n))+'\n' for n in sorted(stage)))
    (dst/'SHA256SUMS').write_text(''.join(digest(stage[n])+'  '+n+'\n' for n in sorted(stage)))
    (dst/'review.tsv').write_text(''.join(spec['remove_if_exact'][n]+'\t'+n+'\n' for n in obsolete))
    print(len(stage),'files staged.',len(obsolete),'old imports to review. Work tree unchanged.')
if __name__=='__main__':
    try:main()
    except (OSError,ValueError) as e:sys.exit(str(e))
