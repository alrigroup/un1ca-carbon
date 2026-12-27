#!/usr/bin/env python3
"""Read back selected UN1CA files, metadata and the six effect UUIDs after the merge."""
from pathlib import Path
import argparse,hashlib,json
from policy import require, registrations
import audio_features

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('work',type=Path)
    parser.add_argument('stage',type=Path)
    args=parser.parse_args()
    w=args.work.resolve(strict=True)
    s=args.stage.resolve(strict=True)
    root=Path(__file__).resolve().parents[1]
    manifest=json.loads((root/'manifest.json').read_text())
    audio_features.stage(w)
    fs={}
    labels={}
    for part in ('system','vendor'):
        fs[part]=[l.split() for l in (w/'configs'/('fs_config-'+part)).read_text().splitlines() if l.strip()]
        labels[part]=[l.split() for l in (w/'configs'/('file_context-'+part)).read_text().splitlines() if l.strip()]
    staged={}
    for l in (s/'SHA256SUMS').read_text().splitlines():
        h,n=l.split('  ',1)
        require(n not in staged and n in manifest['metadata'],'Unknown or repeated file '+n)
        staged[n]=h
    expected=manifest['audio'].copy()
    if set(staged).intersection(manifest['bluetooth']):
        expected.update(manifest['bluetooth'])
    require(set(staged)==set(expected)|set(manifest['features']),'Incomplete file set')
    for n,h in staged.items():
        f=w/n
        require(f.resolve()==f and f.is_file() and hashlib.sha256(f.read_bytes()).hexdigest()==h and h==expected.get(n,h),'Wrong file '+n)
        part,rel,uid,gid,mode,label=manifest['metadata'][n]
        path=rel if part=='system' else n
        items=[row[1:] for row in fs[part] if row[0]==path]
        require(items==[[uid,gid,mode,'capabilities=0x0']],'Ownership or mode '+path+' '+str(items))
        items=[row[1:] for row in labels[part] if row[0].lstrip('/').replace('\\','')==path]
        require(items==[[label]],'SELinux context '+path+' '+str(items))
    for n,h in manifest['keep'].items():
        if n in staged:continue
        require(hashlib.sha256((w/n).read_bytes()).hexdigest()==h,'Board baseline changed '+n)
    for n in manifest['remove_if_exact']:
        require(not (w/n).exists() and not (w/n).is_symlink(),'Inspect old donor file '+n)
    require(registrations((w/'system/system/etc/audio_effects_common.conf').read_text())==json.loads((root/'reference/effects.json').read_text()),'Effect UUID mismatch')
    print(len(staged),'files, metadata, board dependencies, effects and features verified.')
if __name__=='__main__':main()
