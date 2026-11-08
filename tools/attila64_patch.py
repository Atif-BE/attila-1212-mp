#!/usr/bin/env python3
"""Code patches for the Attila 64-bit beta's game file (Feral's 64-bit Linux build, run by Sol Invictus' loader).

Usage:
  python tools/attila64_patch.py status [game file]
  python tools/attila64_patch.py apply  [game file] [patch ...]
  python tools/attila64_patch.py revert [game file] [patch ...]

Each patch knows the exact original bytes it replaces: apply and revert refuse a file whose bytes are neither the
original nor the patched version, so a different game build is never touched. Revert writes the original bytes back.
The game file is loaded at its link addresses (non-PIE, text at file offset = address - 0x400000). Assembling needs
keystone-engine only to rebuild the shipped bytes from the source (a test checks they match); patching itself needs
nothing beyond Python. Tests disassemble with capstone.
Findings: notes/performance/benchmarks.md (BENCH-3) and the attila-atlas engine notes.
"""
import argparse, os, sys

try:
    import keystone
except ImportError:
    keystone = None

GAME_ELF = r"D:\SteamLibrary\steamapps\common\Total War Attila\attila64\Attila"
IMAGE_BASE = 0x400000
BSS_END = 0x527CAF8
LOCK_ADDR = 0x527CB00  # spare bytes after .bss, in its last (mapped, writable) page; nothing in the game uses them

GET_FREE_INSTANCE = 0x34E0130  # WARSCAPE::VFX_EMITTER_INSTANCE_POOL::get_free_instance(int&), reached only via VFX_SCENE_NODE::get_free_emitter_instance
ADD_TO_DEAD_LIST = 0x34E01A0  # WARSCAPE::VFX_EMITTER_INSTANCE_POOL::add_to_instance_dead_list(int&), reached only via VFX_SCENE_NODE::add_to_emitter_instance_dead_list
REGION_END = 0x34E01E0  # next function: VFX_SIMULATION_PIPELINE::destroy_emitter_instance_
PUSH_BACK = 0x1933D80  # CA_STD::VECTOR<unsigned short>::push_back(unsigned short&&)

CAVE = 0x50B090  # CA::generate_tertiary_colours: no call, jump, lea or pointer to it anywhere in the image (dead code)
CAVE_SIZE = 522
CAVE_ORIGINAL = bytes.fromhex("5541574156534883ec384989cf4189f64889fd4585f60f84e3010000410fb647020fb64a0229c8410fb64f010fb67201")
BURST_UPDATE_EMITTER = 0x34A21B0  # WARSCAPE::BURST_RIGID_EMITTER_INSTANCE::update_emitter (virtual); uses three function-local static vectors
BURST_VTABLE_SLOT = 0x3C5F968  # its slot in the vtable for BURST_RIGID_EMITTER_INSTANCE (the only reference to it)
BURST_LOCK_ADDR = LOCK_ADDR + 4  # separate lock: update_emitter takes pool slots, which takes LOCK_ADDR

EMITTER_POOL_ORIGINAL = bytes.fromhex(
    "8b471485c0742effc8488b4f180fb704418906ff4f14488b47208b0e8b507039"
    "ca0f47d18950708b507439ca0f42d1895074b001c3c706ffffffff31c0c36690"
    "8b460485c07412ffc8488b4e080fb704418907ff4e04b001c3c707ffffffff31"
    "c0c366666666662e0f1f840000000000534883ec104889f38b03f30f2ac00f2e"
    "0583ec2a0075027b194883c710668944240e488d74240ee8b43b45fec703ffff"
    "ffff4883c4105bc30f1f840000000000")

# The pool's free list (dead list) is a CA_STD::VECTOR<unsigned short> shared by every effect. With the parallel VFX
# updater on, workers push to it at once and a reallocation corrupts the heap (c0000374). Both pool functions take one
# spinlock; the logic is the original's (the -1 test is done on the int instead of through a float, same result).
GET_FREE_ASM = f"""
gf_spin:
    lock bts dword ptr [{LOCK_ADDR:#x}], 0
    jnc gf_locked
    pause
    jmp gf_spin
gf_locked:
    mov eax, dword ptr [rdi + 0x14]
    test eax, eax
    je gf_empty
    dec eax
    mov rcx, qword ptr [rdi + 0x18]
    movzx eax, word ptr [rcx + rax*2]
    mov dword ptr [rsi], eax
    dec dword ptr [rdi + 0x14]
    mov rax, qword ptr [rdi + 0x20]
    mov ecx, dword ptr [rsi]
    mov edx, dword ptr [rax + 0x70]
    cmp edx, ecx
    cmova edx, ecx
    mov dword ptr [rax + 0x70], edx
    mov edx, dword ptr [rax + 0x74]
    cmp edx, ecx
    cmovb edx, ecx
    mov dword ptr [rax + 0x74], edx
    mov al, 1
    mov byte ptr [{LOCK_ADDR:#x}], 0
    ret
gf_empty:
    mov dword ptr [rsi], 0xffffffff
    xor eax, eax
    mov byte ptr [{LOCK_ADDR:#x}], 0
    ret
"""
ADD_DEAD_ASM = f"""
    push rbx
    sub rsp, 0x10
    mov rbx, rsi
ad_spin:
    lock bts dword ptr [{LOCK_ADDR:#x}], 0
    jc ad_spin
    mov eax, dword ptr [rbx]
    cmp eax, -1
    je ad_done
    add rdi, 0x10
    mov word ptr [rsp + 0xe], ax
    lea rsi, [rsp + 0xe]
    call {PUSH_BACK:#x}
    mov dword ptr [rbx], 0xffffffff
ad_done:
    mov byte ptr [{LOCK_ADDR:#x}], 0
    add rsp, 0x10
    pop rbx
    ret
"""


# BURST_RIGID_EMITTER_INSTANCE::update_emitter keeps three function-local static vectors as scratch (0x526f0f8 BURST_INFO,
# 0x526f110 unsigned, 0x526f128 PAIR<float,float>), shared by every burst emitter: two workers reallocating one corrupt
# the heap. The vtable slot points at this stub, which runs the original one at a time. Argument registers are untouched.
BURST_STUB_ASM = f"""
bs_spin:
    lock bts dword ptr [{BURST_LOCK_ADDR:#x}], 0
    jnc bs_locked
    pause
    jmp bs_spin
bs_locked:
    sub rsp, 8
    call {BURST_UPDATE_EMITTER:#x}
    add rsp, 8
    mov byte ptr [{BURST_LOCK_ADDR:#x}], 0
    ret
"""


def assemble(src, address):
    if keystone is None:
        raise SystemExit("keystone-engine is needed to build the patches: pip install keystone-engine")
    ks = keystone.Ks(keystone.KS_ARCH_X86, keystone.KS_MODE_64)
    code, _ = ks.asm(src, address)
    return bytes(code)


DATA_SEGMENT = 0x4BE3A38  # from here the file offset is address - 0x600000 (second PT_LOAD); below it, address - 0x400000


def file_offset(address):
    return address - (0x600000 if address >= DATA_SEGMENT else IMAGE_BASE)


class Region:
    """A run of bytes in the game file: the original, the patched bytes as shipped, and the source that builds them."""

    def __init__(self, address, original, build, prebuilt):
        self.address, self.original, self.build = address, original, build
        self.prebuilt = bytes.fromhex(prebuilt)
        self.offset = file_offset(address)
        if len(self.prebuilt) != len(self.original):
            raise SystemExit(f"{self.address:#x}: {len(self.prebuilt)} patched bytes for a {len(self.original)}-byte region")

    def new_bytes(self):
        return self.prebuilt

    def assembled_bytes(self):
        return self.build()


class Patch:
    def __init__(self, name, regions, about):
        self.name, self.regions, self.about = name, regions, about


def build_emitter_pool_lock():
    first = assemble(GET_FREE_ASM, GET_FREE_INSTANCE)
    room = ADD_TO_DEAD_LIST - GET_FREE_INSTANCE
    if len(first) > room:
        raise SystemExit(f"emitter_pool_lock: get_free_instance needs {len(first)} bytes, has {room}")
    second = assemble(ADD_DEAD_ASM, ADD_TO_DEAD_LIST)
    room2 = REGION_END - ADD_TO_DEAD_LIST
    if len(second) > room2:
        raise SystemExit(f"emitter_pool_lock: add_to_instance_dead_list needs {len(second)} bytes, has {room2}")
    return first + b"\xcc" * (room - len(first)) + second + b"\xcc" * (room2 - len(second))


def build_burst_stub():
    code = assemble(BURST_STUB_ASM, CAVE)
    return code + bytes([0xCC]) * (len(CAVE_ORIGINAL) - len(code))


PATCHES = {p.name: p for p in [
    Patch("emitter_pool_lock", [Region(GET_FREE_INSTANCE, EMITTER_POOL_ORIGINAL, build_emitter_pool_lock,
                                       "f00fba2dc7c9d901007304f390ebf18b471485c07435ffc8488b4f180fb704418906ff4f14488b47208b0e8b50"
                                       "7039ca0f47d18950708b507439ca0f42d1895074b001c60586c9d90100c3c706ffffffff31c0c60576c9d90100"
                                       "c3cccccccccccccccccccccccccccccccccccccccccc534883ec104889f3f00fba2d4fc9d9010072f58b0383f8"
                                       "ff74194883c710668944240e488d74240ee8b33b45fec703ffffffffc60526c9d901004883c4105bc3")],
          "spinlock around the shared VFX emitter instance pool (needed for the parallel VFX updater)"),
    Patch("burst_rigid_lock", [Region(CAVE, CAVE_ORIGINAL, build_burst_stub,
                                      "f00fba2d6b1ad704007304f390ebf14883ec08e80871f9024883c408c605511ad70400c3cccccccccccccccccccccccc"),
                               Region(BURST_VTABLE_SLOT, BURST_UPDATE_EMITTER.to_bytes(8, "little"), lambda: CAVE.to_bytes(8, "little"),
                                      "90b0500000000000")],
          "burst rigid emitters update one at a time (their scratch vectors are shared statics)"),
]}


def _read(path, r):
    with open(path, "rb") as f:
        f.seek(r.offset)
        return f.read(len(r.original))


def region_state(path, r):
    now = _read(path, r)
    if now == r.original:
        return "original"
    if now == r.new_bytes():
        return "patched"
    return "unknown"


def state(path, p):
    states = {region_state(path, r) for r in p.regions}
    return states.pop() if len(states) == 1 else "unknown"


def status(path):
    return {n: state(path, p) for n, p in PATCHES.items()}


def _write(path, r, data):
    with open(path, "r+b") as f:
        f.seek(r.offset)
        f.write(data)


def apply(path, names):
    for n in names:
        p = PATCHES[n]
        s = state(path, p)
        if s == "unknown":
            raise SystemExit(f"{n}: the game file's bytes at {p.regions[0].address:#x} are not the known original; not touching it")
        if s == "original":
            for r in p.regions:
                _write(path, r, r.new_bytes())


def revert(path, names):
    for n in names:
        p = PATCHES[n]
        s = state(path, p)
        if s == "unknown":
            raise SystemExit(f"{n}: the game file's bytes at {p.regions[0].address:#x} are neither original nor patched; not touching it")
        if s == "patched":
            for r in reversed(p.regions):
                _write(path, r, r.original)


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("command", choices=("status", "apply", "revert"))
    ap.add_argument("game", nargs="?", default=GAME_ELF)
    ap.add_argument("patches", nargs="*")
    a = ap.parse_args(argv)
    names = a.patches or list(PATCHES)
    for n in names:
        if n not in PATCHES:
            raise SystemExit(f"unknown patch {n}; known: {', '.join(PATCHES)}")
    if a.command == "apply":
        apply(a.game, names)
    elif a.command == "revert":
        revert(a.game, names)
    for n, s in status(a.game).items():
        print(f"{n}: {s}  ({PATCHES[n].about})")


if __name__ == "__main__":
    main()
