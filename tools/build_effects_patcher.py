#!/usr/bin/env python3
"""Builds build/patcher/Attila64 Effects Patch.exe (one file, no Python needed) from attila64_effects_patcher.py.

Usage: python tools/build_effects_patcher.py
Needs PyInstaller (pip install pyinstaller). Runs the patch tests first and refuses to build if they fail.
"""
import os, subprocess, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TOOLS = os.path.join(ROOT, "tools")
OUT = os.path.join(ROOT, "build", "patcher")
NAME = "Attila64 Effects Patch"


def main():
    tests = subprocess.run([sys.executable, "-m", "unittest", "test_attila64_patch", "test_attila64_effects_patcher"], cwd=TOOLS)
    if tests.returncode:
        raise SystemExit("tests failed; not building")
    work = os.path.join(ROOT, "build", "pyinstaller")
    subprocess.run([sys.executable, "-m", "PyInstaller", "--onefile", "--windowed", "--noconfirm", "--clean",
                    "--name", NAME, "--distpath", OUT, "--workpath", work, "--specpath", work,
                    "--paths", TOOLS, "--exclude-module", "keystone", "--exclude-module", "capstone",
                    os.path.join(TOOLS, "attila64_effects_patcher.py")], check=True)
    exe = os.path.join(OUT, NAME + ".exe")
    print(f"built {exe} ({os.path.getsize(exe) // 1024} KB)")


if __name__ == "__main__":
    main()
