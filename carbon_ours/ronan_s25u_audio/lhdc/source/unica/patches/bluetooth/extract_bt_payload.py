#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Unpack an ext4 Bluetooth APEX image without mounting it or using root.

Writes apex_payload, fs_config-apex_payload and file_context-apex_payload
next to the image. Never modifies the input or follows its symlinks.
"""
import argparse
import os
from pathlib import Path
import re
import shutil
import stat
import subprocess
import tempfile


def require(test, error):
    if not test:
        raise ValueError(error)


def extract(image):
    image = Path(image).absolute()
    require(stat.S_ISREG(image.lstat().st_mode), "Expected a regular payload image")
    outputs = ("apex_payload", "fs_config-apex_payload", "file_context-apex_payload")
    for name in outputs:
        require(not os.path.lexists(image.parent / name), "Already exists: " + name)
    tool = shutil.which("debugfs") or "/usr/sbin/debugfs"
    env = {**os.environ, "LC_ALL": "C", "DEBUGFS_PAGER": "cat", "PAGER": "cat"}

    def read(command):
        # Commands contain only whitelisted tokens and decimal inode numbers.
        result = subprocess.run([tool, "-R", command, image], env=env,
                                stdin=subprocess.DEVNULL, capture_output=True, check=True)
        # Some debugfs errors still have exit status zero.
        messages = result.stderr.decode(errors="replace").splitlines()
        errors = [s for s in messages if s and not s.startswith("debugfs ")]
        require(not errors, command + ": " + "; ".join(errors))
        return result.stdout

    fs_rows, context_rows, seen = [], [], set()
    file_count, link_count = 0, 0
    with tempfile.TemporaryDirectory(prefix=".bt-extract-", dir=image.parent) as tmp:
        stage = Path(tmp)
        tree = stage / outputs[0]

        def visit(ino, path, parent, attrs=None):
            nonlocal file_count, link_count
            require(ino > 0 and ino not in seen, "Unexpected inode or hard link: " + path)
            seen.add(ino)
            info = read(f"stat <{ino}>").decode("ascii")
            st = re.search(r"^Inode:\s+(\d+)\s+Type:\s+(\w+)\s+Mode:\s+([0-7]+)", info)
            ug = re.search(r"^User:\s+(\d+)\s+Group:\s+(\d+).*?Size:\s+(\d+)", info, re.M)
            require(st and ug and int(st[1]) == ino, "Invalid stat: " + path)
            kind, mode = st[2], int(st[3], 8)
            uid, gid, size = map(int, ug.groups())
            types = {"directory": stat.S_IFDIR, "regular": stat.S_IFREG, "symlink": stat.S_IFLNK}
            require(kind in types and mode <= 0o777, "Unsupported file: " + path)
            expect = (types[kind] | mode, uid, gid, None if kind == "directory" else size)
            require(attrs is None or attrs == expect, "Directory/stat mismatch: " + path)
            labels = re.findall(r'^\s*security\.selinux \((\d+)\) = "([a-zA-Z0-9_:.,-]+)(\\000)?"$', info, re.M)
            require(len(labels) == 1 and "security.capability" not in info,
                    "Expected one SELinux label and no capabilities: " + path)
            length, label, nul = labels[0]
            require(len(label) + bool(nul) == int(length), "Invalid SELinux label: " + path)
            fs_rows.append(f"{path} {uid} {gid} {mode:o} capabilities=0x0")
            escaped = re.sub(r"([.+\[\]*])", r"\\\1", path)
            context_rows.append(f"/{escaped} {label}")
            dest = tree / path
            if kind == "directory":
                require(not path or mode & 0o700 == 0o700, "Cannot stage directory: " + path)
                if path != "lost+found":
                    dest.mkdir()
                    dest.chmod(mode)
                dots = {}
                for line in read(f"ls -pl <{ino}>").decode("ascii").splitlines():
                    if not line or line == "/0/000000/0/0//0/":
                        continue
                    match = re.fullmatch(r"/(\d+)/([0-7]+)/(\d+)/(\d+)/([-A-Za-z0-9_@.+\[\]*]+)/(\d*)/", line)
                    require(match, "Unexpected directory record: " + repr(line))
                    child, value, user, group, name, n = match.groups()
                    attr = (int(value, 8), int(user), int(group), int(n) if n else None)
                    if name in (".", ".."):
                        dots[name] = int(child)
                        continue
                    require(path != "lost+found", "Unexpected contents in lost+found")
                    visit(int(child), path + "/" + name if path else name, ino, attr)
                require(dots == {".": ino, "..": parent}, "Invalid dot entries: " + path)
            elif kind == "regular":
                data = read(f"cat <{ino}>")
                require(len(data) == size, "Short read: " + path)
                with dest.open("xb") as out:
                    out.write(data)
                dest.chmod(mode)
                file_count += 1
            else:
                inline = re.search(r'^Fast link dest: "([^"]+)"$', info, re.M)
                target = inline[1] if inline else read(f"cat <{ino}>").decode("ascii")
                require(len(target) == size and re.fullmatch(r"/system/lib(?:64)?/[-A-Za-z0-9_@.+]+\.so", target),
                        "Unexpected Bluetooth library symlink: " + path)
                dest.symlink_to(target)
                link_count += 1

        visit(2, "", 2)
        require((tree / "apex_manifest.pb").is_file() and
                (tree / "lib64/libbluetooth_jni.so").is_file() and
                len(list(tree.glob("app/*/Bluetooth.apk"))) == 1,
                "Unexpected Bluetooth APEX contents")
        # Match C sort on the original raw paths, prior to SELinux escaping.
        order = sorted(range(len(fs_rows)), key=fs_rows.__getitem__)
        for name, rows in zip(outputs[1:], (fs_rows, context_rows)):
            (stage / name).write_text("".join(rows[i] + "\n" for i in order), encoding="ascii")
        for name in outputs:
            (stage / name).rename(image.parent / name)
    print(f"Extracted Bluetooth APEX: {len(seen)} metadata entries, {file_count} files, {link_count} links")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("image", type=Path)
    extract(parser.parse_args().image)
