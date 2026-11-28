# MoonSpoof 0.3.0 scope and comparison cases

[Chinese](REVIEW_EVIDENCE_zh.md)

MoonSpoof screens account and package identifiers for Unicode confusion. Its MoonBit engine returns application keys, collision groups, restriction levels, and character evidence. The comparisons use Unicode 16.0, UTS #39 revision 30, and ICU4J 76.1. [Published package](https://mooncakes.io/modules/Sidney-sunny/moonspoof)

| Feature | Output and scope |
| --- | --- |
| Application key | `skeleton` computes a key in logical character order for pair comparison and batch grouping. It uses Unicode NFD, default-ignorable removal, confusable mappings, width folding, and repeated mapping until stable. The standard §4 `skeleton` uses LTR `bidiSkeleton`, including reordering and mirroring. |
| Script and restriction level | `resolve_script_set` intersects the augmented `Script_Extensions` sets described by §5.1. `get_restriction_level` uses the six-level §5.2 process with a fixed literal `Identifier_Status=Allowed` profile. The caller supplies identifier syntax. |
| Bidi diagnostics | Reports bidi controls and codepoints in logical order, and shows the browser's rendering. The preview and application key are separate outputs. |

## Bidirectional text

Each `\uXXXX` represents a codepoint so that ordering and mirroring are visible. The standard column reports ICU4J `getBidiSkeleton(LEFT_TO_RIGHT, …)`. The first two inputs form the example pair in UTS #39 §4. [UTS #39 §4](https://www.unicode.org/reports/tr39/tr39-30.html#Confusable_Detection)

| Input in logical order | MoonSpoof application key | Standard LTR skeleton |
| --- | --- | --- |
| `A1<\u05E9\u05C2` | `Al<\u05E9\u0307` | `Al<\u05E9\u0307` |
| `\u0391\u05E9\u05BA>1` | `A\u05E9\u0307>l` | `Al<\u05E9\u0307` |
| `abc\u202E.txt` | `abc.txt` | `abctxt.` |

The first two inputs produce equal standard LTR skeletons and different application keys, so `are_confusable` returns `false`. For the third input, the application key drops U+202E and preserves the logical order of the remaining characters. Diagnostics still report `RULE_BIDI_OVERRIDE_CHARACTER`. The browser handles display order.

## Shared scripts and identifier profile

U+30FC has `Script=Common` and `Script_Extensions={Hiragana, Katakana}`. Augmentation adds `Jpan`. The table compares the published 0.3.0 API with the result derived from §5.1 and §5.2 under the same literal Allowed profile. [UTS #39 §5](https://www.unicode.org/reports/tr39/tr39-30.html#Detection_Mechanisms)

| Input | Resolved script set | MoonSpoof and standard result with the same profile |
| --- | --- | --- |
| `aー` | Empty | Mixed script. Latin and Jpan cover the input, yielding `HighlyRestrictive`. |
| `あー` | `{Hiragana, Jpan}` | Nonempty intersection, yielding `SingleScript`. |
| `中文ㄅ` | `{Hanb}` | Han and Bopomofo share Hanb, yielding `SingleScript`. |

The literal profile distinguishes the canonically equivalent `U+01EE` and `U+01B7 U+030C`, which have equal application keys. U+01EE is Allowed and U+01B7 is Restricted. The restriction levels are `SingleScript` and `Unrestricted`, respectively. With the canonical-equivalence check in §3.1, the Allowed precomposed form satisfies that check for both spellings. [UTS #39 §3.1](https://www.unicode.org/reports/tr39/tr39-30.html#General_Security_Profile)

## Reproduce

```powershell
moon run cmd/main --target wasm
python tools/verify-registry-consumer.py --version 0.3.0
pnpm --dir playground run verify:icu
```

The first command runs the source example. The second installs the public package into a clean consumer and checks its keys, script sets, and restriction levels. The third uses checksum-pinned ICU to verify the §4 sample and the documented differences. [ICU comparisons](REFERENCE_COMPARISON.md)
