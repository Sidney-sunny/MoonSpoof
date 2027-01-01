# Toolchain compatibility

[Chinese](TOOLCHAIN_COMPATIBILITY_zh.md) · [README](../README.md)

The [current pin](../.moon-version) is `moonc 1.0.0-rc3+59b6157b9`. CI's pinned
jobs, Pages and Copilot read the same file. The [November snapshot](ACCEPTANCE.md#november-acceptance-evidence)
used RC1. The [`v0.3.0` tag](https://github.com/Sidney-sunny/MoonSpoof/blob/v0.3.0/.moon-version)
still uses `0.10.20+65efd5b93`.

## RC3 verification

On 2027-01-01, all 19 Windows x64 binaries matched both the
[official `latest` checksums](https://cli.moonbitlang.com/binaries/latest/moonbit-windows-x86_64.sha256)
and the [RC3 checksums](https://cli.moonbitlang.com/binaries/1.0.0-rc3%2B59b6157b9/moonbit-windows-x86_64.sha256).
The checks below ran locally on Windows x64 with Node.js 22.22.1, pnpm 11.14.0
and Java 21. GitHub Actions runs separately on Ubuntu.

```text
moon 0.1.20261218 (6ec65ea 2026-12-18)
moonc v1.0.0-rc3+59b6157b9 (2026-12-22)
moonrun 0.1.20261218 (6ec65ea 2026-12-18)
```

Black-box tests now qualify package references. The bindings declare exports
with [`#export_name`](https://docs.moonbitlang.com/en/stable/language/ffi.html#export-functions).
The standalone JS engine retains all 15 function names and the browser Wasm
engine retains all seven. The registration example exposes `Registry` as an
abstract type with the same public methods. The main library's public signatures
and the generated Unicode tables are unchanged.

| Check | Result |
| --- | --- |
| Wasm, JS and native | Warning-free checks, successful builds and 102 passing tests per backend |
| `cmd/main` and `cmd/registration` | Both examples ran on all three backends |
| Frozen frontend install and production build | 17 ABI and Worker tests passed, Vite build succeeded |
| Unicode 16.0.0 | Nine source checksums, 19,965 normalization vectors, 99,825 normalization assertions, 6,355 mappings, 1,557 case folds and 4,456,448 property assertions passed |
| ICU4J 76.1 | Seven harness tests and 44 cases passed, including 220 exact and 540 property assertions |
| Mooncakes consumers | 0.1.0, 0.2.0 and 0.3.0 passed on Wasm and JS |
| Generator and release tooling | 19 generator tests and 18 packaging tests passed |

## Reproduce

Use the [official installer](https://www.moonbitlang.com/download/) with the URL-encoded
selector from the verifier. If the pinned toolchain is already on `PATH`, skip
the first two lines. The following PowerShell commands run from the repository root.

```powershell
$env:MOONBIT_INSTALL_VERSION = (python tools/verify-toolchain.py --installer-version)
Invoke-RestMethod https://cli.moonbitlang.com/install/powershell.ps1 | Invoke-Expression
moon version --all
python tools/verify-toolchain.py
python -m unittest discover -s tools/data-generator -p 'test_*.py'
python -m unittest discover -s tools -p 'test_package_release.py'
python tools/data-generator/generate.py
moon info
moon fmt

foreach ($backend in @('wasm', 'js', 'native')) {
  moon check --deny-warn --target $backend
  moon build --target $backend
  moon test --target $backend
  moon run cmd/main --target $backend
  moon run cmd/registration --target $backend
}

Push-Location playground
try {
  pnpm install --frozen-lockfile
  pnpm run check
  pnpm run verify:unicode
  pnpm run verify:icu
} finally {
  Pop-Location
}
node --test tools/icu-reference/reference.test.mjs
foreach ($version in @('0.1.0', '0.2.0', '0.3.0', '0.3.1')) {
  python tools/verify-registry-consumer.py --version $version
}
```

On Linux/macOS, export `MOONBIT_INSTALL_VERSION="$(python3 tools/verify-toolchain.py --installer-version)"` before running the official Unix installer and add `$HOME/.moon/bin` to `PATH`.

## Continuous compatibility checks

[Engine/showcase CI](../.github/workflows/ci.yml) checks both `pinned` and `latest`
toolchains on pushes, pull requests, manual runs and Mondays at 03:00 UTC.
Each backend is checked, built, tested and used to run both public API examples.
Both toolchains also run the frozen frontend build, ABI/Worker tests, Unicode
verification and clean registry consumers. Every installation prints
`moon version --all`.

The rolling jobs explicitly use `verify-toolchain.py --allow-unpinned` and
`MOONSPOOF_ALLOW_UNPINNED_TOOLCHAIN=1` for browser engine builds. Normal builds,
Pages and Copilot still enforce the reviewed pin. Release verification continues
to require a matching actual compiler in the artifact metadata.

The [0.2.0 release](RELEASE_0.2.0.md) and [acceptance audit](ACCEPTANCE.md) are
historical records for the 2026-10-30 release. Check out `v0.2.0` to reproduce that
release with its original 0.10.18 pin.
