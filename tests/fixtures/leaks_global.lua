-- Fixture: sets a global; it must not leak into _G or other test files.
LEAKED_FROM_FIXTURE = true
test("fixture test", function() end)
