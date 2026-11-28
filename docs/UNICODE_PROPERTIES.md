# Complete Unicode script properties

[Chinese](UNICODE_PROPERTIES_zh.md)

These APIs expose the Unicode 16.0.0 properties used for mixed-script detection and restriction levels.

## Property lookups

```moonbit
@moonspoof.get_unicode_script(0x0905) // "Devanagari"
@moonspoof.get_script_extensions(0x30FC) // ["Hiragana", "Katakana"]
```

`get_unicode_script(Int) -> String` returns the canonical long Script property name. The generated table covers every explicitly assigned range; omitted codepoints return `"Unknown"`, including unassigned, surrogate, private-use, and invalid inputs outside 0..0x10FFFF. All 170 explicitly assigned script values are represented without expanding the legacy enum.

`get_script_extensions(Int) -> Array[String]` returns canonical long names in lexical order, resolving aliases from the pinned PropertyValueAliases file. Missing entries inherit the single Script value, as defined by [UAX #24 revision 37](https://www.unicode.org/reports/tr24/tr24-37.html). Each call returns a fresh array.

## Resolved script sets

```moonbit
@moonspoof.resolve_script_set("ねガ") // Scripts(["Jpan"])
@moonspoof.resolve_script_set("中文가") // Scripts(["Kore"])
@moonspoof.is_mixed_script_resolved("aー") // true
```

`resolve_script_set(String) -> ScriptSet` implements the augmented-set intersection in [UTS #39 revision 30, section 5.1](https://www.unicode.org/reports/tr39/tr39-30.html#Mixed_Script_Detection). The returned type has two variants:

| Variant | Meaning |
| --- | --- |
| `All` | No character constrains the script; includes empty strings and only Common/Inherited characters without specific extension sets |
| `Scripts(names)` | Intersection of the characters' augmented script sets, in lexical order; an empty array means mixed-script |

The augmentation retains canonical long names and adds the writing-system identifiers `Hanb`, `Jpan`, and `Kore`. Han adds all three; Hiragana/Katakana add Jpan; Hangul adds Kore; Bopomofo adds Hanb. A set containing Common or Inherited imposes no constraint. Unknown remains an explicit property value and is not treated as All.

`is_mixed_script_resolved(String) -> Bool` is true only for `Scripts([])`. For example, `ねガ` resolves to Jpan, while `aー` has an empty intersection because the prolonged-sound mark has a specific Hiragana/Katakana extension set.

## Compatibility and limits

`is_mixed_script` and `is_mixed_script_resolved` use the same intersection, and `is_single_script` reports whether the intersection is nonempty or All. For example, `aー` is mixed and `ねガ` resolves to one Japanese writing system. The MoonBit `Script` enum and the typed primary script and script list remain compatibility fields.

The classification API adds `RestrictionLevel::AsciiOnly` and can change results from 0.2.0. Update exhaustive matches and revalidate identifiers if your application disallows mixed scripts. For strict registry snapshots, increment your application policy version and rebuild from the original names to surface any newly rejected entries. [Restriction rules](SPECIFICATION.md#restriction-levels)

Resolved sets alone do not validate identifier syntax, restrict Identifier_Status, detect mixed-number systems, establish a restriction level, or prove an identifier safe. Unassigned characters can have the singleton set Unknown. Empty strings resolve to All but still fail ordinary identifier validation. No input normalization or bidi reordering is applied by these property APIs.

## Optional Identifier_Status filter

`get_identifier_status(Int) -> IdentifierStatus` returns `Allowed` or `Restricted` directly from the official property. Missing and invalid codepoints are Restricted. `validate_identifier_status(String) -> Result[Unit, IdentifierStatusError]` rejects empty input (`Empty`) or the first Restricted character (`RestrictedCharacter(issue)`). An issue contains `codepoint_index` (zero-based Unicode scalar index), `codepoint`, and `codepoint_hex`.

This opt-in filter checks raw codepoints and reports the first restricted character. Applications can compose it with `validate_identifier`, syntax checks, and collision checks. Allowed punctuation and digit-only strings can pass the filter.

The filter does not implement canonical-equivalence closure required by the general security profile. For example, U+01EE passes the literal property, while its canonical decomposition U+01B7 U+030C fails. This behavior is explicit and tested; it must not be advertised as complete UTS #39 General Security Profile validation. [Status regressions](../moonspoof_status_test.mbt) cover the distinction.

The [registration example](../examples/registration/README.md) shows an application opting in through its syntax callback and a new application policy version. Existing accounts rejected by the new filter require review during rebuilding; they are not silently deleted.

## Verification

Run `pnpm --dir playground run verify:unicode` after regeneration. The verifier reads checksum-verified official files independently, expands the full 0..0x10FFFF code space, and compares Script, Script_Extensions, the literal Identifier_Status property, and [decimal zero representatives](NUMBER_SYSTEMS.md): 1,114,112 codepoints and 4,456,448 property assertions. This includes default values and surrogate codepoints and supplements the existing normalization/mapping checks.

[Public regression tests](../moonspoof_scripts_test.mbt) cover all six levels, Japanese, Korean, Han/Bopomofo, Devanagari, Thai, shared/inherited characters, and Unknown. The standalone JavaScript ABI exposes `spoof_unicode_script(cp)`, `spoof_script_extensions(cp)` (JSON array), and `spoof_identifier_status_allowed(cp)` (boolean) for reference verification.
