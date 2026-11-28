# Toolchain compatibility

[Chinese](TOOLCHAIN_COMPATIBILITY_zh.md) · [README](../README.md)

The current `main` pin is `moonc 1.0.0-rc1+3c0520448`, released on 2026-11-26. CI, Pages and the Copilot setup install the exact build. The GitHub `v0.3.0` tag retains its original `0.10.20` pin. [MoonBit 1.0 RC announcement](https://www.moonbitlang.com/blog/moonbit-1-0-rc)

## Previous toolchain verification

Verified on 2026-11-14 on Windows x64. The official release installer at the
[MoonBit download page](https://www.moonbitlang.com/download/) resolved `latest`
to `moonc 0.10.20+65efd5b93` (2026-11-05). This version is recorded at the
[`v0.3.0` tag](https://github.com/Sidney-sunny/MoonSpoof/blob/v0.3.0/.moon-version). All installed binaries matched the official
`moonbit-windows-x86_64.sha256` checksums.

## Actual toolchain

The validation used an installation in `A:\DevEnv\SDKs\MoonBit\moonspoof-latest-20261114`.
Actual `moon version --all` output:

```text
moon 0.1.20261104 (940aa18 2026-11-04) A:\DevEnv\SDKs\MoonBit\moonspoof-latest-20261114\bin\moon.exe
moonc v0.10.20+65efd5b93 (2026-11-05) A:\DevEnv\SDKs\MoonBit\moonspoof-latest-20261114\bin\moonc.exe
moonrun 0.1.20261104 (940aa18 2026-11-04) A:\DevEnv\SDKs\MoonBit\moonspoof-latest-20261114\bin\moonrun.exe

Feature flags enabled: rr_moon_mod,rr_moon_pkg
```

The JavaScript checks used Node.js 22.22.1 and pnpm 11.14.0. The optional reference
comparison used ICU4J 76.1 and Java 24.0.2; CI installs Temurin 21 for that comparison.

## Source and dependency changes

- Browser bindings and the registration CLI use `@json.to_json(value)`. The removed
  implicit `value.to_json()` methods previously caused 40 compilation errors.
  The CLI now explicitly imports `moonbitlang/core/json`.
- `moon fmt` migrated trailing `derive(...)` declarations to `#derive(...)`.
  Regenerated `.mbti` changes contain the corresponding syntax migration; public
  function signatures and type fields are unchanged.
- The module's `moon.mod` and package manifests remain supported. The library has
  no third-party runtime dependencies. Frozen frontend installation succeeded
  without dependency or lockfile changes.
- Release tooling accepts the newly reviewed pin while retaining verification of
  original 0.2.0 archives built with `0.10.18+6c83a7f62`.

## Verification results

| Entry | Result |
| --- | --- |
| `moon check`, `moon build`, `moon test` for `wasm`, `js`, `native` | Pass; 99 tests on each backend |
| `moon run cmd/main` and `moon run cmd/registration` for all three backends | Pass |
| Frozen frontend install and `pnpm --dir playground run check` | Pass; 14 ABI/Worker tests and Vite production build |
| `pnpm --dir playground run verify:unicode` | Pass; 19,965 normalization vectors, 99,825 normalization assertions, 6,355 mappings, 1,557 case folds, 4,456,448 property assertions and nine source checksums |
| Public Mooncakes 0.1.0 and 0.2.0 consumers | Pass on WASM/JS; 0.2.0 version and notices checked |
| Generator and packaging regression tests | Pass; 19 generator and 16 packaging tests |
| ICU reference checks | Pass; seven harness tests and 42 comparison cases, including 210 exact and 500 property assertions |
| Unicode regeneration, `moon info` and `moon fmt` | Pass; generated tables retain their committed content |
| CI, Pages and Copilot workflow definitions | Pass; actionlint and ShellCheck |

These executions were local on Windows x64. GitHub Actions is configured for
Ubuntu; the workflow changes have not been executed remotely as part of this
local validation. Other operating systems and backends were not tested.
The compiler still reports deprecation warnings for existing implicit trait-method
promotion; compilation and the checks above complete successfully.

## Reproduce

Use the version selector emitted by the verifier. It percent-encodes `+` for the download URL. For PowerShell:

```powershell
$env:MOONBIT_INSTALL_VERSION = (python tools/verify-toolchain.py --installer-version)
irm https://cli.moonbitlang.com/install/powershell.ps1 | iex
moon version --all
python tools/verify-toolchain.py

foreach ($backend in @('wasm', 'js', 'native')) {
  moon check --target $backend
  moon build --target $backend
  moon test --target $backend
  moon run cmd/main --target $backend
  moon run cmd/registration --target $backend
}

pnpm --dir playground install --frozen-lockfile
pnpm --dir playground run check
pnpm --dir playground run verify:unicode
python tools/verify-registry-consumer.py --version 0.3.0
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
