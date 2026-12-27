#!/usr/bin/env python3
"""Stage only the three S25 audio floating features in a merged dm3q work tree."""
import argparse
from pathlib import Path
import re
import sys
import xml.etree.ElementTree as ET

SOUND = 'SEC_FLOATING_FEATURE_AUDIO_CONFIG_SOUNDALIVE_VERSION'
MSS = 'SEC_FLOATING_FEATURE_AUDIO_CONFIG_MULTISOURCE_SEPARATOR'
PREFIX = 'eq_custom,uhq_onoff,karaoke,adapt,spk_stereo,dvfs_20_percent,dvfs_max_45_percent,'
FEATURES = {
    'system/system/etc/floating_feature.xml': {
        SOUND: PREFIX + 'voice_boost',
        MSS: '{FastScanning_6, SourceSeparator_4, Version_1.3.0}',
    },
    'vendor/etc/floating_feature.xml': {
        SOUND: PREFIX + 'volume_normalize',
    },
}
ROOT = 'SecFloatingFeatureSet'


def need(value, message):
    if not value:
        raise ValueError(message)


def parse(text, keys):
    need('<!DOCTYPE' not in text and '<!ENTITY' not in text, 'Unexpected document declaration')
    root = ET.fromstring(text)
    need(root.tag == ROOT, 'Unexpected floating-feature XML root')
    for key in keys:
        hits = list(root.iter(key))
        need(len(hits) <= 1, 'Duplicate ' + key)
        if hits:
            item = hits[0]
            need(item in root and not item.attrib and not len(item), 'Review XML structure for ' + key)
    need(root.find(SOUND) is not None, 'Expected existing SoundAlive entry')
    return root


def unrelated(root, keys):
    return [(e.tag, ET.tostring(e).rstrip()) for e in root if e.tag not in keys]


def transform(content, features):
    text = content.decode('utf-8')  # Retain any BOM and original line endings.
    original = parse(text, features)
    for key, value in features.items():
        opening = '<' + key + '>'
        closing = '</' + key + '>'
        if original.find(key) is None:
            need(key == MSS and ('<' + key) not in text, 'Ambiguous definition for ' + key)
            end = '</' + ROOT + '>'
            need(text.count(end) == 1, 'Ambiguous root closing tag')
            pos = text.index(end)
            pos = text.rfind('\n', 0, pos) + 1
            need(text[pos:].strip() == end, 'Expected closing tag on a separate line')
            newline = '\r\n' if '\r\n' in text else '\n'
            text = text[:pos] + '    ' + opening + value + closing + newline + text[pos:]
        else:
            expr = re.escape(opening) + r'[^<]*' + re.escape(closing)
            text, count = re.subn(expr, lambda match: opening + value + closing, text)
            need(count == 1, 'Expected a single simple entry for ' + key)
    new = parse(text, features)
    need(unrelated(original, features) == unrelated(new, features), 'Unexpected change to other fields')
    for key, value in features.items():
        need(new.findtext(key) == value, 'Failed to stage ' + key)
    return text.encode('utf-8')


def stage(work, destination=None):
    """Check the merged tree or generate both XMLs in a fresh staging directory."""
    work = Path(work).resolve(strict=True)
    rendered = {}
    changed = []
    for rel, features in FEATURES.items():
        path = work / rel
        need(path.resolve() == path and path.is_file(), 'Missing or redirected ' + rel)
        raw = path.read_bytes()
        new = transform(raw, features)
        need(transform(new, features) == new, 'Non-idempotent transformation for ' + rel)
        rendered[rel] = new
        if new != raw:
            changed.append(rel)
    if destination is None:
        need(not changed, 'Audio fields need updating in ' + ', '.join(changed))
        return
    dst = Path(destination)
    need(not dst.is_symlink(), 'Refusing symlink output')
    dst = dst.resolve()
    need(dst != work and work not in dst.parents, 'Use a staging directory outside the merged tree')
    dst.mkdir(parents=True, exist_ok=True)
    need(not any(dst.iterdir()), 'Use an empty staging directory')
    for rel, data in rendered.items():
        path = dst / rel
        path.parent.mkdir(parents=True, exist_ok=True)
        with path.open('xb') as f:
            f.write(data)
        need(path.read_bytes() == data, 'Failed to verify ' + rel)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument('--check', metavar='WORK_DIR', type=Path)
    mode.add_argument('--stage', nargs=2, metavar=('WORK_DIR', 'EMPTY_DIR'), type=Path)
    options = parser.parse_args()
    if options.check is not None:
        stage(options.check)
        print('Three floating-feature entries checked.')
    else:
        stage(*options.stage)
        print('Two floating-feature XML files staged. Input files unchanged.')


if __name__ == '__main__':
    try:
        main()
    except (ValueError, OSError, ET.ParseError) as error:
        print('audio_features.py: ' + str(error), file=sys.stderr)
        sys.exit(1)
