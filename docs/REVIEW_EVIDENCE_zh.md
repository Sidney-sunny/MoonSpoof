# MoonSpoof 0.3.0 实现范围与对照用例

[English](REVIEW_EVIDENCE.md)

MoonSpoof 为账号和包名提供 Unicode 混淆筛查。纯 MoonBit 核心输出应用混淆键、冲突分组、限制等级和字符证据。当前对照使用 Unicode 16.0、UTS #39 修订版 30 和 ICU4J 76.1。[公开发布包](https://mooncakes.io/modules/Sidney-sunny/moonspoof)

| 交付项 | 输出与适用范围 |
| --- | --- |
| 应用混淆键 | `skeleton` 按逻辑顺序计算，用于双字符串比较与批量冲突分组。它复用 Unicode 规范分解、默认忽略字符数据和混淆映射，并增加全角折叠与重复映射至稳定。UTS #39 §4 的标准 `skeleton` 则取 LTR `bidiSkeleton`，包含重排与镜像。 |
| 字系和限制等级 | `resolve_script_set` 按 §5.1 对增广的 `Script_Extensions` 求交。`get_restriction_level` 按 §5.2 的流程，以原始码点 `Identifier_Status=Allowed` 为固定配置，返回六档等级。标识符语法由调用方负责，当前配置按原始码点判定。 |
| 双向文本诊断 | 标出双向控制字符，提供逻辑顺序的码点证据与浏览器排版预览。浏览器预览与应用键各有独立输出。 |

## 双向文本

表中 `\uXXXX` 表示一个 Unicode 码点，方便核对控制字符、重排和镜像。标准列使用 ICU4J `getBidiSkeleton(LEFT_TO_RIGHT, …)` 实测。其中前两项是 UTS #39 §4 给出的同一组例子。 [UTS #39 §4](https://www.unicode.org/reports/tr39/tr39-30.html#Confusable_Detection)

| 输入（逻辑顺序） | MoonSpoof 应用键 | 标准 LTR 骨架 |
| --- | --- | --- |
| `A1<\u05E9\u05C2` | `Al<\u05E9\u0307` | `Al<\u05E9\u0307` |
| `\u0391\u05E9\u05BA>1` | `A\u05E9\u0307>l` | `Al<\u05E9\u0307` |
| `abc\u202E.txt` | `abc.txt` | `abctxt.` |

前两条文本的标准 LTR 骨架相同，应用键不同，`are_confusable` 因此返回 `false`。第三条的应用键过滤 U+202E，并保留余下字符的逻辑顺序。诊断仍报告 `RULE_BIDI_OVERRIDE_CHARACTER`。浏览器中的显示顺序由浏览器排版处理。

## 共享字系与配置边界

U+30FC 的 `Script` 是 `Common`，`Script_Extensions` 是 `{Hiragana, Katakana}`，增广集合还含 `Jpan`。下面的限制等级来自公开 `0.3.0` API，标准列按同一组原始 Allowed 字符和 §5.1、§5.2 推导。 [UTS #39 §5](https://www.unicode.org/reports/tr39/tr39-30.html#Detection_Mechanisms)

| 输入 | 解析字系集合 | MoonSpoof 与同配置下的标准结果 |
| --- | --- | --- |
| `aー` | 空集 | 混合字系。Latin 与 Jpan 可覆盖，`HighlyRestrictive`。 |
| `あー` | `{Hiragana, Jpan}` | 单一字系。交集非空，`SingleScript`。 |
| `中文ㄅ` | `{Hanb}` | 汉字与注音共享 Hanb，`SingleScript`。 |

配置差异也可实测。`U+01EE` 与 `U+01B7 U+030C` 规范等价，应用键相同。原始码点配置中 U+01EE 为 Allowed，U+01B7 为 Restricted，所以限制等级分别是 `SingleScript` 与 `Unrestricted`。采用 §3.1 的规范等价检查时，两种写法都可由 Allowed 的预组合形式通过这一项检查。 [UTS #39 §3.1](https://www.unicode.org/reports/tr39/tr39-30.html#General_Security_Profile)

## 复现

```powershell
moon run cmd/main --target wasm
python tools/verify-registry-consumer.py --version 0.3.0
pnpm --dir playground run verify:icu
```

第一条运行源码示例。第二条在独立项目安装公开包，验证应用键、字系交集与限制等级。第三条使用校验值固定的 ICU，核对标准 §4 示例和明确列出的差异。 [ICU 对照](REFERENCE_COMPARISON_zh.md)
