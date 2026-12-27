#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Merge the donor's split speaker effects without replacing dm3q routing."""
import re

class Node:

    def __init__(self, name, parent=None, start=0):
        self.name = name
        self.parent = parent
        self.start = start
        self.end = 0
        self.children = []
        self.fields = {}

    def child(self, name):
        matches = [x for x in self.children if x.name == name]
        if len(matches) != 1:
            raise ValueError(f'{self.name}: expected one {name} block, found {len(matches)}')
        return matches[0]

def parse(s):
    root = Node('root')
    n = root
    for i, l in enumerate(s.splitlines(True)):
        q = l.strip()
        if not q or q.startswith('#'):
            continue
        if q.endswith('{'):
            c = Node(q[:-1].strip(), n, i)
            n.children.append(c)
            n = c
        elif q == '}':
            if n is root:
                raise ValueError(f'Unmatched closing brace on line {i + 1}')
            n.end = i
            n = n.parent
        else:
            k, v = q.split(None, 1)
            if k in n.fields:
                raise ValueError((n.name, k))
            n.fields[k] = (v, i)
    if not n is root:
        raise ValueError('Unclosed policy block')
    return root


BOOST = 'STAGE_EFFECT_SOUNDBOOSTER'
EQ = BOOST + '_EQ'
NONE = 'STAGE_EFFECT_NONE'
EFFECTS = ('globalfx', 'prefx', 'postfx', 'integ-pre', 'integ-post')
PAIR = {BOOST, EQ}


def require(test, message):
    if not test:
        raise ValueError(message)


def field(node, name):
    return node.fields.get(name, ('', -1))[0]


def flatten(tree):
    result = {}
    def visit(node, path):
        require(path not in result, 'Ambiguous policy route ' + path)
        result[path] = node
        for child in node.children:
            visit(child, path + '/' + child.name)
    visit(tree, '')
    return result


def items(value):
    return [] if value in ('', NONE) else value.split('|')


def tag(effect):
    return effect.split(':')[0]


def unpaired(value):
    return [v for v in items(value) if tag(v) not in PAIR]


def placement(tree):
    return {path: {k: field(n, k) for k in EFFECTS
                   if any(tag(s) in PAIR for s in items(field(n,k)))}
            for path, n in tree.items() if any(
                tag(v) in PAIR for k in EFFECTS for v in items(field(n,k)))}


def fields(tree):
    return {path+'/'+k: v for path, node in tree.items() for k, (v, _) in node.fields.items()}


def split_policy(original, donor):
    """Use donor speaker, VoIP and voice processing. Preserve both dm3q fast outputs."""
    src = flatten(parse(donor))
    dst = flatten(parse(original))
    projected = placement(src)
    require(any(EQ in str(m) for m in projected.values()), 'No split EQ in donor policy')
    extra = {'low_media': 'low', 'fast_media': 'fastmixer'}
    # FAST_MEDIA has its own output flag and a regular plus a FastMixer leg.
    # Derive only their effect slots from the equivalent Samsung FAST mixers.
    alias = {k:v for k,v in extra.items() if '/'+k in dst and '/'+k not in src}
    rename = lambda path, name: '/' + name + path[path.index('/', 1):]
    for name, ref in alias.items():
        out = '/' + name + '/output'
        require(field(dst[out], 'flags') == 'AUDIO_OUTPUT_FLAG_FAST_MEDIA' and
                field(src['/'+ref+'/output'], 'flags') == 'AUDIO_OUTPUT_FLAG_FAST',
                'Unexpected fast route identity ' + name)
        for path, node in list(src.items()):
            if path.startswith('/'+ref+'/output/main/normal'):
                src[rename(path,name)] = node
        for key in ('opendevice','mixertype'):
            require(field(dst[out],key) == field(src['/'+ref+'/output'], key), 'Unmatched fast mixer')
    expected = placement(src)
    old = fields(dst)
    desired = fields(src)
    changes = {}
    lines = original.splitlines(True)
    edits = []
    # Only import new effect fields, the donor voice-call selectors and Voice
    # Booster. Refuse changes to sample formats, routing flags or other effects.
    for key in sorted(set(old) | set(desired)):
        path, prop = key.rsplit('/',1)
        if path.split('/')[1] in alias and '/output/main/normal' not in path:
            continue
        a, b = old.get(key,''), desired.get(key,'')
        if a == b:
            continue
        if key.endswith('/output/main/normal/voip/streamtype') and not a and b == 'AUDIO_STREAM_VOICE_CALL':
            parent = dst[path.rsplit('/',1)[0]]
            require(not any(field(n,'streamtype') == b for n in parent.children), 'Duplicate voice selector')
            i = next((child.start for child in parent.children if child.name=='mono_tts'), parent.end)
            edits.append((i,i,'                voip {\n                    streamtype AUDIO_STREAM_VOICE_CALL\n                }\n'))
        else:
            require(path in dst and path in src and prop in EFFECTS, 'Incompatible route ' + key)
            if set(map(tag,items(a)+items(b))) & PAIR:
                require('/output/main/normal' in key and
                        field(dst[path.split('/output/')[0]+'/output'],'opendevice')=='AUDIO_DEVICE_OUT_SPEAKER',
                        'Unmatched speaker port ' + key)
                require(unpaired(a) == unpaired(b), 'Unexpected change to other processing ' + key)
                require(all(sum(tag(v) == e for v in items(b)) <= 1 for e in PAIR), 'Duplicate stage ' + key)
            else:
                require((a == NONE and not b) or
                        (a == 'STAGE_EFFECT_DOLBY' and b == 'STAGE_EFFECT_VOICE_BOOSTER:lazy|'+a
                         and key.endswith('/sub1/prefx')), 'Unrecognized effect change at ' + key)
            node = dst[path]
            if a:
                i = node.fields[prop][1]
                edits.append((i, i+1, lines[i].replace(a,b,1) if b else ''))
            else:
                i = node.children[0].start if prop=='postfx' and node.children else node.end
                indent = re.match(r'\s*', lines[node.start]).group() + '    '
                edits.append((i, i, indent+prop+' '+b+'\n'))
        changes[key] = b
    # For equal line indices, delete before inserting and retain donor field order.
    edits.sort(key=lambda t:(t[0],t[1],t[2].lstrip().startswith('integ-post')),reverse=True)
    for i, j, line in edits:
        lines[i:j] = [line] if line else []
    result = ''.join(lines)
    check = flatten(parse(result))
    require(placement(check) == expected, 'Incomplete split effects')
    expected_fields = {**old,**changes}
    require(fields(check) == {k:v for k,v in expected_fields.items() if v}, 'Unrelated settings changed')
    return result, {'changed':changes, 'effects':expected, 'fast_mapping':alias}


def registrations(config):
    tree = flatten(parse(config))
    result = {}
    for key in ['soundbooster_plus','soundbooster_eq','soundalive','dha','voice_booster','dolby']:
        reg = tree['/effects/'+key]
        lib = field(reg, 'library')
        path = field(tree['/libraries/'+lib], 'path')
        uid = field(reg, 'uuid')
        require(re.fullmatch(r'[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}', uid)
                and re.fullmatch(r'/system/lib(64)?/lib[A-Za-z0-9_]+\.so', path), 'Invalid effect ' + key)
        result[key] = [lib, uid, path.rsplit('/',1)[1]]
    require(len({v[1] for v in result.values()}) == len(result), 'Duplicate effect IDs')
    return result
