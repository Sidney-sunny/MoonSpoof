# MoonSpoof

<p align="left">
  <a href="https://mooncakes.io/modules/Sidney-sunny/moonspoof"><img alt="Mooncakes" src="https://img.shields.io/badge/mooncakes.io-Sidney--sunny%2Fmoonspoof-ff813f?style=flat-square" /></a>
  <a href="https://github.com/Sidney-sunny/MoonSpoof"><img alt="GitHub" src="https://img.shields.io/badge/GitHub-Sidney--sunny%2FMoonSpoof-181717?style=flat-square&logo=github" /></a>
  <img alt="Version 0.3.0" src="https://img.shields.io/badge/Version-0.3.0-334155?style=flat-square" />
</p>

Unicode identifier screening for MoonBit, with application confusable keys in logical order, script restriction levels, and character evidence.

## Key Features

- Unicode 16.0 NFD, full default folding, default-ignorable removal and stable confusable keys.
- Complete Unicode Script/Script_Extensions properties, resolved script sets, and all six UTS #39 restriction levels with the literal Allowed profile.
- Optional literal Identifier_Status filtering with typed codepoint/index evidence, separate from existing profile defaults and application syntax.
- Opt-in decimal-system mixing detection with scalar conflict evidence.
- Detection of invisible zero-width formatting characters and bidirectional control codes.
- Stable hash-indexed batch collision grouping using the same keys as pair matching.

Application keys include fullwidth folding and repeated mapping. Restriction levels use the §5.2 algorithm with the literal Unicode 16.0 Allowed profile. See the [implementation scope](docs/SPECIFICATION.md).

## Usage

Install with `moon add Sidney-sunny/moonspoof` and import `"Sidney-sunny/moonspoof" @moonspoof` in your package. Source development uses the compiler pinned in `.moon-version` (0.10.20). See the [toolchain compatibility record](docs/TOOLCHAIN_COMPATIBILITY.md) and [third-party notices](THIRD_PARTY_NOTICES.md) when building or redistributing generated data or engine artifacts.

```moonbit nocheck
///|
let authentic = "paypal"

///|
let candidate = "p\u0430ypal" // Cyrillic Small Letter A

///|
let is_confusable = @moonspoof.are_confusable(authentic, candidate)

///|
let skeleton = @moonspoof.skeleton(candidate)

///|
let report = @moonspoof.analyze_identifier(candidate)
```

Default profiles do not enforce Identifier_Status or decimal mixing checks, and bidi skeleton reordering is not implemented. See the [complete script API contracts](docs/UNICODE_PROPERTIES.md). Fullwidth folding and key stabilization are application extensions.

[Chinese](docs/README_zh.md)

For complete documentation, see the [Documentation](./docs/README_zh.md) and [API Specification](./docs/API_SPECIFICATION.md).
