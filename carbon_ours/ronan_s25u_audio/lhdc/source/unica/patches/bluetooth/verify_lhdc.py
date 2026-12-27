#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Check the Bluetooth APEX actually present in the completed work tree."""
from pathlib import Path
import hashlib
import io
import json
import shutil
import subprocess
import sys
import tempfile
import zipfile
from lhdc import patch, require


def check_apk(data):
    with zipfile.ZipFile(io.BytesIO(data)) as apk:
        dex = [apk.read(n) for n in apk.namelist() if n.startswith('classes') and n.endswith('.dex')]
    for item in (b'bluetooth.a2dp.source.lhdcv5_priority.config', b'LHDCV5',
                 b'mA2dpSourceCodecPriorityLhdcv5', b'setExtendedCodecType'):
        require(any(item in b for b in dex), 'Missing Bluetooth capability '+item.decode())


def verify(apex):
    tool=shutil.which('debugfs') or '/usr/sbin/debugfs'
    with tempfile.TemporaryDirectory(prefix='dm3q-bt-') as tmp, zipfile.ZipFile(apex) as z:
        img=Path(tmp)/'payload.img'
        img.write_bytes(z.read('apex_payload.img'))
        def read(cmd):
            return subprocess.check_output([tool,'-R',cmd,str(img)],stderr=subprocess.PIPE,timeout=60)
        lib=read('cat /lib64/libbluetooth_jni.so')
        out,report=patch(lib)
        import lhdc_mask, lhdc_pcm, lhdc_queue, lhdc_abr
        require(lhdc_abr.validate(lib) == lhdc_abr.R6, "Missing LHDC feedback")
        queued = lhdc_abr.patch(lib, revert=True)[0]
        require(lhdc_abr.patch(queued)[0] == lib, "Incorrect LHDC feedback")
        require(lhdc_queue.validate(queued) == lhdc_queue.R4, "Missing LHDC packet correction")
        routed = lhdc_queue.patch(queued, revert=True)[0]
        require(lhdc_queue.patch(routed)[0] == queued, "Incorrect LHDC queue correction")
        require(lhdc_mask.validate(routed) == lhdc_mask.MASK, 'Missing LHDC callback mapping')
        pcm_only = lhdc_mask.patch(routed, revert=True)[0]
        require(lhdc_pcm.validate(pcm_only) == lhdc_pcm.R3, 'Missing Samsung LHDC software route')
        before = lhdc_pcm.patch(pcm_only, revert=True)[0]
        require(lhdc_mask.patch(lhdc_pcm.patch(before)[0])[0] == routed, 'Unexpected JNI differences')
        require(lib==out, 'Packaged Bluetooth JNI still disables LHDC V5')
        subdirs=[x.split('/')[5] for x in read('ls -p /app').decode().splitlines()
                 if x.startswith('/') and len(x.split('/'))>5 and x.split('/')[5].startswith('Bluetooth')]
        require(len(subdirs)==1, 'Expected one Bluetooth package')
        apk=read('cat /app/'+subdirs[0]+'/Bluetooth.apk')
        check_apk(apk)
        print(json.dumps(dict(package='com.android.bt',codec=report['codec'],jni=report['output_sha256'],
                              service=hashlib.sha256(apk).hexdigest(),native_selector='enabled',software_pcm=True,lhdc_callback_mask=16384,sequence_protected=True,adaptive_lhdc=True),sort_keys=True))


if __name__=='__main__':
    verify(Path(sys.argv[1]))
