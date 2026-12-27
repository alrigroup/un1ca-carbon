#!/usr/bin/env python3
"""Assemble the supplied LHDC routine and compare the linked bytes to the JNI patch."""
import os, sys, tempfile, subprocess, hashlib
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'LHDC/source/unica/patches/bluetooth'))
from lhdc_abr import ASM,LD,EDITS
with tempfile.TemporaryDirectory() as scratch:
    tmp=Path(scratch)
    (tmp/'rate.s').write_text(ASM)
    (tmp/'rate.ld').write_text(LD)
    subprocess.run([os.environ.get('CLANG','clang-18'),'--target=aarch64-linux-android','-c','rate.s','-o','rate.o'],cwd=tmp,check=True)
    subprocess.run([os.environ.get('LLD','ld.lld-18'),'--no-relax','-T','rate.ld','--oformat=binary','-o','rate.bin','rate.o'],cwd=tmp,check=True)
    actual=(tmp/'rate.bin').read_bytes()
    expected,=[v for at,old,v in EDITS if at==0xe62730]
    if actual!=expected:sys.exit('Linked rate routine differs, length '+str(len(actual)))
    print('LHDC feedback routine',len(actual),'bytes',hashlib.sha256(actual).hexdigest())
