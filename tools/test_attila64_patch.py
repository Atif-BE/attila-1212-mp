import os, shutil, tempfile, unittest

import attila64_patch as ap

try:
    import capstone
except ImportError:
    capstone = None


def disasm(code, addr):
    md = capstone.Cs(capstone.CS_ARCH_X86, capstone.CS_MODE_64)
    return list(md.disasm(code, addr))


@unittest.skipUnless(capstone, "capstone not installed")
class EmitterPoolLockTest(unittest.TestCase):
    def setUp(self):
        self.patch = ap.PATCHES["emitter_pool_lock"]
        self.region = self.patch.regions[0]
        self.code = self.region.new_bytes()

    def test_fits_its_region(self):
        self.assertEqual(len(self.code), len(self.region.original))

    def test_keeps_both_entry_points(self):
        ins = disasm(self.code, self.region.address)
        starts = {i.address for i in ins}
        self.assertIn(ap.GET_FREE_INSTANCE, starts)
        self.assertIn(ap.ADD_TO_DEAD_LIST, starts)
        self.assertEqual(sum(i.size for i in ins), len(self.code), "the whole region must disassemble")

    def _function(self, start, end):
        return [i for i in disasm(self.code, self.region.address) if start <= i.address < end]

    def _check_locked(self, ins):
        text = [f"{i.mnemonic} {i.op_str}".strip() for i in ins]
        lock = next(k for k, t in enumerate(text) if t.startswith("lock bts"))
        self.assertLess(lock, 4, "the lock is taken before any pool access")
        rets = [k for k, t in enumerate(text) if t == "ret"]
        self.assertTrue(rets)
        for k in rets:
            before = text[max(0, k - 4):k]
            self.assertTrue(any(t.startswith("mov byte ptr") and t.endswith(", 0") for t in before), f"release before ret at {ins[k].address:x}: {before}")
        lock_ops = [t for t in text if "0x527cb00" in t or "rip" in t]
        self.assertTrue(lock_ops)

    def test_get_free_instance_is_locked(self):
        self._check_locked(self._function(ap.GET_FREE_INSTANCE, ap.ADD_TO_DEAD_LIST))

    def test_add_to_dead_list_is_locked_and_calls_push_back(self):
        ins = self._function(ap.ADD_TO_DEAD_LIST, ap.REGION_END)
        self._check_locked(ins)
        calls = [i for i in ins if i.mnemonic == "call"]
        self.assertEqual([int(c.op_str, 16) for c in calls], [ap.PUSH_BACK])

    def test_lock_byte_is_past_bss(self):
        self.assertGreaterEqual(ap.LOCK_ADDR, ap.BSS_END)
        self.assertLess(ap.LOCK_ADDR, (ap.BSS_END | 0xFFF) + 1, "same page as the end of .bss, so it is mapped")


@unittest.skipUnless(capstone, "capstone not installed")
class BurstRigidLockTest(unittest.TestCase):
    def setUp(self):
        self.patch = ap.PATCHES["burst_rigid_lock"]
        self.stub, self.slot = self.patch.regions

    def test_vtable_slot_points_at_the_stub(self):
        self.assertEqual(self.slot.address, ap.BURST_VTABLE_SLOT)
        self.assertEqual(self.slot.original, ap.BURST_UPDATE_EMITTER.to_bytes(8, "little"))
        self.assertEqual(self.slot.new_bytes(), self.stub.address.to_bytes(8, "little"))

    def test_stub_locks_calls_the_original_and_releases(self):
        ins = disasm(self.stub.new_bytes(), self.stub.address)
        text = [f"{i.mnemonic} {i.op_str}".strip() for i in ins]
        self.assertTrue(text[0].startswith("lock bts"))
        lock_target = ins[0].address + ins[0].size + int(text[0].split("rip + ")[1].split("]")[0], 16)
        self.assertEqual(lock_target, ap.BURST_LOCK_ADDR)
        self.assertNotEqual(ap.BURST_LOCK_ADDR, ap.LOCK_ADDR, "the pool lock is taken inside update_emitter")
        calls = [int(i.op_str, 16) for i in ins if i.mnemonic == "call"]
        self.assertEqual(calls, [ap.BURST_UPDATE_EMITTER])
        k = text.index("ret")
        self.assertTrue(text[k - 1].startswith("mov byte ptr") and text[k - 1].endswith(", 0"))

    def test_stub_leaves_argument_registers_alone(self):
        ins = disasm(self.stub.new_bytes(), self.stub.address)
        for i in ins:
            if i.mnemonic in ("call", "ret", "pause", "jmp", "jae", "jb", "jnc", "jc", "int3") or i.mnemonic.startswith("lock"):
                continue
            first = i.op_str.split(",")[0]
            self.assertTrue(first.startswith(("rsp", "byte ptr", "dword ptr")), f"writes {first}: {i.mnemonic} {i.op_str}")

    def test_stub_is_in_dead_code(self):
        self.assertEqual(self.stub.address, ap.CAVE)
        self.assertLessEqual(len(self.stub.new_bytes()), ap.CAVE_SIZE)


class ApplyRevertTest(unittest.TestCase):
    def setUp(self):
        self.dir = tempfile.mkdtemp()
        self.path = os.path.join(self.dir, "Attila")
        regions = [r for p in ap.PATCHES.values() for r in p.regions]
        size = max(r.offset + len(r.original) for r in regions) + 64
        data = bytearray(os.urandom(size))
        for r in regions:
            data[r.offset:r.offset + len(r.original)] = r.original
        with open(self.path, "wb") as f:
            f.write(data)
        self.pristine = bytes(data)

    def tearDown(self):
        shutil.rmtree(self.dir)

    def read(self):
        with open(self.path, "rb") as f:
            return f.read()

    def test_apply_then_revert_restores_the_file(self):
        self.assertEqual(ap.status(self.path), {n: "original" for n in ap.PATCHES})
        ap.apply(self.path, list(ap.PATCHES))
        self.assertEqual(ap.status(self.path), {n: "patched" for n in ap.PATCHES})
        self.assertNotEqual(self.read(), self.pristine)
        ap.apply(self.path, list(ap.PATCHES))
        ap.revert(self.path, list(ap.PATCHES))
        self.assertEqual(self.read(), self.pristine)

    def test_refuses_a_different_game_file(self):
        p = next(iter(ap.PATCHES.values()))
        with open(self.path, "r+b") as f:
            f.seek(p.regions[0].offset)
            f.write(b"\x00")
        self.assertEqual(ap.status(self.path)[p.name], "unknown")
        with self.assertRaises(SystemExit):
            ap.apply(self.path, [p.name])
        with self.assertRaises(SystemExit):
            ap.revert(self.path, [p.name])


@unittest.skipUnless(capstone, "capstone not installed")
class NeedsDestroyTest(unittest.TestCase):
    def setUp(self):
        r = ap.PATCHES["group_needs_destroy"].regions[0]
        self.ins = [i for i in disasm(r.new_bytes(), r.address) if i.mnemonic != "int3"]
        self.text = [f"{i.mnemonic} {i.op_str}".strip() for i in self.ins]
        self.original = [f"{i.mnemonic} {i.op_str}".strip() for i in disasm(r.original, r.address)]

    def test_no_atomic_operations(self):
        self.assertTrue(any(t.startswith("lock") for t in self.original), "the original has the atomic refcount pair")
        self.assertFalse(any(t.startswith("lock") or "xadd" in t for t in self.text))

    def test_reads_the_same_fields_as_the_original(self):
        for field in ("rdi + 8]", "rdi + 0x4c]", "rdi + 0x50]", "+ 0x8a], 0"):
            self.assertTrue(any(field in t for t in self.text), field)
            self.assertTrue(any(field in t for t in self.original), field)

    def test_one_loop_with_an_early_exit(self):
        back = [i for i in self.ins if i.mnemonic.startswith("j") and int(i.op_str, 16) < i.address]
        self.assertEqual(len(back), 1, "one loop")
        exits = [i for i in self.ins if i.mnemonic == "je" and int(i.op_str, 16) > i.address]
        self.assertGreaterEqual(len(exits), 2, "leaves on an unset group flag and on the first unfinished child")
        self.assertFalse(any(i.mnemonic == "call" for i in self.ins), "no calls")


@unittest.skipUnless(capstone, "capstone not installed")
class TreeFireThinningTest(unittest.TestCase):
    def setUp(self):
        self.stub, self.call = ap.PATCHES["tree_fire_thinning"].regions
        self.ins = [i for i in disasm(self.stub.new_bytes(), self.stub.address) if i.mnemonic != "int3"]

    def test_call_site_goes_to_the_stub(self):
        (call,) = disasm(self.call.new_bytes(), self.call.address)
        self.assertEqual(call.mnemonic, "call")
        self.assertEqual(int(call.op_str, 16), ap.TREE_FIRE_STUB)
        (orig,) = disasm(self.call.original, self.call.address)
        self.assertEqual(int(orig.op_str, 16), ap.SET_INSTANCE_ON_FIRE)

    def test_stub_keeps_or_skips(self):
        jumps = [int(i.op_str, 16) for i in self.ins if i.mnemonic == "jmp"]
        self.assertEqual(jumps, [ap.SET_INSTANCE_ON_FIRE], "kept trees tail-jump to the original")
        text = [f"{i.mnemonic} {i.op_str}".strip() for i in self.ins]
        self.assertEqual(text[-2:], ["xor eax, eax", "ret"], "skipped trees return false")
        for i in self.ins[:2]:
            target = i.address + i.size + int(i.op_str.split("rip + ")[1].split("]")[0], 16)
            self.assertEqual(target, ap.TREE_FIRE_COUNTER)
        self.assertNotIn(ap.TREE_FIRE_COUNTER, (ap.LOCK_ADDR, ap.BURST_LOCK_ADDR))

    def test_stub_does_not_overlap_the_burst_stub(self):
        burst = ap.PATCHES["burst_rigid_lock"].regions[0]
        self.assertGreaterEqual(self.stub.address, burst.address + len(burst.original))
        self.assertLessEqual(self.stub.address + len(self.stub.original), ap.CAVE + ap.CAVE_SIZE)


@unittest.skipUnless(capstone, "capstone not installed")
class ParticleCountCacheTest(unittest.TestCase):
    def setUp(self):
        self.stubs, *self.calls = ap.PATCHES["particle_count_cache"].regions
        self.ins = [i for i in disasm(self.stubs.new_bytes(), self.stubs.address) if i.mnemonic != "int3"]

    def rip_target(self, i):
        return i.address + i.size + int(i.op_str.split("rip + ")[1].split("]")[0], 16)

    def test_call_sites(self):
        targets = [int(disasm(r.new_bytes(), r.address)[0].op_str, 16) for r in self.calls]
        self.assertEqual(targets, [ap.PC_STUBS, ap.PC_STUBS, ap.PC_INVALIDATE])
        originals = [int(disasm(r.original, r.address)[0].op_str, 16) for r in self.calls]
        self.assertEqual(originals, [ap.TOTAL_DRAWN, ap.TOTAL_DRAWN, ap.UPDATE_SIMULATION])

    def test_invalidate_clears_the_flag_then_runs_the_simulation(self):
        inv = [i for i in self.ins if i.address >= ap.PC_INVALIDATE]
        self.assertEqual(inv[0].address, ap.PC_INVALIDATE)
        self.assertTrue(inv[0].op_str.startswith("byte ptr") and inv[0].op_str.endswith(", 0"))
        self.assertEqual(self.rip_target(inv[0]), ap.PC_VALID)
        self.assertEqual((inv[1].mnemonic, int(inv[1].op_str, 16)), ("jmp", ap.UPDATE_SIMULATION))

    def test_cache_checks_flag_and_node_and_calls_the_original_on_a_miss(self):
        stub = [i for i in self.ins if i.address < ap.PC_INVALIDATE]
        rip = {self.rip_target(i) for i in stub if "rip" in i.op_str}
        self.assertTrue({ap.PC_VALID, ap.PC_NODE} <= rip)
        calls = [int(i.op_str, 16) for i in stub if i.mnemonic == "call"]
        self.assertEqual(calls, [ap.TOTAL_DRAWN])
        self.assertEqual([i.mnemonic for i in stub].count("ret"), 2, "a hit and a miss path")
        self.assertTrue(any(i.mnemonic == "cmp" and "rdi" in i.op_str for i in stub), "the cached value belongs to one node")

    def test_data_does_not_overlap_the_locks(self):
        used = {ap.LOCK_ADDR, ap.BURST_LOCK_ADDR, ap.TREE_FIRE_COUNTER}
        self.assertFalse({ap.PC_VALID, ap.PC_COUNT, ap.PC_NODE} & used)
        self.assertLess(ap.PC_NODE + 8, (ap.BSS_END | 0xFFF) + 1)


class PrebuiltBytesTest(unittest.TestCase):
    @unittest.skipUnless(ap.keystone, "keystone not installed")
    def test_shipped_bytes_match_the_assembly_source(self):
        for p in ap.PATCHES.values():
            for r in p.regions:
                self.assertEqual(r.assembled_bytes(), r.new_bytes(), f"{p.name} at {r.address:#x}: rebuild PREBUILT")

    def test_patching_needs_no_assembler(self):
        saved = ap.keystone
        ap.keystone = None
        try:
            for p in ap.PATCHES.values():
                for r in p.regions:
                    self.assertEqual(len(r.new_bytes()), len(r.original))
        finally:
            ap.keystone = saved


@unittest.skipUnless(os.path.exists(ap.GAME_ELF), "64-bit game not installed")
class RealGameFileTest(unittest.TestCase):
    def test_known_bytes_match_the_installed_game(self):
        for name, state in ap.status(ap.GAME_ELF).items():
            self.assertIn(state, ("original", "patched"), name)


if __name__ == "__main__":
    unittest.main()
