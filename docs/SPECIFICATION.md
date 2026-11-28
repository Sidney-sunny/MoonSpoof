# Unicode security implementation scope

[Chinese](SPECIFICATION_zh.md)

MoonSpoof uses Unicode 16.0.0 data to compute application confusable keys, script restriction levels, and character diagnostics. The [comparison cases](REVIEW_EVIDENCE.md) show the outputs alongside the UTS #39 results for bidirectional text and shared scripts.

## Data and reproducibility

The reference is [UTS #39 revision 30](https://www.unicode.org/reports/tr39/tr39-30.html). `tools/data-generator/sources.json` records official URLs and SHA-256 hashes for nine files: confusables, Scripts, UnicodeData, CaseFolding, DerivedCoreProperties, NormalizationTest, ScriptExtensions, PropertyValueAliases, and IdentifierStatus. Regenerate with `python tools/data-generator/generate.py`, then run `moon info`, `moon fmt`, and `pnpm --dir playground run verify:unicode`.

| Mechanism | Implemented behavior | Boundary |
| --- | --- | --- |
| NFD | Recursive canonical decomposition, algorithmic Hangul, stable combining-class ordering | NFKC and NFKD are not provided |
| Confusable key | NFD, remove Default_Ignorable_Code_Point, map, NFD; repeat to stability | Application key, not the full bidiSkeleton procedure |
| Case-insensitive key | Full default C/F case folding, then skeleton; repeat to stability | No Turkic T or locale-specific casing; a separate equivalence policy |
| Script reporting | Full Script and Script_Extensions lookups, canonical long names | MoonBit `Script` enum fields retain the compatibility categories |
| Resolved script sets | UTS #39 section 5.1 augmented-set intersection, CJK writing systems | All differs from an empty intersection; not an identifier policy |
| Restriction levels | UTS #39 section 5.2, with the literal Unicode Allowed profile | Applications supply identifier syntax and any policy exceptions |
| Custom identifier policy | Empty/length/control/ignorable checks and optional rejection of mixed resolved scripts | Identifier syntax remains application-owned |
| Optional identifier status | Literal Allowed/Restricted property filter with typed scalar evidence | No canonical-equivalence closure, Identifier_Type reasons, or syntax validation |
| Decimal mixing | Complete Nd zero representatives, unique-system detection and typed conflict evidence | Opt-in raw-input check; non-decimal numeric characters are ignored |
| Diagnostics | Codepoints, raw mapping targets, scripts, triggered rules, risk | A raw character target need not equal the final normalized key |
| Bidi | Detect Unicode bidi controls and overrides | No UBA reordering or bidi skeleton; demo uses browser rendering |
| Batch | Hash groups by the same key used in pair comparison | Duplicate identical entries also form collisions |

## Application extensions and compatibility

Fullwidth ASCII U+FF01–U+FF5E and U+3000 are folded to their ASCII counterparts. Repeating normalization/mapping until stability handles targets that normalize into another mapped codepoint, including Hangul. Both are explicit application extensions; stored keys should be versioned with the library and Unicode data version.

`are_confusable_ignore_case(a,b)` now means only equality of folded keys. It no longer ORs this result with case-sensitive equality. For example, `I` and `l` collide under the case-sensitive key but differ under the folded key. Pair comparison and batch grouping therefore use the same equivalence relation.

## Restriction levels

The classifier checks the literal `Identifier_Status=Allowed` profile first, then follows [UTS #39 revision 30 §5.2](https://www.unicode.org/reports/tr39/tr39-30.html#Restriction_Level_Detection). The augmented `Script_Extensions` intersection determines single-script inputs. For mixed strings, sets containing Latin are excluded before testing the CJK writing systems and the [recommended scripts in UAX #31](https://www.unicode.org/reports/tr31/tr31-41.html#Table_Recommended_Scripts).

| Level | Condition |
| --- | --- |
| AsciiOnly | Allowed characters in ASCII, including the empty string |
| SingleScript | Non-ASCII input with a nonempty resolved script set, including All |
| HighlyRestrictive | Covered by Latin with Jpan, Hanb, or Kore |
| ModeratelyRestrictive | Covered by Latin with another recommended script other than Greek or Cyrillic |
| MinimallyRestrictive | Other combinations within the Allowed profile |
| Unrestricted | At least one character outside the Allowed profile |

`is_single_script` and `is_mixed_script` describe the resolved set independently of the status profile. `validate_identifier` applies the application's custom policy, including rejection of empty input and, by default, an empty resolved intersection. The public MoonBit `ScriptAnalysis.primary_script` and `scripts` fields still use the compatibility enum. Browser character evidence uses canonical long Script names.

## Risk rules

| Rule | Trigger |
| --- | --- |
| RULE_INVISIBLE_OR_FORMAT_CHARACTER | Default_Ignorable_Code_Point |
| RULE_CONTROL_CHARACTER | C0 U+0000–001F or C1 U+007F–009F |
| RULE_BIDI_CONTROL_CHARACTER | A supported bidi control |
| RULE_BIDI_OVERRIDE_CHARACTER | LRO or RLO |
| RULE_BIDI_FILE_EXTENSION_SPOOF | LRO/RLO and any dot; heuristic, no extension parser |
| RULE_MIXED_SCRIPT_IDENTIFIER | Empty resolved script intersection |
| RULE_MIXED_SCRIPT_CONFUSABLE_TRIAD | Mixed identifier containing any pair among Latin, Cyrillic, and Greek |
| RULE_CROSS_SCRIPT_CONFUSABLE_GLYPH | A raw mapped target uses a different Script property, excluding Common/Inherited/Unknown |

Controls, ignorables, and bidi controls yield Critical. A cross-script mapping or triad combined with mixed scripts yields High. A cross-script mapping alone or an unexpected mixed set yields Medium. Remaining changed keys yield Low; otherwise Safe. A HighlyRestrictive CJK mix is not escalated to Medium solely for mixing.

The literal status checks omit canonical-equivalence closure. Bidi evidence covers control detection and logical character order. [Decimal mixing checks](NUMBER_SYSTEMS.md) are opt-in. The low-level `get_general_category` helper uses coarse compatibility categories.

## Verification evidence

The [pinned ICU comparison and coverage matrix](REFERENCE_COMPARISON.md) cover 44 cases, 220 exact string or numeric assertions, 540 sampled property assertions, and 132 raw comparisons with 13 exact reviewed differences.

The property verifier independently expands checksum-verified official files across all 1,114,112 codepoints and checks Script, Script_Extensions, the literal Identifier_Status property, and decimal zero representatives (4,456,448 assertions). Resolved-set regressions additionally cover the standard's CJK writing-system augmentation and shared-character constraints.


Normalization vectors are parsed directly from the checksum-verified official `NormalizationTest.txt`; a derived JSON cache cannot reduce the checked suite. Empty input, malformed rows, and invalid scalar values fail verification.

The verifier checks 19,965 official NFD vectors (99,825 assertions), all 6,355 confusable source rows against a reference pipeline, 1,557 C/F case-fold mappings, and key stability for 7,561 source codepoints. The reference pipeline reuses the NFD implementation after official NFD verification. This evidence does not establish full UTS #39 conformance or prove every possible string property. Unit tests additionally cover JSON controls, astral lengths, ordering, CJK restrictions, and worker lifecycle failures.
