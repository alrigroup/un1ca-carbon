#!/usr/bin/env python3
# Copyright (c) 2026 ALRI Development / Rezoss
# SPDX-License-Identifier: GPL-3.0-or-later
"""Signed OTA metadata & trust.der helper for UN1CA Carbon (dm1q).

Private signing keys (OFFICIAL_CARBON_KEYS) live outside the git tree on the
build PC (e.g. carbon_ours/security_keys/keys/ or UNICA_OTA_SIGNING_KEY).
Never commit private keys or unverified trust.der placeholders.
"""
import base64
import hashlib
import json
import os
import pathlib
import subprocess
import sys
import zipfile

MOD_ROOT = pathlib.Path(__file__).resolve().parent
REPO_ROOT = MOD_ROOT.parents[2]
TRUST = MOD_ROOT / 'trust.der'
DEFAULT_KEYS = [
    os.environ.get('UNICA_OTA_SIGNING_KEY', ''),
    str(REPO_ROOT / 'carbon_ours/security_keys/keys/unica_ota.pem'),
    str(REPO_ROOT / 'security/keys/unica_ota.pem'),
    str(REPO_ROOT / 'carbon_ours/security_keys/keys/platform.pk8'),
    str(pathlib.Path.home() / '.config/unica/carbon-ota-signing.pem'),
]


def resolve_signing_key(create_if_missing=False):
    for candidate in DEFAULT_KEYS:
        if candidate and pathlib.Path(candidate).is_file():
            return pathlib.Path(candidate)
    if not create_if_missing:
        raise ValueError(
            'OFFICIAL_CARBON_KEYS OTA signing key not found; set UNICA_OTA_SIGNING_KEY '
            'or place key at carbon_ours/security_keys/keys/unica_ota.pem'
        )
    target = pathlib.Path(
        os.environ.get('UNICA_OTA_SIGNING_KEY', str(pathlib.Path.home() / '.config/unica/carbon-ota-signing.pem'))
    )
    if TRUST.exists():
        raise ValueError('Signing key missing while trust.der exists; restore original OFFICIAL_CARBON_KEYS')
    target.parent.mkdir(parents=True, exist_ok=True)
    subprocess.run(
        ['openssl', 'genpkey', '-algorithm', 'RSA', '-pkeyopt', 'rsa_keygen_bits:3072', '-out', str(target)],
        check=True,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
    )
    target.chmod(0o600)
    return target


def ensure_key(create_if_missing=False):
    key = resolve_signing_key(create_if_missing=create_if_missing)
    # Support both PEM private keys and PKCS#8 DER (.pk8) keys
    key_args = ['-inform', 'DER'] if key.suffix == '.pk8' else []
    public = subprocess.check_output(['openssl', 'pkey', *key_args, '-in', str(key), '-pubout', '-outform', 'DER'])
    if TRUST.exists() and TRUST.read_bytes() != public:
        raise ValueError('Active signing key does not match carbon_ota/ota/trust.der')
    if not TRUST.exists():
        TRUST.parent.mkdir(parents=True, exist_ok=True)
        TRUST.write_bytes(public)
    return key, public


def envelope(payload):
    key, _ = ensure_key()
    keyform = ['-keyform', 'DER'] if key.suffix == '.pk8' else []
    raw = json.dumps(payload, sort_keys=True, separators=(',', ':')).encode()
    signature = subprocess.run(
        ['openssl', 'dgst', '-sha256', '-sign', str(key), *keyform],
        input=raw,
        capture_output=True,
        check=True,
    ).stdout
    return json.dumps(
        {'payload': base64.b64encode(raw).decode(), 'signature': base64.b64encode(signature).decode()},
        separators=(',', ':'),
    ).encode()


def props(archive):
    return dict(line.split('=', 1) for line in archive.read('build_info.txt').decode().splitlines() if '=' in line)


def hash_stream(stream):
    digest = hashlib.sha256()
    while chunk := stream.read(1024 * 1024):
        digest.update(chunk)
    return digest.hexdigest()


def package(directory, old_zip, new_zip):
    with zipfile.ZipFile(old_zip) as old_arc, zipfile.ZipFile(new_zip) as new_arc:
        source, target = props(old_arc), props(new_arc)
    metadata = {
        'schema': 1,
        'device': 'dm1q',
        'base_timestamp': source['timestamp'],
        'target_timestamp': target['timestamp'],
        'base_version': source['version'],
        'target_version': target['version'],
        'entries': {},
    }
    for f in sorted(directory.rglob('*')):
        if not f.is_file():
            continue
        name = f.relative_to(directory).as_posix()
        if name in ('unica/ota/update.json', 'unica/ota/update.properties'):
            continue
        with f.open('rb') as stream:
            metadata['entries'][name] = hash_stream(stream)
    props_file = directory / 'unica/ota/update.properties'
    props_file.parent.mkdir(parents=True, exist_ok=True)
    props_file.write_text(
        f"device=dm1q\nbase_timestamp={metadata['base_timestamp']}\ntarget_timestamp={metadata['target_timestamp']}\n"
    )
    metadata['entries']['unica/ota/update.properties'] = hashlib.sha256(props_file.read_bytes()).hexdigest()
    (props_file.parent / 'update.json').write_bytes(envelope(metadata))


def package_full(directory):
    info_path = directory / 'build_info.txt'
    if not info_path.is_file():
        raise ValueError(f'Missing build_info.txt in {directory}')
    target = dict(
        line.split('=', 1)
        for line in info_path.read_text().splitlines()
        if '=' in line
    )
    metadata = {
        'schema': 1,
        'device': target.get('device', 'dm1q'),
        'base_timestamp': '0',
        'target_timestamp': target['timestamp'],
        'base_version': 'any',
        'target_version': target['version'],
        'entries': {},
    }
    for f in sorted(directory.rglob('*')):
        if not f.is_file():
            continue
        name = f.relative_to(directory).as_posix()
        if name in ('unica/ota/update.json', 'unica/ota/update.properties', 'rom.zip'):
            continue
        with f.open('rb') as stream:
            metadata['entries'][name] = hash_stream(stream)
    props_file = directory / 'unica/ota/update.properties'
    props_file.parent.mkdir(parents=True, exist_ok=True)
    props_file.write_text(
        f"device={metadata['device']}\nbase_timestamp=0\ntarget_timestamp={metadata['target_timestamp']}\n"
    )
    metadata['entries']['unica/ota/update.properties'] = hashlib.sha256(props_file.read_bytes()).hexdigest()
    (props_file.parent / 'update.json').write_bytes(envelope(metadata))
    print(f"Embedded signed Carbon Full OTA metadata ({len(metadata['entries'])} entries)")


def sidecar(archive):
    with zipfile.ZipFile(archive) as arc:
        inner = json.loads(arc.read('unica/ota/update.json'))
        payload = json.loads(base64.b64decode(inner['payload']))
    payload.pop('entries', None)
    payload.update(filename=archive.name, size=archive.stat().st_size)
    with archive.open('rb') as stream:
        payload['sha256'] = hash_stream(stream)
    output = pathlib.Path(str(archive) + '.ota.json')
    with output.open('xb') as f:
        f.write(envelope(payload))
    print('Signed Carbon OTA catalog record: ' + str(output))


if __name__ == '__main__':
    if len(sys.argv) < 2:
        raise SystemExit('Usage: ota_metadata.py <key|key-init|package|full|sidecar> ...')
    cmd = sys.argv[1]
    if cmd == 'key':
        ensure_key(create_if_missing=False)
        print('Verified trust.der against OFFICIAL_CARBON_KEYS:', TRUST)
    elif cmd == 'key-init':
        ensure_key(create_if_missing=True)
        print('Generated trust.der:', TRUST)
    elif cmd == 'package':
        package(*(pathlib.Path(p) for p in sys.argv[2:]))
    elif cmd == 'full':
        package_full(pathlib.Path(sys.argv[2]))
    elif cmd == 'sidecar':
        sidecar(pathlib.Path(sys.argv[2]))
    else:
        raise SystemExit('Unknown command: ' + cmd)
