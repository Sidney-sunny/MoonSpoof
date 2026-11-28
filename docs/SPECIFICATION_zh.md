# Unicode 安全实现范围

[English](SPECIFICATION.md)

MoonSpoof 使用固定的 Unicode 16.0.0 数据计算应用混淆键、字系限制等级和字符诊断。[对照用例](REVIEW_EVIDENCE_zh.md)并排列出双向文本与共享字系的程序输出和 UTS #39 结果。

## 数据与复现

参考 [UTS #39 修订版 30](https://www.unicode.org/reports/tr39/tr39-30.html)。`tools/data-generator/sources.json` 保存九个官方数据文件的 URL 与 SHA-256：confusables、Scripts、UnicodeData、CaseFolding、DerivedCoreProperties、NormalizationTest、ScriptExtensions、PropertyValueAliases、IdentifierStatus。运行 `python tools/data-generator/generate.py`，随后执行 `moon info`、`moon fmt` 与 `pnpm --dir playground run verify:unicode`。

| 机制 | 已实现 | 边界 |
| --- | --- | --- |
| NFD | 递归规范分解、Hangul 算法分解、稳定组合类排序 | 不提供 NFKC/NFKD |
| 混淆键 | NFD、移除默认忽略字符、映射、NFD，重复至稳定 | 应用键，未实现完整 bidiSkeleton |
| 忽略大小写键 | 完整默认 C/F 折叠，再生成骨架，重复至稳定 | 不使用 Turkic T 或地区大小写规则；是独立等价策略 |
| 字系信息 | 完整 Script/Script_Extensions 查询，使用规范长名称 | MoonBit `Script` 枚举字段仍使用兼容分类 |
| 解析字系集合 | UTS #39 第 5.1 节增广集合求交，CJK 书写系统 | All 与空交集不同；不是标识符策略 |
| 限制等级 | 按 UTS #39 第 5.2 节评估，使用 Unicode 原始 Allowed 配置 | 应用定义标识符语法和策略例外 |
| 自定义标识符策略 | 检查空值、长度、控制字符、默认忽略字符，可禁用混合字系 | 标识符语法由应用校验 |
| 可选标识符状态 | 原始 Allowed/Restricted 属性过滤，提供类型化标量证据 | 不提供规范等价闭包、Identifier_Type 原因或语法验证 |
| 十进制混用 | 完整 Nd 零字符代表、去重系统检测及类型化冲突证据 | 原始输入的可选检查；忽略非十进制数字字符 |
| 诊断 | 码点、原始映射目标、字系、规则、风险 | 单字符原始目标不一定等于最终归一化键 |
| 双向文本 | 控制字符及覆盖符检测 | 无 UBA 重排和双向骨架；演示使用浏览器排版 |
| 批量扫描 | 与双字符串比较使用同一键进行哈希分组 | 重复的相同输入也计为冲突 |

## 应用扩展与兼容性

全角 ASCII U+FF01–U+FF5E 与 U+3000 转为 ASCII。重复归一化与映射至稳定，处理目标经分解后再次落入映射表的情况，包括 Hangul。这两项是应用扩展。持久化键应同时记录库版本与 Unicode 数据版本。

`are_confusable_ignore_case(a,b)` 现在仅比较折叠键，不再与大小写敏感结果做 OR。例如 `I` 与 `l` 的大小写敏感键相同，但折叠键不同。双字符串比较与批量分组使用相同的等价关系。

## 限制等级

分类器先检查原始 `Identifier_Status=Allowed`，再按 [UTS #39 修订版 30 §5.2](https://www.unicode.org/reports/tr39/tr39-30.html#Restriction_Level_Detection) 分类。单一字系由增广后的 `Script_Extensions` 集合求交判定。混合输入先排除包含 Latin 的集合，再检查中日韩书写系统和 [UAX #31 推荐字系](https://www.unicode.org/reports/tr31/tr31-41.html#Table_Recommended_Scripts)。

| 等级 | 条件 |
| --- | --- |
| AsciiOnly | 字符均为 Allowed 且在 ASCII 范围内，包含空串 |
| SingleScript | 非 ASCII 输入且解析集合非空，包含 All |
| HighlyRestrictive | 可由 Latin 与 Jpan、Hanb 或 Kore 中之一覆盖 |
| ModeratelyRestrictive | 可由 Latin 与另一个推荐字系覆盖，排除希腊与西里尔字系 |
| MinimallyRestrictive | Allowed 配置内的其余混合字系组合 |
| Unrestricted | 至少一个字符不在 Allowed 配置内 |

`is_single_script` 和 `is_mixed_script` 只看解析集合。`validate_identifier` 应用自定义策略，拒绝空串，默认也拒绝增广集合交集为空的输入。公开 MoonBit `ScriptAnalysis.primary_script` 和 `scripts` 字段使用兼容枚举。看板字符证据显示完整 Script 属性的规范长名称。

## 风险规则

| 规则 | 触发条件 |
| --- | --- |
| RULE_INVISIBLE_OR_FORMAT_CHARACTER | 默认忽略码点 |
| RULE_CONTROL_CHARACTER | C0 U+0000–001F 或 C1 U+007F–009F |
| RULE_BIDI_CONTROL_CHARACTER | 受支持的双向控制字符 |
| RULE_BIDI_OVERRIDE_CHARACTER | LRO 或 RLO |
| RULE_BIDI_FILE_EXTENSION_SPOOF | LRO/RLO 加任意点号；启发式，不解析扩展名 |
| RULE_MIXED_SCRIPT_IDENTIFIER | 解析字系集合交集为空 |
| RULE_MIXED_SCRIPT_CONFUSABLE_TRIAD | 混合输入包含 Latin、Cyrillic、Greek 中任意两个 |
| RULE_CROSS_SCRIPT_CONFUSABLE_GLYPH | 原始映射目标使用不同的 Script 属性，排除 Common/Inherited/Unknown |

控制字符、默认忽略字符、双向控制符触发 Critical。跨字系映射或三字系规则伴随混合字系触发 High。单独跨字系映射或不在允许集合中的混合字系触发 Medium。其余骨架改变触发 Low，否则 Safe。HighlyRestrictive 的 CJK 组合不会仅因混合字系而升为 Medium。

状态检查按原始码点进行，未纳入规范等价闭包。双向文本证据包括控制字符检测和字符逻辑顺序。[十进制混用检查](NUMBER_SYSTEMS_zh.md)按需启用。低层 `get_general_category` 使用兼容用的粗略分类。

## 验证证据

[固定 ICU 对照与覆盖矩阵](REFERENCE_COMPARISON_zh.md)覆盖 44 组语料、220 项字符串或数字精确断言、540 项抽样属性断言，以及 132 项原始比较中的 13 项精确复核差异。

属性验证器独立展开经过校验的官方文件，对全部 1,114,112 个码点检查 Script、Script_Extensions、原始 Identifier_Status 属性及十进制零字符代表（4,456,448 项断言）；解析集合回归另行覆盖标准中的 CJK 书写系统增广与共享字符约束。

归一化向量直接从已通过校验值检查的官方 `NormalizationTest.txt` 解析；派生 JSON 缓存无法减少实际检查的测试集。空输入、行格式错误和无效标量值会导致验证失败。

验证器检查 19,965 条官方 NFD 向量（99,825 个断言）、6,355 条混淆映射与参考流水线的对应、1,557 条 C/F 大小写映射以及 7,561 个源码点的键稳定性。参考流水线在官方 NFD 验证后复用该 NFD 实现。这些证据不等于完整 UTS #39 合规，也不证明所有字符串性质。单元测试另外覆盖 JSON 控制字符、补充平面长度、分组顺序、CJK 限制等级与工作线程故障。
