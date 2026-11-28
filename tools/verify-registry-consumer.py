"""Verify the public registry package in a clean consumer module, using no local override."""

from pathlib import Path
import subprocess
import tempfile
import argparse
import re

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--version", default="0.1.0", help="Exact public registry version to install")
args = parser.parse_args()
if not re.fullmatch(r"\d+\.\d+\.\d+", args.version):
    parser.error("Expected a numeric MAJOR.MINOR.PATCH registry version")

root = Path(__file__).resolve().parent.parent
work = root / "_build" / "acceptance"
work.mkdir(parents=True, exist_ok=True)
with tempfile.TemporaryDirectory(prefix="public-consumer-", dir=work) as directory:
    consumer = Path(directory)
    (consumer / "moon.mod").write_text('''name = "acceptance/consumer"
version = "0.0.0"
import {
  "Sidney-sunny/moonspoof@VERSION",
}
'''.replace("@VERSION", f"@{args.version}"), encoding="utf-8")
    (consumer / "moon.pkg").write_text('''import {
  "Sidney-sunny/moonspoof" @moonspoof,
}
pkgtype(kind: "executable")
''', encoding="utf-8")
    main = '''///|
fn main raise {
  assert_true(@moonspoof.are_confusable("paypal", "p\\u0430ypal"))
  assert_eq(@moonspoof.get_decimal_systems("user1\\u0661"), [0x30, 0x660])
  assert_true(@moonspoof.has_mixed_numbers("user1\\u0661"))
  assert_true(@moonspoof.validate_identifier_status("alice中文") is Ok(_))
  println("Public registry consumer passed")
}
'''
    version = tuple(map(int, args.version.split(".")))
    if version >= (0, 2, 0):
        main = main.replace('fn main raise {', 'fn main raise {\n'
                            f'  assert_eq(@moonspoof.get_library_version(), "{args.version}")')
    if version >= (0, 3, 0):
        main = main.replace('  println("Public registry consumer passed")', r'''  assert_eq(@moonspoof.get_restriction_level("alice"), @moonspoof.RestrictionLevel::AsciiOnly)
  assert_eq(@moonspoof.get_restriction_level("中文ㄅ"), @moonspoof.RestrictionLevel::SingleScript)
  assert_eq(@moonspoof.resolve_script_set("中文ㄅ"), @moonspoof.ScriptSet::Scripts(["Hanb"]))
  assert_eq(@moonspoof.get_restriction_level("aअ"), @moonspoof.RestrictionLevel::ModeratelyRestrictive)
  assert_true(@moonspoof.is_mixed_script("aー"))
  assert_eq(@moonspoof.get_script_extensions(0x30FC), ["Hiragana", "Katakana"])
  assert_eq(@moonspoof.resolve_script_set("aー"), @moonspoof.ScriptSet::Scripts([]))
  assert_eq(@moonspoof.get_restriction_level("aー"), @moonspoof.RestrictionLevel::HighlyRestrictive)
  assert_eq(@moonspoof.resolve_script_set("あー"), @moonspoof.ScriptSet::Scripts(["Hiragana", "Jpan"]))
  assert_eq(@moonspoof.get_restriction_level("あー"), @moonspoof.RestrictionLevel::SingleScript)
  assert_eq(@moonspoof.get_restriction_level("\u01EE"), @moonspoof.RestrictionLevel::SingleScript)
  assert_eq(@moonspoof.get_restriction_level("\u01B7\u030C"), @moonspoof.RestrictionLevel::Unrestricted)
  assert_eq(@moonspoof.skeleton("\u01EE"), @moonspoof.skeleton("\u01B7\u030C"))
  let first = "A1<\u05E9\u05C2"
  let second = "\u0391\u05E9\u05BA>1"
  assert_eq(@moonspoof.skeleton(first), "Al<\u05E9\u0307")
  assert_eq(@moonspoof.skeleton(second), "A\u05E9\u0307>l")
  assert_false(@moonspoof.are_confusable(first, second))
  assert_eq(@moonspoof.skeleton("abc\u202E.txt"), "abc.txt")
  assert_true(@moonspoof.has_bidi_override("abc\u202E.txt"))
  assert_true(@moonspoof.validate_identifier("ねガ") is Ok(_))
  assert_true(@moonspoof.validate_identifier("aअ") is Err(_))
  println("Public registry consumer passed")''')
    (consumer / "main.mbt").write_text(main, encoding="utf-8")
    def run(command, label):
        result = subprocess.run(
            command, cwd=consumer,
            capture_output=True, text=True, encoding="utf-8", errors="replace",
        )
        details = result.stdout + result.stderr
        (work / f"public-consumer-{label}.log").write_text(details, encoding="utf-8")
        if result.returncode:
            tail = "\n".join(details.splitlines()[-40:])
            raise SystemExit(f"Registry consumer failed ({label}):\n{tail}")

    # A clean CI runner has no registry index; do not depend on the user's cache.
    run(["moon", "update"], "update")
    for target in ("wasm", "js"):
        run(["moon", "run", ".", "--target", target], target)
        print(f"Sidney-sunny/moonspoof@{args.version}: public registry consumer passed ({target})")
    if version >= (0, 2, 0):
        installed = consumer / ".mooncakes" / "Sidney-sunny" / "moonspoof"
        for notice in ("LICENSE", "THIRD_PARTY_NOTICES.md", "licenses/UNICODE-3.0.txt",
                       "licenses/Manrope-OFL-1.1.txt", "licenses/React-MIT.txt", "licenses/Vite-LICENSE.txt"):
            if not (installed / notice).is_file():
                raise SystemExit(f"Published package is missing {notice}")
        print(f"Sidney-sunny/moonspoof@{args.version}: upstream distribution notices verified")
