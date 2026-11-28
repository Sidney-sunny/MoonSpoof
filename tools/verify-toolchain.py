"""Fail CI when moonc does not match the reviewed compiler pin."""

from pathlib import Path
import argparse
import re
import subprocess
import json
from urllib.parse import quote

root = Path(__file__).resolve().parent.parent
parser = argparse.ArgumentParser(description=__doc__)
mode = parser.add_mutually_exclusive_group()
mode.add_argument("--allow-unpinned", action="store_true",
                  help="Report the installed compiler for rolling latest-toolchain CI")
mode.add_argument("--installer-version", action="store_true",
                  help="Print the URL-safe version selector for the official installer")
args = parser.parse_args()
expected = (root / ".moon-version").read_text(encoding="utf-8").strip()
if not re.fullmatch(r"\d+\.\d+\.\d+(?:-[0-9A-Za-z-]+(?:\.[0-9A-Za-z-]+)*)?\+[0-9a-f]+", expected):
    raise SystemExit("Expected an exact MoonBit compiler version and revision in .moon-version")
if args.installer_version:
    print(quote(expected, safe=""))
    raise SystemExit(0)
output = subprocess.check_output(["moonc", "-v"], text=True, encoding="utf-8").strip()
if not args.allow_unpinned and not re.search(rf"\bv{re.escape(expected)}(?:\s|$)", output):
    raise SystemExit(f"Compiler mismatch: expected {expected}; got {output}")
print(f"Rolling toolchain: {output}; reviewed pin: {expected}" if args.allow_unpinned
      else f"Verified moonc {expected}")
module = (root / "moon.mod").read_text(encoding="utf-8")
version = re.search(r'^version\s*=\s*"([^"]+)"', module, re.MULTILINE).group(1)
facade = (root / "version.mbt").read_text(encoding="utf-8")
if f'"{version}"' not in facade:
    raise SystemExit("Public library version differs from moon.mod")
if json.loads((root / "playground/package.json").read_text(encoding="utf-8"))["version"] != version:
    raise SystemExit("Showcase and module versions differ")
print(f"Verified module, facade and showcase release identity {version}")
