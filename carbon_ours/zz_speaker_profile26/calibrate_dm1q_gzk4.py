#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""
GZK4 (SM-S911B / dm1q) Dynamic Audio Calibration & Cascade Runner
Author: Ronan (adapted for dm1q by ALRI Development)

Extracts stock audio assets from extracted S911BXXSAGZK4 firmware:
  - SoundBoosterParam.txt
  - lib_SoundBooster_ver1100.so (64-bit and 32-bit)
  - libcorefx.so
  - stage_policy.conf

Dynamically parses ELF symbols/sections and disassembles via llvm-objdump/objdump
to locate SetPar (lib_SoundBooster_ver1100.so) and the mode1 selector (libcorefx.so)
without hardcoded dm3q offsets, populates stock/ in all three Ronan modules, runs:
  prepare-profile.py -> prepare-legacy.py -> prepare-streams.py
and persists verified SHA-256 hashes in each module's changes.json.
"""

from __future__ import annotations

import argparse
from dataclasses import dataclass
from datetime import datetime, timezone
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import struct
import subprocess
import sys
from typing import Iterable

PROFILE_DIR = Path(__file__).resolve().parent
MODS_PARENT = PROFILE_DIR.parent
LEGACY_DIR = MODS_PARENT / "zzz_legacy_compression"
STREAMS_DIR = MODS_PARENT / "zzz_speaker_streams26"
REPORT_PATH = PROFILE_DIR / "calibration_report.json"

EM_ARM = 40
EM_AARCH64 = 183
PT_LOAD = 1
SHF_EXECINSTR = 0x4
SHF_ALLOC = 0x2


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(65536), b""):
            h.update(chunk)
    return h.hexdigest()


@dataclass
class ElfSegment:
    vaddr: int
    offset: int
    filesz: int
    memsz: int
    flags: int


@dataclass
class ElfSection:
    name: str
    sh_type: int
    flags: int
    addr: int
    offset: int
    size: int
    link: int
    entsize: int


@dataclass
class ElfSymbol:
    name: str
    value: int
    size: int
    info: int
    shndx: int

    @property
    def is_func(self) -> bool:
        return (self.info & 0xF) == 2  # STT_FUNC


class ElfBinary:
    """Minimal ELF32/ELF64 parser for dynamic symbol/section/offset resolution."""

    def __init__(self, path: Path) -> None:
        self.path = path
        self.data = path.read_bytes()
        if len(self.data) < 64 or self.data[:4] != b"\x7fELF":
            raise ValueError(f"{path} is not a valid ELF binary")
        self.ei_class = self.data[4]  # 1=ELF32, 2=ELF64
        self.ei_data = self.data[5]   # 1=LSB, 2=MSB
        if self.ei_data != 1:
            raise ValueError(f"{path}: only little-endian ELF is supported")

        if self.ei_class == 2:
            (
                self.e_type,
                self.e_machine,
                _e_version,
                self.e_entry,
                self.e_phoff,
                self.e_shoff,
                self.e_flags,
                _e_ehsize,
                self.e_phentsize,
                self.e_phnum,
                self.e_shentsize,
                self.e_shnum,
                self.e_shstrndx,
            ) = struct.unpack_from("<HHIQQQIHHHHHH", self.data, 16)
        elif self.ei_class == 1:
            (
                self.e_type,
                self.e_machine,
                _e_version,
                self.e_entry,
                self.e_phoff,
                self.e_shoff,
                self.e_flags,
                _e_ehsize,
                self.e_phentsize,
                self.e_phnum,
                self.e_shentsize,
                self.e_shnum,
                self.e_shstrndx,
            ) = struct.unpack_from("<HHIIIIIHHHHHH", self.data, 16)
        else:
            raise ValueError(f"{path}: unsupported ELF class {self.ei_class}")

        self.segments = self._parse_segments()
        self.sections = self._parse_sections()
        self.symbols = self._parse_symbols()

    @property
    def arch_name(self) -> str:
        if self.e_machine == EM_AARCH64:
            return "aarch64"
        if self.e_machine == EM_ARM:
            return "arm"
        return f"machine_{self.e_machine}"

    def _read_cstr(self, table: bytes, offset: int) -> str:
        if offset < 0 or offset >= len(table):
            return ""
        end = table.find(b"\x00", offset)
        if end == -1:
            end = len(table)
        return table[offset:end].decode("utf-8", errors="replace")

    def _parse_segments(self) -> list[ElfSegment]:
        segs: list[ElfSegment] = []
        for i in range(self.e_phnum):
            off = self.e_phoff + i * self.e_phentsize
            if self.ei_class == 2:
                p_type, p_flags, p_offset, p_vaddr, _p_paddr, p_filesz, p_memsz, _align = struct.unpack_from(
                    "<IIQQQQQQ", self.data, off
                )
            else:
                p_type, p_offset, p_vaddr, _p_paddr, p_filesz, p_memsz, p_flags, _align = struct.unpack_from(
                    "<IIIIIIII", self.data, off
                )
            if p_type == PT_LOAD:
                segs.append(ElfSegment(p_vaddr, p_offset, p_filesz, p_memsz, p_flags))
        return segs

    def _parse_sections(self) -> list[ElfSection]:
        raw_secs = []
        for i in range(self.e_shnum):
            off = self.e_shoff + i * self.e_shentsize
            if self.ei_class == 2:
                sh_name, sh_type, sh_flags, sh_addr, sh_offset, sh_size, sh_link, _info, _align, sh_entsize = (
                    struct.unpack_from("<IIQQQQIIQQ", self.data, off)
                )
            else:
                sh_name, sh_type, sh_flags, sh_addr, sh_offset, sh_size, sh_link, _info, _align, sh_entsize = (
                    struct.unpack_from("<IIIIIIIIII", self.data, off)
                )
            raw_secs.append((sh_name, sh_type, sh_flags, sh_addr, sh_offset, sh_size, sh_link, sh_entsize))

        shstr = b""
        if 0 <= self.e_shstrndx < len(raw_secs):
            _, _, _, _, str_off, str_sz, _, _ = raw_secs[self.e_shstrndx]
            shstr = self.data[str_off : str_off + str_sz]

        secs: list[ElfSection] = []
        for sh_name, sh_type, sh_flags, sh_addr, sh_offset, sh_size, sh_link, sh_entsize in raw_secs:
            secs.append(
                ElfSection(
                    self._read_cstr(shstr, sh_name),
                    sh_type,
                    sh_flags,
                    sh_addr,
                    sh_offset,
                    sh_size,
                    sh_link,
                    sh_entsize,
                )
            )
        return secs

    def _parse_symbols(self) -> list[ElfSymbol]:
        syms: list[ElfSymbol] = []
        for sec in self.sections:
            if sec.sh_type not in (2, 11):  # SHT_SYMTAB, SHT_DYNSYM
                continue
            if sec.link < 0 or sec.link >= len(self.sections):
                continue
            str_sec = self.sections[sec.link]
            strtab = self.data[str_sec.offset : str_sec.offset + str_sec.size]
            entsize = sec.entsize or (24 if self.ei_class == 2 else 16)
            count = sec.size // entsize
            for i in range(count):
                off = sec.offset + i * entsize
                if self.ei_class == 2:
                    st_name, st_info, _st_other, st_shndx, st_value, st_size = struct.unpack_from(
                        "<IBBHQQ", self.data, off
                    )
                else:
                    st_name, st_value, st_size, st_info, _st_other, st_shndx = struct.unpack_from(
                        "<IIIBBH", self.data, off
                    )
                name = self._read_cstr(strtab, st_name)
                if name:
                    syms.append(ElfSymbol(name, st_value, st_size, st_info, st_shndx))
        return syms

    def vaddr_to_offset(self, vaddr: int) -> int | None:
        for seg in self.segments:
            if seg.vaddr <= vaddr < seg.vaddr + seg.filesz:
                return seg.offset + (vaddr - seg.vaddr)
        for sec in self.sections:
            if sec.addr and sec.addr <= vaddr < sec.addr + sec.size:
                return sec.offset + (vaddr - sec.addr)
        return None

    def find_section(self, name: str) -> ElfSection | None:
        for sec in self.sections:
            if sec.name == name:
                return sec
        return None

    def find_symbols_matching(self, needle: str) -> list[ElfSymbol]:
        seen: set[tuple[str, int]] = set()
        out: list[ElfSymbol] = []
        for sym in self.symbols:
            if needle in sym.name and sym.value != 0:
                key = (sym.name, sym.value)
                if key not in seen:
                    seen.add(key)
                    out.append(sym)
        return out

    def containing_symbol(self, vaddr: int) -> ElfSymbol | None:
        best: ElfSymbol | None = None
        for sym in self.symbols:
            if sym.value == 0:
                continue
            base = sym.value & ~1 if self.e_machine == EM_ARM else sym.value
            if sym.size > 0 and base <= vaddr < base + sym.size:
                return sym
            if base <= vaddr and (best is None or base > (best.value & ~1)):
                best = sym
        return best


def find_disassembler(arch: str) -> list[str] | None:
    """Locate a disassembler supporting ARM/AArch64."""
    llvm_od = shutil.which("llvm-objdump")
    if llvm_od:
        return [llvm_od]
    if arch == "aarch64":
        for name in ("aarch64-linux-gnu-objdump", "aarch64-linux-android-objdump", "objdump"):
            p = shutil.which(name)
            if p:
                return [p]
    else:
        for name in ("arm-linux-gnueabi-objdump", "arm-linux-gnueabihf-objdump", "objdump"):
            p = shutil.which(name)
            if p:
                return [p]
    return None


@dataclass
class DisasmInsn:
    vaddr: int
    file_offset: int | None
    raw_hex: str
    mnemonic: str
    operands: str


_INSN_RE = re.compile(r"^\s*([0-9a-fA-F]+):\s+([0-9a-fA-F ]+?)\s{2,}(\S+)(?:\s+(.*))?$")


def disassemble_range(
    elf: ElfBinary, start_vaddr: int, stop_vaddr: int, thumb: bool = False
) -> list[DisasmInsn]:
    """Disassemble a virtual address range and parse each instruction."""
    tool = find_disassembler(elf.arch_name)
    if not tool:
        raise RuntimeError("No objdump/llvm-objdump tool found on build PC.")

    cmd = list(tool) + [
        "-d",
        f"--start-address=0x{start_vaddr:x}",
        f"--stop-address=0x{stop_vaddr:x}",
    ]
    if Path(tool[0]).name.startswith("llvm-objdump") and elf.e_machine == EM_ARM:
        cmd.append("--triple=thumbv7a-linux-android" if thumb else "--triple=armv7a-linux-android")
    cmd.append(str(elf.path))

    proc = subprocess.run(cmd, capture_output=True, text=True, check=False)
    if proc.returncode != 0:
        raise RuntimeError(f"Disassembly failed ({' '.join(cmd)}): {proc.stderr.strip()}")

    insns: list[DisasmInsn] = []
    for line in proc.stdout.splitlines():
        m = _INSN_RE.match(line)
        if not m:
            continue
        vaddr = int(m.group(1), 16)
        raw_tokens = m.group(2).strip().split()
        byte_len = sum(len(tok) // 2 for tok in raw_tokens)
        file_off = elf.vaddr_to_offset(vaddr)
        if file_off is not None and file_off + byte_len <= len(elf.data):
            raw_hex = elf.data[file_off : file_off + byte_len].hex()
        else:
            raw_bytes = bytearray()
            for tok in raw_tokens:
                raw_bytes.extend(reversed(bytes.fromhex(tok)))
            raw_hex = raw_bytes.hex()
        insns.append(
            DisasmInsn(
                vaddr=vaddr,
                file_offset=file_off,
                raw_hex=raw_hex,
                mnemonic=m.group(3).strip(),
                operands=(m.group(4) or "").strip(),
            )
        )
    return insns


def inspect_setpar(elf: ElfBinary, custom_rules: list[dict] | None = None) -> dict:
    """Locate and disassemble SetPar symbol(s) in lib_SoundBooster_ver1100.so."""
    setpar_syms = [s for s in elf.find_symbols_matching("SetPar") if s.size > 0 or s.is_func]
    if not setpar_syms:
        setpar_syms = elf.find_symbols_matching("SetPar")

    report: dict = {
        "binary": str(elf.path),
        "arch": elf.arch_name,
        "setpar_symbols": [],
        "verified_patches": [],
        "status": "unresolved",
    }

    for sym in setpar_syms:
        is_thumb = elf.e_machine == EM_ARM and bool(sym.value & 1)
        start = sym.value & ~1 if elf.e_machine == EM_ARM else sym.value
        size = sym.size if sym.size > 0 else 0x200
        insns = disassemble_range(elf, start, start + size, thumb=is_thumb)
        sym_entry = {
            "name": sym.name,
            "vaddr": f"0x{start:x}",
            "file_offset": f"0x{elf.vaddr_to_offset(start):x}" if elf.vaddr_to_offset(start) is not None else None,
            "size": sym.size,
            "thumb": is_thumb,
            "insn_count": len(insns),
            "disassembly": [
                {
                    "vaddr": f"0x{i.vaddr:x}",
                    "file_offset": f"0x{i.file_offset:x}" if i.file_offset is not None else None,
                    "bytes": i.raw_hex,
                    "insn": f"{i.mnemonic} {i.operands}".strip(),
                }
                for i in insns
            ],
        }
        report["setpar_symbols"].append(sym_entry)

    if custom_rules:
        verified = []
        for rule in custom_rules:
            sym_filter = rule.get("symbol", "SetPar")
            orig_hex = rule["original_hex"].replace(" ", "").lower()
            repl_hex = rule["patched_hex"].replace(" ", "").lower()
            matches = []
            for sym_entry in report["setpar_symbols"]:
                if sym_filter not in sym_entry["name"]:
                    continue
                start_off = int(sym_entry["file_offset"], 16)
                end_off = start_off + (sym_entry["size"] or 0x200)
                chunk = elf.data[start_off:end_off]
                needle = bytes.fromhex(orig_hex)
                pos = 0
                while True:
                    idx = chunk.find(needle, pos)
                    if idx == -1:
                        break
                    abs_off = start_off + idx
                    vaddr = int(sym_entry["vaddr"], 16) + idx
                    matches.append((sym_entry["name"], vaddr, abs_off))
                    pos = idx + 1
            if len(matches) != 1:
                raise ValueError(
                    f"SetPar custom rule {rule.get('name', orig_hex)} matched {len(matches)} location(s); "
                    "must match uniquely (1)."
                )
            sym_name, vaddr, abs_off = matches[0]
            verified.append(
                {
                    "name": rule.get("name", "setpar_patch"),
                    "symbol": sym_name,
                    "vaddr": f"0x{vaddr:x}",
                    "file_offset": f"0x{abs_off:x}",
                    "original_hex": orig_hex,
                    "patched_hex": repl_hex,
                }
            )
        report["verified_patches"] = verified
        report["status"] = "verified_by_spec"
        return report

    # Dynamic inspection without guessing: look for an unambiguous single early-gate / version branch.
    # If not uniquely identifiable from symbol-scoped heuristics, keep status="needs_spec" and dump full disassembly.
    if not report["setpar_symbols"]:
        report["status"] = "missing_symbol"
    else:
        report["status"] = "needs_spec_confirmation"
    return report


def find_rodata_strings(elf: ElfBinary, targets: Iterable[str]) -> dict[str, list[dict]]:
    """Locate exact null-terminated ASCII strings in SHF_ALLOC non-exec sections."""
    hits: dict[str, list[dict]] = {t: [] for t in targets}
    for sec in elf.sections:
        if not (sec.flags & SHF_ALLOC) or (sec.flags & SHF_EXECINSTR) or sec.size == 0:
            continue
        blob = elf.data[sec.offset : sec.offset + sec.size]
        for target in targets:
            needle = b"\x00" + target.encode("ascii") + b"\x00"
            pos = 0
            while True:
                idx = blob.find(needle, pos)
                if idx == -1:
                    break
                rel = idx + 1
                hits[target].append(
                    {
                        "section": sec.name,
                        "vaddr": sec.addr + rel,
                        "file_offset": sec.offset + rel,
                    }
                )
                pos = idx + 1
    return hits


def inspect_libcorefx_mode1(elf: ElfBinary, custom_rules: list[dict] | None = None) -> dict:
    """Locate mode1 strings and their code XREFs in libcorefx.so."""
    strings = find_rodata_strings(elf, ("mode1", "mode0", "mode2"))
    mode1_vaddrs = {h["vaddr"]: h for h in strings["mode1"]}
    text_sec = elf.find_section(".text")

    xrefs: list[dict] = []
    if text_sec and mode1_vaddrs and elf.e_machine == EM_AARCH64:
        insns = disassemble_range(elf, text_sec.addr, text_sec.addr + text_sec.size)
        adrp_regs: dict[str, tuple[int, int]] = {}
        adrp_re = re.compile(r"^(x\d+),\s+#?0x([0-9a-fA-F]+)")
        add_re = re.compile(r"^(x\d+),\s+(x\d+),\s+#0x([0-9a-fA-F]+)")
        adr_re = re.compile(r"^(x\d+),\s+#?0x([0-9a-fA-F]+)")
        for idx, insn in enumerate(insns):
            if insn.mnemonic == "adrp":
                m = adrp_re.match(insn.operands)
                if m:
                    adrp_regs[m.group(1)] = (int(m.group(2), 16), insn.vaddr)
            elif insn.mnemonic == "add":
                m = add_re.match(insn.operands)
                if m and m.group(2) in adrp_regs:
                    page, adrp_vaddr = adrp_regs[m.group(2)]
                    target_va = page + int(m.group(3), 16)
                    if target_va in mode1_vaddrs and (insn.vaddr - adrp_vaddr) <= 0x20:
                        sym = elf.containing_symbol(insn.vaddr)
                        ctx_slice = insns[max(0, idx - 6) : min(len(insns), idx + 10)]
                        xrefs.append(
                            {
                                "target_string": "mode1",
                                "string_vaddr": f"0x{target_va:x}",
                                "xref_vaddr": f"0x{insn.vaddr:x}",
                                "xref_file_offset": f"0x{insn.file_offset:x}" if insn.file_offset is not None else None,
                                "containing_symbol": sym.name if sym else None,
                                "context": [
                                    {
                                        "vaddr": f"0x{c.vaddr:x}",
                                        "file_offset": f"0x{c.file_offset:x}" if c.file_offset is not None else None,
                                        "bytes": c.raw_hex,
                                        "insn": f"{c.mnemonic} {c.operands}".strip(),
                                    }
                                    for c in ctx_slice
                                ],
                            }
                        )
            elif insn.mnemonic == "adr":
                m = adr_re.match(insn.operands)
                if m:
                    target_va = int(m.group(2), 16)
                    if target_va in mode1_vaddrs:
                        sym = elf.containing_symbol(insn.vaddr)
                        ctx_slice = insns[max(0, idx - 6) : min(len(insns), idx + 10)]
                        xrefs.append(
                            {
                                "target_string": "mode1",
                                "string_vaddr": f"0x{target_va:x}",
                                "xref_vaddr": f"0x{insn.vaddr:x}",
                                "xref_file_offset": f"0x{insn.file_offset:x}" if insn.file_offset is not None else None,
                                "containing_symbol": sym.name if sym else None,
                                "context": [
                                    {
                                        "vaddr": f"0x{c.vaddr:x}",
                                        "file_offset": f"0x{c.file_offset:x}" if c.file_offset is not None else None,
                                        "bytes": c.raw_hex,
                                        "insn": f"{c.mnemonic} {c.operands}".strip(),
                                    }
                                    for c in ctx_slice
                                ],
                            }
                        )

    report = {
        "binary": str(elf.path),
        "arch": elf.arch_name,
        "rodata_strings": {
            k: [{"section": x["section"], "vaddr": f"0x{x['vaddr']:x}", "file_offset": f"0x{x['file_offset']:x}"} for x in v]
            for k, v in strings.items()
        },
        "mode1_xrefs": xrefs,
        "verified_patches": [],
        "status": "needs_spec_confirmation" if xrefs else "no_mode1_xref_found",
    }

    if custom_rules:
        verified = []
        for rule in custom_rules:
            orig_hex = rule["original_hex"].replace(" ", "").lower()
            repl_hex = rule["patched_hex"].replace(" ", "").lower()
            needle = bytes.fromhex(orig_hex)
            if "file_offset" in rule:
                abs_off = int(str(rule["file_offset"]), 16) if isinstance(rule["file_offset"], str) else int(rule["file_offset"])
                if elf.data[abs_off : abs_off + len(needle)] != needle:
                    raise ValueError(
                        f"libcorefx custom rule {rule.get('name', orig_hex)}: "
                        f"bytes at 0x{abs_off:x} do not match {orig_hex}"
                    )
                verified.append(
                    {
                        "name": rule.get("name", "corefx_mode1_patch"),
                        "symbol": rule.get("symbol", "mode1_selector"),
                        "vaddr": rule.get("vaddr", ""),
                        "file_offset": f"0x{abs_off:x}",
                        "original_hex": orig_hex,
                        "patched_hex": repl_hex,
                    }
                )
            else:
                matches = []
                for xref in xrefs:
                    for ctx in xref["context"]:
                        if ctx["file_offset"] is None:
                            continue
                        off = int(ctx["file_offset"], 16)
                        if elf.data[off : off + len(needle)] == needle:
                            matches.append((xref.get("containing_symbol") or "mode1_xref", ctx["vaddr"], off))
                if len(matches) != 1:
                    raise ValueError(
                        f"libcorefx custom rule {rule.get('name', orig_hex)} matched {len(matches)} location(s) "
                        "around mode1 XREFs; must match uniquely (1)."
                    )
                sym_name, vaddr, abs_off = matches[0]
                verified.append(
                    {
                        "name": rule.get("name", "corefx_mode1_patch"),
                        "symbol": sym_name,
                        "vaddr": vaddr,
                        "file_offset": f"0x{abs_off:x}",
                        "original_hex": orig_hex,
                        "patched_hex": repl_hex,
                    }
                )
        report["verified_patches"] = verified
        report["status"] = "verified_by_spec"

    return report


def resolve_fw_root(arg_dir: str | None) -> Path:
    """Resolve extracted S911BXXSAGZK4 firmware root from CLI arg or $FW_DIR."""
    candidates: list[Path] = []
    if arg_dir:
        p = Path(arg_dir).expanduser().resolve()
        candidates.extend([p / "SM-S911B_OXM", p])
    elif os.environ.get("FW_DIR"):
        fw_env = Path(os.environ["FW_DIR"]).expanduser().resolve()
        candidates.extend([fw_env / "SM-S911B_OXM", fw_env])
    else:
        repo_root = PROFILE_DIR.parent.parent.parent
        candidates.append(repo_root / "out" / "fw" / "SM-S911B_OXM")

    for c in candidates:
        if (c / "vendor").is_dir() or (c / "system").is_dir():
            return c
    raise FileNotFoundError(
        "Could not locate extracted firmware directory (expected vendor/ or system/ inside "
        f"{', '.join(str(c) for c in candidates)}). Pass --work-dir <FW_EXTRACTED>."
    )


def find_first(fw_root: Path, rel_candidates: list[str]) -> tuple[str, Path] | None:
    for rel in rel_candidates:
        p = fw_root / rel
        if p.is_file():
            return rel, p
    return None


def detect_firmware_metadata(fw_root: Path) -> tuple[str, str]:
    """Read build ID and codename from extracted build.prop files if present."""
    build_id = ""
    codename = ""
    for rel in ("vendor/build.prop", "system/system/build.prop", "odm/etc/build.prop"):
        p = fw_root / rel
        if not p.is_file():
            continue
        for line in p.read_text(encoding="utf-8", errors="ignore").splitlines():
            if not build_id and line.startswith(("ro.vendor.build.version.incremental=", "ro.build.version.incremental=")):
                build_id = line.split("=", 1)[1].strip()
            if not codename and line.startswith(("ro.product.vendor.device=", "ro.product.device=", "ro.product.odm.device=")):
                codename = line.split("=", 1)[1].strip()
    return build_id, codename


def copy_to_stock(src: Path, stock_root: Path, rel: str, force: bool) -> Path:
    dst = stock_root / rel
    dst.parent.mkdir(parents=True, exist_ok=True)
    if force or not dst.is_file() or sha256_file(dst) != sha256_file(src):
        shutil.copy2(src, dst)
    return dst


def split_partition_relpath(stock_rel: str) -> tuple[str, str]:
    parts = stock_rel.split("/", 1)
    part = parts[0]
    sub = parts[1] if len(parts) > 1 else ""
    if part == "system" and sub.startswith("system/"):
        return "system", sub
    return part, sub


def summarize_text_config(path: Path) -> dict:
    """Summarize sections/lines of SoundBoosterParam.txt or stage_policy.conf."""
    lines = path.read_text(encoding="utf-8", errors="replace").splitlines()
    sections = [ln.strip() for ln in lines if ln.strip().startswith("[") and ln.strip().endswith("]")]
    return {
        "line_count": len(lines),
        "sha256": sha256_file(path),
        "sections_preview": sections[:40],
    }


def write_changes_and_cascade(
    codename: str,
    fw_build_id: str,
    profile_entry: dict,
    legacy_entries: dict,
    streams_entries: dict,
) -> None:
    now = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")

    profile_json = {
        "schema_version": 1,
        "module": "zz_speaker_profile26",
        "author": "Ronan (adapted for dm1q by ALRI Development)",
        "target_codename": codename,
        "firmware_expected": "S911BXXSAGZK4",
        "firmware_detected": fw_build_id or "S911BXXSAGZK4",
        "calibrated": True,
        "calibrated_at": now,
        "files": profile_entry,
    }
    legacy_json = {
        "schema_version": 1,
        "module": "zzz_legacy_compression",
        "author": "Ronan (adapted for dm1q by ALRI Development)",
        "target_codename": codename,
        "firmware_expected": "S911BXXSAGZK4",
        "firmware_detected": fw_build_id or "S911BXXSAGZK4",
        "calibrated": True,
        "calibrated_at": now,
        "depends_on": ["zz_speaker_profile26"],
        "files": legacy_entries,
    }
    streams_json = {
        "schema_version": 1,
        "module": "zzz_speaker_streams26",
        "author": "Ronan (adapted for dm1q by ALRI Development)",
        "target_codename": codename,
        "firmware_expected": "S911BXXSAGZK4",
        "firmware_detected": fw_build_id or "S911BXXSAGZK4",
        "calibrated": True,
        "calibrated_at": now,
        "depends_on": ["zz_speaker_profile26", "zzz_legacy_compression"],
        "files": streams_entries,
    }

    (PROFILE_DIR / "changes.json").write_text(json.dumps(profile_json, indent=2) + "\n", encoding="utf-8")
    (LEGACY_DIR / "changes.json").write_text(json.dumps(legacy_json, indent=2) + "\n", encoding="utf-8")
    (STREAMS_DIR / "changes.json").write_text(json.dumps(streams_json, indent=2) + "\n", encoding="utf-8")

    cascade = [
        ("zz_speaker_profile26", PROFILE_DIR / "prepare-profile.py"),
        ("zzz_legacy_compression", LEGACY_DIR / "prepare-legacy.py"),
        ("zzz_speaker_streams26", STREAMS_DIR / "prepare-streams.py"),
    ]
    for name, script in cascade:
        print(f"==> Running {name}/{script.name} --update-hashes")
        subprocess.run([sys.executable, str(script), "--update-hashes"], check=True)
        subprocess.run([sys.executable, str(script), "--check", "--codename", codename], check=True)


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Extract GZK4 stock audio assets, verify SetPar/mode1 patches, and run Ronan cascade."
    )
    parser.add_argument("--work-dir", "--fw-dir", dest="fw_dir", default=None, help="Extracted GZK4 firmware dir (e.g. $FW_DIR/SM-S911B_OXM).")
    parser.add_argument("--codename", default="dm1q", choices=("dm1q", "dm3q"), help="Target device codename (default: dm1q).")
    parser.add_argument("--patch-spec", default=None, help="Optional JSON file containing verified SetPar/mode1/text rules.")
    parser.add_argument("--inspect-only", action="store_true", help="Extract stock/ and dump disassembly report without generating payload/.")
    parser.add_argument("--force", action="store_true", help="Force re-copying stock/ assets from firmware dir.")
    args = parser.parse_args()

    fw_root = resolve_fw_root(args.fw_dir)
    fw_build_id, detected_codename = detect_firmware_metadata(fw_root)
    if detected_codename and detected_codename != args.codename:
        print(
            f"ERROR: Firmware codename mismatch! Extracted firmware reports {detected_codename!r}, "
            f"but calibrating for {args.codename!r}. Refusing cross-device calibration.",
            file=sys.stderr,
        )
        return 1

    spec = json.loads(Path(args.patch_spec).read_text(encoding="utf-8")) if args.patch_spec else {}

    sb_param = find_first(
        fw_root,
        [
            "vendor/etc/SoundBoosterParam.txt",
            "system/system/etc/SoundBoosterParam.txt",
            "system/etc/SoundBoosterParam.txt",
            "odm/etc/SoundBoosterParam.txt",
        ],
    )
    sb_lib64 = find_first(
        fw_root,
        [
            "system/system/lib64/lib_SoundBooster_ver1100.so",
            "system/lib64/lib_SoundBooster_ver1100.so",
            "vendor/lib64/lib_SoundBooster_ver1100.so",
        ],
    )
    sb_lib32 = find_first(
        fw_root,
        [
            "system/system/lib/lib_SoundBooster_ver1100.so",
            "system/lib/lib_SoundBooster_ver1100.so",
            "vendor/lib/lib_SoundBooster_ver1100.so",
        ],
    )
    corefx64 = find_first(
        fw_root,
        [
            "vendor/lib64/soundfx/libcorefx.so",
            "vendor/lib64/libcorefx.so",
            "system/system/lib64/soundfx/libcorefx.so",
            "system/system/lib64/libcorefx.so",
        ],
    )
    corefx32 = find_first(
        fw_root,
        [
            "vendor/lib/soundfx/libcorefx.so",
            "vendor/lib/libcorefx.so",
            "system/system/lib/soundfx/libcorefx.so",
            "system/system/lib/libcorefx.so",
        ],
    )
    stage_policy = find_first(
        fw_root,
        [
            "vendor/etc/stage_policy.conf",
            "system/system/etc/stage_policy.conf",
            "system/etc/stage_policy.conf",
            "odm/etc/stage_policy.conf",
        ],
    )

    missing = [
        label
        for label, found in (
            ("SoundBoosterParam.txt", sb_param),
            ("lib_SoundBooster_ver1100.so (64-bit)", sb_lib64),
            ("libcorefx.so (64-bit)", corefx64),
            ("stage_policy.conf", stage_policy),
        )
        if found is None
    ]
    if missing:
        print(f"ERROR: Missing required GZK4 assets in {fw_root}: {', '.join(missing)}", file=sys.stderr)
        return 1

    assert sb_param and sb_lib64 and corefx64 and stage_policy
    sb_param_stock = copy_to_stock(sb_param[1], PROFILE_DIR / "stock", sb_param[0], args.force)
    sb_lib64_stock = copy_to_stock(sb_lib64[1], LEGACY_DIR / "stock", sb_lib64[0], args.force)
    sb_lib32_stock = copy_to_stock(sb_lib32[1], LEGACY_DIR / "stock", sb_lib32[0], args.force) if sb_lib32 else None
    corefx64_stock = copy_to_stock(corefx64[1], STREAMS_DIR / "stock", corefx64[0], args.force)
    corefx32_stock = copy_to_stock(corefx32[1], STREAMS_DIR / "stock", corefx32[0], args.force) if corefx32 else None
    stage_stock = copy_to_stock(stage_policy[1], STREAMS_DIR / "stock", stage_policy[0], args.force)

    setpar64_report = inspect_setpar(ElfBinary(sb_lib64_stock), spec.get("lib_SoundBooster_ver1100_arm64"))
    setpar32_report = (
        inspect_setpar(ElfBinary(sb_lib32_stock), spec.get("lib_SoundBooster_ver1100_arm32"))
        if sb_lib32_stock
        else None
    )
    corefx64_report = inspect_libcorefx_mode1(ElfBinary(corefx64_stock), spec.get("libcorefx_arm64"))
    corefx32_report = (
        inspect_libcorefx_mode1(ElfBinary(corefx32_stock), spec.get("libcorefx_arm32"))
        if corefx32_stock
        else None
    )

    report = {
        "firmware_root": str(fw_root),
        "firmware_detected": fw_build_id,
        "codename_detected": detected_codename or args.codename,
        "SoundBoosterParam.txt": summarize_text_config(sb_param_stock),
        "stage_policy.conf": summarize_text_config(stage_stock),
        "lib_SoundBooster_ver1100_arm64": setpar64_report,
        "lib_SoundBooster_ver1100_arm32": setpar32_report,
        "libcorefx_arm64": corefx64_report,
        "libcorefx_arm32": corefx32_report,
    }
    REPORT_PATH.write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
    print(f"Wrote ELF & config inspection report to {REPORT_PATH}")

    if args.inspect_only:
        return 0

    unresolved = []
    if not setpar64_report["verified_patches"] and not spec.get("allow_unpatched_binaries"):
        unresolved.append("lib_SoundBooster_ver1100.so (arm64 SetPar)")
    if setpar32_report and not setpar32_report["verified_patches"] and not spec.get("allow_unpatched_binaries"):
        unresolved.append("lib_SoundBooster_ver1100.so (arm32 SetPar)")
    if not corefx64_report["verified_patches"] and not spec.get("allow_unpatched_binaries"):
        unresolved.append("libcorefx.so (arm64 mode1 selector)")

    if unresolved:
        print(
            "CALIBRATION STOPPED (no guessing): Dynamic inspection extracted stock/ and wrote full disassembly\n"
            f"to {REPORT_PATH}, but requires verified patch bytes via --patch-spec for:\n"
            + "\n".join(f"  - {u}" for u in unresolved)
            + "\nInspect SetPar and mode1_xrefs in calibration_report.json, confirm exact instruction bytes,\n"
            "and re-run with --patch-spec <spec.json>.",
            file=sys.stderr,
        )
        return 2

    p_part, p_rel = split_partition_relpath(sb_param[0])
    profile_entries = {
        "SoundBoosterParam.txt": {
            "partition": p_part,
            "relpath": p_rel,
            "stock_relpath": sb_param[0],
            "mode": "text_rules",
            "stock_source": "target_firmware",
            "stock_sha256": sha256_file(sb_param_stock),
            "payload_sha256": "",
            "rules": spec.get("SoundBoosterParam_rules", []),
        }
    }

    l64_part, l64_rel = split_partition_relpath(sb_lib64[0])
    legacy_entries: dict = {
        "lib_SoundBooster_ver1100.so (arm64)": {
            "partition": l64_part,
            "relpath": l64_rel,
            "stock_relpath": sb_lib64[0],
            "mode": "binary_patches",
            "stock_source": "target_firmware",
            "stock_sha256": sha256_file(sb_lib64_stock),
            "payload_sha256": "",
            "allow_passthrough": bool(spec.get("allow_unpatched_binaries")),
            "patches": setpar64_report["verified_patches"],
        }
    }
    if sb_lib32 and sb_lib32_stock and setpar32_report:
        l32_part, l32_rel = split_partition_relpath(sb_lib32[0])
        legacy_entries["lib_SoundBooster_ver1100.so (arm32)"] = {
            "partition": l32_part,
            "relpath": l32_rel,
            "stock_relpath": sb_lib32[0],
            "mode": "binary_patches",
            "stock_source": "target_firmware",
            "stock_sha256": sha256_file(sb_lib32_stock),
            "payload_sha256": "",
            "allow_passthrough": bool(spec.get("allow_unpatched_binaries")),
            "patches": setpar32_report["verified_patches"],
        }

    s_part, s_rel = split_partition_relpath(stage_policy[0])
    c64_part, c64_rel = split_partition_relpath(corefx64[0])
    streams_entries: dict = {
        "stage_policy.conf": {
            "partition": s_part,
            "relpath": s_rel,
            "stock_relpath": stage_policy[0],
            "mode": "text_rules",
            "stock_source": "target_firmware",
            "stock_sha256": sha256_file(stage_stock),
            "payload_sha256": "",
            "rules": spec.get("stage_policy_rules", []),
        },
        "libcorefx.so (arm64)": {
            "partition": c64_part,
            "relpath": c64_rel,
            "stock_relpath": corefx64[0],
            "mode": "binary_patches",
            "stock_source": "target_firmware" if c64_part == "vendor" else "source_or_target",
            "stock_sha256": sha256_file(corefx64_stock),
            "payload_sha256": "",
            "allow_passthrough": bool(spec.get("allow_unpatched_binaries")),
            "patches": corefx64_report["verified_patches"],
        },
    }
    if corefx32 and corefx32_stock and corefx32_report and corefx32_report["verified_patches"]:
        c32_part, c32_rel = split_partition_relpath(corefx32[0])
        streams_entries["libcorefx.so (arm32)"] = {
            "partition": c32_part,
            "relpath": c32_rel,
            "stock_relpath": corefx32[0],
            "mode": "binary_patches",
            "stock_source": "target_firmware" if c32_part == "vendor" else "source_or_target",
            "stock_sha256": sha256_file(corefx32_stock),
            "payload_sha256": "",
            "allow_passthrough": bool(spec.get("allow_unpatched_binaries")),
            "patches": corefx32_report["verified_patches"],
        }

    write_changes_and_cascade(args.codename, fw_build_id, profile_entries, legacy_entries, streams_entries)
    print("Calibration and cascade completed successfully.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
