# Changelog

[Chinese](docs/CHANGELOG_zh.md)

## [0.3.1](https://github.com/Sidney-sunny/MoonSpoof/releases/tag/v0.3.1) — 2027-01-01

- Pin MoonBit `1.0.0-rc3+59b6157b9` for source builds. Qualify black-box test references and declare JS and Wasm exports with `#export_name`. The public library signatures and the names exported by both shipped engines are unchanged.
- The registration example now exposes `Registry` as an abstract type with the same methods. Its snapshot header includes the library version. Use `Registry::rebuild` to migrate earlier snapshots from the original names.

## [0.3.0](https://mooncakes.io/modules/Sidney-sunny/moonspoof) — 2026-11-26

- Use augmented Script_Extensions and the Unicode 16.0 literal Allowed profile for all six restriction levels. Mixed-script diagnostics and the default profile use the same resolved sets. Exhaustive `RestrictionLevel` matches must handle `AsciiOnly`.
- Run the showcase's comparison, inspection, bidi diagnostics and batch scanning in WebAssembly. Include the binary and its checksum in production and release artifacts.
- Upgrade the reviewed toolchain to official MoonBit `0.10.20+65efd5b93` (latest verified 2026-11-14). Adapt browser/CLI JSON serialization to `@json.to_json`, regenerate interfaces and migrate derived-trait syntax with the official formatter. Keep existing release archives verifiable with their original compiler.
- Run supported backend checks, builds, tests and public API examples against both the pin and official `latest` in CI, including a weekly compatibility run. Record actual toolchain versions and reproduction steps in the bilingual compatibility guide.

## [0.2.0](https://github.com/Sidney-sunny/MoonSpoof/releases/tag/v0.2.0) - 2026-10-30

Baseline: changes below are relative to the GitHub v0.1.0 tag. The later Mooncakes 0.1.0 already includes many script/status/number APIs; see [release and migration notes](docs/RELEASE_0.2.0.md).

### Added

- Added public `get_library_version()` and registry metadata derived from it, with an explicit 0.1.0-to-0.2.0 rebuild regression. Release archives now verify clean-commit build metadata, engine/site hashes, complete notices and independent checksums; benchmarks cover both key and batch policies.
- Acceptance audit on MoonBit 0.10.18, exact compiler checks in CI, explicit per-target check/build/test steps, and clean public-registry consumer verification. Retained Unicode/Manrope licenses, generated data attribution and distributed showcase license copies; the 0.2.0 distribution carries these notices without overwriting registry 0.1.0.
- Optional checksum-pinned ICU4J 76.1 / Unicode 16 reference harness, a 42-case corpus with exact baselines for all 12 observed field differences, a bilingual mechanism coverage matrix and a dedicated CI job. Added long combining, supplementary/control, stable-key and pair/batch regressions; reference tests reject unreviewed or stale differences and corrupt artifacts.
- Opt-in decimal mixing APIs using all 76 Unicode 16.0.0 Nd families, with typed first-conflict evidence and versioned registration migration. Full-code-space source verification now checks 4,456,448 property assertions; existing profiles and keys remain unchanged.
- Explicit Identifier_Status lookup and optional literal-codepoint filtering with typed first-failure evidence. Registration examples demonstrate opting in with a new application policy version and reviewing newly rejected accounts during migration. Canonical-equivalence closure and full General Security Profile conformance are not claimed.
- Additive full-script lookups and UTS #39 augmented/resolved script sets, including shared-character constraints and Japanese/Korean/Han-Bopomofo writing systems; exhaustive official-property verification across all 1,114,112 codepoints.
- Pinned ScriptExtensions, PropertyValueAliases, and IdentifierStatus sources, strict property parsing, and complete low-level Unicode property tables. Existing script categories and default identifier policies are unchanged.
- Public-API account-registration reference store with explicit syntax/profile choices, sensitive or folded keys, and separate accepted, duplicate, collision, and rejected decisions with character evidence.
- Versioned snapshots with validated restoration and all-or-nothing index rebuilding from original names. Stale metadata, forged keys, duplicate accounts, and newly introduced migration conflicts fail explicitly.
- A runnable `moon run cmd/registration` walkthrough, 20 integration acceptance tests, bilingual integration instructions, and CI execution for WASM, JavaScript, and native. The integration imports the public library API.

### Documentation

- Added a bilingual post-review roadmap with executable acceptance criteria and proposed v0.2.0 release gates. M1–M3 are implemented within their stated scopes; M4 completion is recorded in the roadmap and release evidence.
- Updated product positioning and README navigation for library integrators, distinguishing planned work and reference examples from actual application adoption.

### Fixed

- Official NFD verification now reads its vectors directly from the checksum-verified source, rejects empty or malformed suites, and no longer depends on a derived JSON cache that could silently reduce coverage.
- New Unicode downloads are checksum-checked before atomic cache publication; interrupted or invalid downloads no longer leave a bad cache that blocks subsequent retries.
- Unicode regeneration now requires the complete, reviewed source manifest before downloading or generating files, validates the pinned version, URLs, and checksum fields, and never rewrites the manifest from cached data. Added offline regression checks to CI.
- CI, Pages, and Copilot setup now install the shared compiler version from `.moon-version`, preventing unreviewed formatter and interface changes when the latest toolchain changes.

## [0.1.0](https://github.com/Sidney-sunny/MoonSpoof/releases/tag/v0.1.0) - 2026-10-12

First public release of MoonSpoof, a pure MoonBit Unicode confusable and identifier-risk engine with a bilingual browser showcase.

### Added

- Pinned Unicode 16.0.0 data for confusable mappings, scripts, canonical decomposition, full default case folding, and default ignorables; six official source files recorded with SHA-256 checksums.
- Stable application skeletons with NFD normalization, algorithmic Hangul decomposition, default-ignorable removal, and fullwidth ASCII/ideographic-space folding.
- Case-sensitive and case-insensitive pair comparison and hash-based batch collision groups, preserving first-seen order and duplicate entries.
- Character evidence, mixed-script restriction estimates, configurable identifier profiles, and risk rules for invisible characters, controls, bidi overrides, and file-extension spoof heuristics.
- Public MoonBit APIs, a CLI demonstration, JavaScript browser bindings, and WASM, JavaScript, and native compiler-target support.
- A Chinese/English React showcase with pair comparison, character diagnostics, batch scanning, bidi rendering, a worker-based engine, and GitHub Pages deployment.
- Unit, regression, whitebox, property, browser ABI, and worker-lifecycle tests; official Unicode normalization/mapping verification and reproducible benchmark tools.
- Bilingual API, architecture, implementation-scope, benchmark, and branding documentation.

### Corrected during pre-release development

- Replaced partial normalization and casing with Unicode-backed NFD and full default C/F folding.
- Made case-insensitive comparison depend exclusively on folded-key equality, matching case-insensitive batch grouping. For example, `I` and `l` collide in sensitive mode but differ in folded mode; the two policies are separate equivalence relations.
- Stabilized mapping/normalization output, including Hangul and mapping targets that normalize into another mapped codepoint.
- Corrected diagnostic JSON control escaping, astral-codepoint handling, CJK restriction estimates, batch ordering, and worker failure handling.
- Made generated Unicode source-manifest ordering portable across platforms.

### Scope and compatibility

- MoonSpoof implements selected UTS #39 mechanisms and does not claim full conformance. A matching key or risk signal does not establish malicious intent.
- Script analysis exposes eleven named categories plus Unknown. Script_Extensions, Identifier_Status, mixed-number detection, NFKC/NFKD, and bidi skeleton reordering are outside this release.
- Identifier profiles are application policies; callers must enforce their own identifier syntax. File-extension spoof detection is a heuristic.
- Fullwidth folding and normalization to stable keys are application extensions. Store the library and Unicode data versions with persisted keys, and recompute keys when upgrading.

See the [implementation scope](docs/SPECIFICATION.md), [API contracts](docs/API_SPECIFICATION.md), and [live showcase](https://sidney-sunny.github.io/MoonSpoof/).
