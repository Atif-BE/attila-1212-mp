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

TREE_FIRE_CALL = 0xA30F02  # in TREE_DISPLAY::notify(VEGETATION_SET_ON_FIRE_MESSAGE): call TREE_DISPLAY::set_instance_on_fire
SET_INSTANCE_ON_FIRE = 0xA30FA0  # creates the burning_flora effect for one tree; returns false when there is none (normal path)
TREE_FIRE_STUB = CAVE + 0x30  # after the burst stub, still inside the dead CA::generate_tertiary_colours
TREE_FIRE_COUNTER = LOCK_ADDR + 8
TREE_FIRE_STUB_ORIGINAL = bytes.fromhex("29f1410fb6370fb61229d6f30f2ac0f30f114424180f57c0f30f2ac1f30f1144")
# notify records the tree's burn time before this call, so the tree still burns and chars; every second tree just gets
# no flame effect (and no per-tree fire light). Visual only: notify is the display's reaction to a simulation message.
TREE_FIRE_ASM = f"""
    inc dword ptr [{TREE_FIRE_COUNTER:#x}]
    test byte ptr [{TREE_FIRE_COUNTER:#x}], 1
    jne tf_skip
    jmp {SET_INSTANCE_ON_FIRE:#x}
tf_skip:
    xor eax, eax
    ret
"""

TOTAL_DRAWN = 0x32FBA50  # VFX_SCENE_NODE::total_drawn_particles: walks every effect and emitter; result sizes render_particles
TOTAL_DRAWN_CALLS = (0x32FD01C, 0x32FD0AC)  # in add_view_instances and render, both every frame
UPDATE_SIMULATION = 0x32FBF60  # VFX_SCENE_NODE::update_simulation_internal, the one place the counts change each frame
UPDATE_SIMULATION_CALL = 0x32FC70A  # its only call, in VFX_SCENE_NODE::update_simulation
PC_STUBS = TREE_FIRE_STUB + 0x20
PC_VALID, PC_COUNT, PC_NODE = LOCK_ADDR + 12, LOCK_ADDR + 16, LOCK_ADDR + 24
PC_STUBS_ORIGINAL = bytes.fromhex("24140f57c0f30f2ac6f30f114424104489f00f57c0f3480f2ac0f30f1144240c4883c50231db662e0f1f84000000000089d80f57c0f3480f2ac0f30f5905e2a72703f30f5e44240cf30f11442424f30f")
# The particle total is walked twice per frame but only changes when the simulation steps. The total is cached per
# effect node, cleared at the start of each simulation update, and recomputed on the first call after it.
PC_ASM = f"""
tdp:
    cmp byte ptr [{PC_VALID:#x}], 0
    je tdp_miss
    cmp qword ptr [{PC_NODE:#x}], rdi
    jne tdp_miss
    mov eax, dword ptr [{PC_COUNT:#x}]
    ret
tdp_miss:
    push rdi
    call {TOTAL_DRAWN:#x}
    pop rdi
    mov dword ptr [{PC_COUNT:#x}], eax
    mov qword ptr [{PC_NODE:#x}], rdi
    mov byte ptr [{PC_VALID:#x}], 1
    ret
inv:
    mov byte ptr [{PC_VALID:#x}], 0
    jmp {UPDATE_SIMULATION:#x}
"""
PC_INVALIDATE = PC_STUBS + 0x3B

NEEDS_DESTROY = 0x34B20E0  # WARSCAPE::VFX_GROUP_INSTANCE_IMPL::needs_destroy() const, called once per group per frame from VFX_GROUP_IMPL::update
NEEDS_DESTROY_ORIGINAL = bytes.fromhex(
    "55415741564154534883ec10448a7708448b7f4c4d85ff0f84e1000000488b6f5049c1e7044883c50841bc509a400090"
    "488b5d004885db7429488d43084d85e4741eb901000000f00fc108894c24048b442404eb0d66662e0f1f840000000000"
    "ff004584f675094531f6eb130f1f4000488b45f880b88a00000000410f95c64885db746c488d43084d85e47413b9ffff"
    "fffff00fc108894c24088b4c2408eb078b088d51ff891083f9017544488b034889dfff5010488d430c4d85e47413b9ff"
    "fffffff00fc108894c240c8b4c240ceb078b088d51ff891083f9017513488b034889dfff5018662e0f1f840000000000"
    "4883c5104983c7f00f8532ffffff4488f04883c4105b415c415e415f5dc3")
# The original copies each child's shared pointer (atomic increment and decrement) just to read the child's finished
# flag, and keeps looping after the answer is known. Same result here: the group's own flag (+8), then every child's
# flag (+0x8a), stopping at the first unfinished child; with no children the flag byte is returned as before.
NEEDS_DESTROY_ASM = """
    mov al, byte ptr [rdi + 8]
    test al, al
    je nd_no
    mov ecx, dword ptr [rdi + 0x4c]
    test ecx, ecx
    je nd_done
    mov rdx, qword ptr [rdi + 0x50]
nd_loop:
    mov r8, qword ptr [rdx]
    cmp byte ptr [r8 + 0x8a], 0
    je nd_no
    add rdx, 0x10
    dec ecx
    jne nd_loop
    mov al, 1
nd_done:
    ret
nd_no:
    xor eax, eax
    ret
"""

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


def build_tree_fire_stub():
    code = assemble(TREE_FIRE_ASM, TREE_FIRE_STUB)
    return code + bytes([0xCC]) * (len(TREE_FIRE_STUB_ORIGINAL) - len(code))


def build_tree_fire_call():
    return assemble(f"call {TREE_FIRE_STUB:#x}", TREE_FIRE_CALL)


def build_pc_stubs():
    code = assemble(PC_ASM, PC_STUBS)
    return code + bytes([0xCC]) * (len(PC_STUBS_ORIGINAL) - len(code))


def build_needs_destroy():
    code = assemble(NEEDS_DESTROY_ASM, NEEDS_DESTROY)
    return code + bytes([0xCC]) * (len(NEEDS_DESTROY_ORIGINAL) - len(code))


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
    Patch("group_needs_destroy", [Region(NEEDS_DESTROY, NEEDS_DESTROY_ORIGINAL, build_needs_destroy,
                                         "8a470884c074238b4f4c85c9741b488b57504c8b024180b88a00000000740b4883c210ffc975ebb001c331c0c3"
                                         + "cc" * 225)],
          "effect groups check their children without atomic refcount churn, stopping at the first unfinished child"),
    Patch("tree_fire_thinning", [Region(TREE_FIRE_STUB, TREE_FIRE_STUB_ORIGINAL, build_tree_fire_stub,
                                        "ff05421ad704f6053b1ad704017505e9cc5e520031c0c3cccccccccccccccccc"),
                                 Region(TREE_FIRE_CALL, bytes.fromhex("e899000000"), build_tree_fire_call, "e8b9a1adff")],
          "every second burning tree gets no flame effect (trees still burn and char)"),
    Patch("particle_count_cache", [
        Region(PC_STUBS, PC_STUBS_ORIGINAL, build_pc_stubs,
               "803d251ad70400741348393d281ad704750aa110cb270500000000c357e84e09df025fa310cb27050000000048893d051ad704"
               "c605f219d70401c3c605ea19d70400e9390edf02" + "cc" * 9),
        Region(TOTAL_DRAWN_CALLS[0], bytes.fromhex("e82feaffff"), lambda: assemble(f"call {PC_STUBS:#x}", TOTAL_DRAWN_CALLS[0]), "e8bfe020fd"),
        Region(TOTAL_DRAWN_CALLS[1], bytes.fromhex("e89fe9ffff"), lambda: assemble(f"call {PC_STUBS:#x}", TOTAL_DRAWN_CALLS[1]), "e82fe020fd"),
        Region(UPDATE_SIMULATION_CALL, bytes.fromhex("e851f8ffff"), lambda: assemble(f"call {PC_INVALIDATE:#x}", UPDATE_SIMULATION_CALL), "e80cea20fd")],
          "the particle total (walked twice per frame) is computed once per simulation step"),
]}
SHIPPED = ["emitter_pool_lock", "burst_rigid_lock", "group_needs_destroy", "particle_count_cache"]  # what the one-click patcher installs: only patches with a measured gain (BENCH-3, BENCH-6)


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
