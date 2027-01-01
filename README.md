<p align="center">
  <img src="docs/assets/banner.png" alt="MoonSpoof: Unicode Spoof Detection for MoonBit" width="960" />
</p>

<p align="center">
  <a href="https://mooncakes.io/modules/Sidney-sunny/moonspoof"><img alt="Mooncakes" src="https://img.shields.io/badge/mooncakes.io-Sidney--sunny%2Fmoonspoof-ff813f?style=flat-square" /></a>
  <a href="https://github.com/Sidney-sunny/MoonSpoof"><img alt="GitHub" src="https://img.shields.io/badge/GitHub-Sidney--sunny%2FMoonSpoof-181717?style=flat-square&logo=github" /></a>
  <img alt="Version 0.3.1" src="https://img.shields.io/badge/Version-0.3.1-334155?style=flat-square" />
  <img alt="Unicode 16.0" src="https://img.shields.io/badge/Unicode-16.0.0-334155?style=flat-square" />
  <img alt="UTS #39" src="https://img.shields.io/badge/Standard-UTS_%2339-334155?style=flat-square" />
  <img alt="Targets WASM JS Native" src="https://img.shields.io/badge/Targets-WASM_%7C_JS_%7C_Native-334155?style=flat-square" />
  <a href="LICENSE"><img alt="Apache 2.0" src="https://img.shields.io/badge/License-Apache_2.0-334155?style=flat-square" /></a>
  <img alt="MoonBit Hackathon 2026" src="https://img.shields.io/badge/MoonBit-2026_Hackathon-000000?style=flat-square" />
</p>

<p align="center">
  Unicode confusable keys, character evidence, and batch collision detection for MoonBit.
</p>

<p align="center">
  <a href="docs/README_zh.md"><strong>简体中文文档</strong></a> ·
  <a href="#quickstart">Quickstart</a> ·
  <a href="docs/API_SPECIFICATION.md">API Specification</a> ·
  <a href="docs/ARCHITECTURE.md">Architecture</a> ·
  <a href="docs/BENCHMARKS.md">Benchmarks</a> ·
  <a href="CHANGELOG.md">Changelog</a> ·
  <a href="ROADMAP.md">Roadmap</a> ·
  <a href="docs/SPECIFICATION.md">Implementation Scope</a>
</p>

---

## What the engine provides

| Confusable keys | Character evidence | Batch grouping |
| --- | --- | --- |
| Unicode 16.0 NFD and full default case folding | Codepoint, script, raw mapping target and risk rules | Hash buckets using the same keys as pair comparison |
| Default ignorables and application fullwidth folding | Bidi/control detection and configurable identifier policy | Stable first-seen order; duplicates retained |
| Pure MoonBit, with JS, WASM and native targets | Resolved script sets and six restriction levels | One key computation per input |

Pair comparison and batch grouping use an application key computed in logical character order. The key includes fullwidth folding and repeated mapping. Restriction levels use the §5.2 algorithm with Unicode 16.0 `Identifier_Status=Allowed` checked on the original codepoints. Compare actual results with standard LTR skeletons and shared-script cases. [Scope and comparison cases](docs/REVIEW_EVIDENCE.md)

## Development direction

The account-registration example demonstrates decisions, versioned snapshots, and index migration through the public MoonBit API. The [pinned ICU comparisons](docs/REFERENCE_COMPARISON.md) record exact differences and mechanism coverage. The [roadmap](ROADMAP.md) records the release and integration milestones.

## Run the registration integration

```powershell
moon run cmd/registration
```

Load existing accounts, distinguish duplicate and confusable registration attempts, inspect rejected invisible characters, and rebuild an index after changing policies. The [bilingual integration guide](examples/registration/README.md) documents call sites, expected outcomes, snapshot validation, and production storage responsibilities. No frontend dependencies are required.

## Run the bilingual showcase

[Open the live demo](https://sidney-sunny.github.io/MoonSpoof/). GitHub Actions builds and publishes the current `main` branch to Pages after the engine and frontend checks pass.

```powershell
pnpm --dir playground install --frozen-lockfile
pnpm --dir playground dev
```

Open the URL printed by Vite. Chinese is the default and EN / 中文 switches the interface. The browser loads a MoonBit WebAssembly binary into a worker and keeps inputs on the device. Compare identifiers, inspect character evidence and restriction levels, scan lists, and examine bidi rendering.

```powershell
moon run cmd/main
```

---

## Quickstart

Development, the pinned CI jobs, and the showcase deployment use `moonc 1.0.0-rc3+59b6157b9`. The [toolchain guide](docs/TOOLCHAIN_COMPATIBILITY.md) gives reproduction commands. The library is available as [0.3.1 on Mooncakes](https://mooncakes.io/modules/Sidney-sunny/moonspoof). See the [acceptance evidence](docs/ACCEPTANCE.md#november-acceptance-evidence) and [third-party notices](THIRD_PARTY_NOTICES.md).

### 1. Add Dependency

Add the module with `moon add Sidney-sunny/moonspoof`, then import it in your package's `moon.pkg`:

```moonbit
import {
  "Sidney-sunny/moonspoof" @moonspoof,
}
```

### 2. Basic Confusable Comparison

```moonbit
let authentic = "paypal"
let spoofed = "p\u0430ypal" // Cyrillic Small Letter A (U+0430)

// Check if two identifiers share an identical visual skeleton
let confusable : Bool = @moonspoof.are_confusable(authentic, spoofed)
// confusable == true

// Generate the normalized application skeleton
let sk : String = @moonspoof.skeleton(spoofed)
// sk == "paypal"
```

### 3. Detailed Character Diagnostics & Risk Evaluation

```moonbit
let report = @moonspoof.analyze_identifier("admin\u200B")

// Check overall risk level: Safe, Low, Medium, High, Critical
println(report.risk_level) // Critical

// Inspect triggered security rules
println(report.rules_triggered) // ["RULE_INVISIBLE_OR_FORMAT_CHARACTER"]
```

### 4. High-Throughput Batch Collision Scanning

```moonbit
let registered_users = ["admin", "adm\u0456n", "alice", "bob", "al\u0456ce"]
let collisions = @moonspoof.find_confusable_groups(registered_users)

// Case-insensitive clustering using full default folded keys
let mixed_users = ["PAYPAL", "p\u0430ypal", "Paypal", "stripe"]
let folded_collisions = @moonspoof.find_confusable_groups_ignore_case(mixed_users)

// Each group aggregates conflicting homoglyphic accounts
for group in collisions {
  println("Skeleton: \{group.skeleton}, Members: \{group.members}")
}
```

### 5. Identifier Profiles & Case-Insensitive Matching

```moonbit
// Case-insensitive matching using the folded application key
let is_conf = @moonspoof.are_confusable_ignore_case("PAYPAL", "P\u0430yPal") // true

// Custom identifier policy validation
let check = @moonspoof.validate_identifier("p\u0430ypal") // Err("Identifier contains disallowed mixed scripts")
let allowed = @moonspoof.is_allowed_identifier("valid_user") // true

// Restriction level querying (UTS #39 Section 5)
let level = @moonspoof.get_restriction_level("p\u0430ypal") // MinimallyRestrictive
```

---

## Security boundary

`get_restriction_level` uses all six levels of UTS #39 §5.2 with the Unicode 16.0 literal `Identifier_Status=Allowed` profile and augmented `Script_Extensions`. The same resolved sets drive mixed-script diagnostics and the default mixed-script policy. See the [API and compatibility notes](docs/UNICODE_PROPERTIES.md). The configurable identifier policy, literal status filter, and [decimal-system checks](docs/NUMBER_SYSTEMS.md) can be combined with application syntax rules.

Sensitive and folded keys are separate policies: `I` / `l` can match in the sensitive mode while differing in folded mode. Stored keys should carry a library/data version and be recomputed after changing versions. [API contracts](docs/API_SPECIFICATION.md) describe the corrected behavior.

---

## Documentation & Architecture Guides

| Topic | Reference |
| :--- | :--- |
| Chinese Documentation / 中文说明书 | [README_zh.md](docs/README_zh.md) |
| System Architecture & Pipeline | [ARCHITECTURE.md](docs/ARCHITECTURE.md) / [中文版](docs/ARCHITECTURE_zh.md) |
| API Contracts & Data Types | [API_SPECIFICATION.md](docs/API_SPECIFICATION.md) / [中文版](docs/API_SPECIFICATION_zh.md) |
| Performance & Benchmarks | [BENCHMARKS.md](docs/BENCHMARKS.md) / [中文版](docs/BENCHMARKS_zh.md) |
| Decimal Number System APIs | [NUMBER_SYSTEMS.md](docs/NUMBER_SYSTEMS.md) / [中文版](docs/NUMBER_SYSTEMS_zh.md) |
| Unicode Script Property APIs | [UNICODE_PROPERTIES.md](docs/UNICODE_PROPERTIES.md) / [中文版](docs/UNICODE_PROPERTIES_zh.md) |
| ICU Reference and Coverage | [REFERENCE_COMPARISON.md](docs/REFERENCE_COMPARISON.md) / [中文版](docs/REFERENCE_COMPARISON_zh.md) |
| Unicode Security Scope | [SPECIFICATION.md](docs/SPECIFICATION.md) / [中文版](docs/SPECIFICATION_zh.md) |
| Release History | [CHANGELOG.md](CHANGELOG.md) / [中文版](docs/CHANGELOG_zh.md) |
| Development Roadmap | [ROADMAP.md](ROADMAP.md) / [中文版](docs/ROADMAP_zh.md) |
| Account Registration Integration | [Example](examples/registration/README.md) / [中文版](examples/registration/README_zh.md) |
| Brand Identity & Visual System | [BRANDING.md](docs/BRANDING.md) / [中文版](docs/BRANDING_zh.md) |

---

<details>
<summary><strong>Building and Testing from Source</strong></summary>

Requires MoonBit `1.0.0-rc3` for the current source builds. Set `MOONBIT_INSTALL_VERSION` to the output of `python tools/verify-toolchain.py --installer-version` before running the official installer, then run `python tools/verify-toolchain.py` to check the installed revision. Use the pinned compiler for regeneration and formatting. [Installation instructions](https://www.moonbitlang.com/download/) · [Toolchain guide](docs/TOOLCHAIN_COMPATIBILITY.md)

The library and both CLI examples are tested on WASM, JavaScript (Node.js 22.22.1), and native. The showcase build packages the WebAssembly binary with pnpm 11.14.0 and the committed dependency lockfile. CI checks all three targets on Ubuntu with the pinned compiler and official `latest`. Pages and Copilot use the pin.

```powershell
# Check project compilation
moon version --all
moon check
moon build

# Execute unit and property tests
moon test
moon test --target js
moon test --target native

# Run CLI demonstration
moon run cmd/main
moon run cmd/registration

# Regenerate Unicode tables and test both browser engines
python tools/data-generator/generate.py
moon info
moon fmt
Push-Location playground
try {
  pnpm install --frozen-lockfile
  pnpm run check
  pnpm run verify:unicode
} finally {
  Pop-Location
}
```

Unicode tables are generated from nine checksum-recorded sources. The Node checks rebuild the engines before running the browser tests and official Unicode checks. The library has no third-party runtime dependencies.

</details>

---

## License

Licensed under the [Apache License, Version 2.0](./LICENSE).
