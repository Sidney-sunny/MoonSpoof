<p align="center"><img src="assets/banner.png" alt="MoonSpoof" width="960" /></p>

<p align="center"><a href="https://mooncakes.io/modules/Sidney-sunny/moonspoof"><img alt="Mooncakes" src="https://img.shields.io/badge/mooncakes.io-Sidney--sunny%2Fmoonspoof-ff813f?style=flat-square" /></a>
  <a href="https://github.com/Sidney-sunny/MoonSpoof"><img alt="GitHub" src="https://img.shields.io/badge/GitHub-Sidney--sunny%2FMoonSpoof-181717?style=flat-square&logo=github" /></a>
  <img alt="Version 0.3.1" src="https://img.shields.io/badge/Version-0.3.1-334155?style=flat-square" />
  <img alt="Unicode 16.0" src="https://img.shields.io/badge/Unicode-16.0.0-334155?style=flat-square" /> <img alt="Apache 2.0" src="https://img.shields.io/badge/License-Apache_2.0-334155?style=flat-square" /></p>

<p align="center">为 MoonBit 提供 Unicode 混淆键、字符证据与批量冲突检测。</p>

<p align="center"><a href="../README.md">English</a> · <a href="API_SPECIFICATION_zh.md">API 规范</a> · <a href="ARCHITECTURE_zh.md">架构</a> · <a href="SPECIFICATION_zh.md">实现范围</a> · <a href="CHANGELOG_zh.md">更新日志</a> · <a href="ROADMAP_zh.md">路线图</a></p>

## 引擎能力

源码开发、固定版本 CI 和演示站部署使用 `moonc 1.0.0-rc3+59b6157b9`。库已发布为 [Mooncakes 0.3.1](https://mooncakes.io/modules/Sidney-sunny/moonspoof)。[工具链指南](TOOLCHAIN_COMPATIBILITY_zh.md)提供复现步骤，另见[验收证据](ACCEPTANCE_zh.md#十一月验收证据)与[第三方声明](THIRD_PARTY_NOTICES_zh.md)。

| 混淆键 | 字符证据 | 批量分组 |
| --- | --- | --- |
| Unicode 16.0 NFD 与完整默认大小写折叠 | 码点、字系、原始映射目标、风险规则 | 与双字符串比较使用同一键的哈希桶 |
| 默认忽略字符与应用全角折叠 | 双向/控制字符检测与自定义标识符策略 | 保持首次出现顺序，保留重复输入 |
| 纯 MoonBit，支持 JS、WASM、native | 解析字系集合与六档限制等级 | 每条输入计算一次应用键 |

双字符串比较和批量分组使用按逻辑顺序计算的应用混淆键，包含全角折叠与重复映射。限制等级按 §5.2 流程，使用 Unicode 16.0 的原始码点 `Identifier_Status=Allowed` 配置。可以对照实际输出、标准 LTR 骨架与共享字系实例。[实现范围与对照用例](REVIEW_EVIDENCE_zh.md)

## 开发方向

账号注册示例通过 MoonBit 公开 API 展示注册决策、版本化快照和索引迁移。[固定 ICU 对照](REFERENCE_COMPARISON_zh.md)记录精确差异及机制覆盖。[路线图](ROADMAP_zh.md)记录发布与接入里程碑。

## 运行注册接入

```powershell
moon run cmd/registration
```

加载已有账号，区分重复和混淆注册，查看不可见字符拒绝原因，并在更换策略后重建索引。[双语接入指南](../examples/registration/README_zh.md)记录调用位置、预期结果、快照校验与生产存储职责。无须前端依赖。

## 启动双语演示

[打开在线演示](https://sidney-sunny.github.io/MoonSpoof/)。GitHub Actions 在引擎与前端检查通过后，将 `main` 分支构建并发布到 Pages。

```powershell
pnpm --dir playground install --frozen-lockfile
pnpm --dir playground dev
```

打开 Vite 输出的地址。默认中文，EN / 中文切换界面。浏览器在工作线程加载由 MoonBit 编译的 WebAssembly，输入保留在本机。可以比较标识符、检查字符证据和限制等级，也可以批量扫描或查看双向文本。

```powershell
moon run cmd/main
```

## 库接入

执行 `moon add Sidney-sunny/moonspoof`，在包的 `moon.pkg` 中导入：

```moonbit
import {
  "Sidney-sunny/moonspoof" @moonspoof,
}
```

```moonbit
let authentic = "paypal"
let candidate = "p\u0430ypal"
@moonspoof.are_confusable(authentic, candidate) // true
@moonspoof.skeleton(candidate) // "paypal"
@moonspoof.analyze_identifier(candidate)
@moonspoof.find_confusable_groups([authentic, candidate, "stripe"])
@moonspoof.are_confusable_ignore_case("PAYPAL", "P\u0430yPal") // true
@moonspoof.get_restriction_level(candidate) // MinimallyRestrictive
@moonspoof.validate_identifier(candidate) // Err("Identifier contains disallowed mixed scripts")
```

## 安全边界与兼容性

`get_restriction_level` 使用 Unicode 16.0 的原始 `Identifier_Status=Allowed` 配置和增广 `Script_Extensions`，按 UTS #39 §5.2 评估六档限制等级。混合字系诊断和默认策略共用解析集合，见 [API 与兼容性说明](UNICODE_PROPERTIES_zh.md)。应用可以组合标识符策略、原始状态过滤、[十进制系统检查](NUMBER_SYSTEMS_zh.md)和自己的语法规则。

敏感键与折叠键是独立策略：`I` / `l` 在敏感模式下可能匹配，而在折叠模式下不同。持久化键应记录库与数据版本，升级后重新计算。[API 规范](API_SPECIFICATION_zh.md)说明修正后的行为。

## 开发者与代理导航

| 主题 | 文档 |
| --- | --- |
| 架构 | [ARCHITECTURE_zh.md](ARCHITECTURE_zh.md) |
| API | [API_SPECIFICATION_zh.md](API_SPECIFICATION_zh.md) |
| 十进制数字系统 | [NUMBER_SYSTEMS_zh.md](NUMBER_SYSTEMS_zh.md) |
| ICU 参考对照与覆盖 | [REFERENCE_COMPARISON_zh.md](REFERENCE_COMPARISON_zh.md) |
| Unicode 字系属性 | [UNICODE_PROPERTIES_zh.md](UNICODE_PROPERTIES_zh.md) |
| 标准范围 | [SPECIFICATION_zh.md](SPECIFICATION_zh.md) |
| 性能 | [BENCHMARKS_zh.md](BENCHMARKS_zh.md) |
| 路线图 | [ROADMAP_zh.md](ROADMAP_zh.md) |
| 账号注册接入 | [示例指南](../examples/registration/README_zh.md) |
| 品牌 | [BRANDING_zh.md](BRANDING_zh.md) |

<details><summary><strong>从源码构建与验证</strong></summary>

当前源码使用 MoonBit `1.0.0-rc3`。安装前将 `MOONBIT_INSTALL_VERSION` 设为 `python tools/verify-toolchain.py --installer-version` 的输出，安装后运行 `python tools/verify-toolchain.py` 核对编译器修订版。生成接口和格式化时也使用固定版本。[官方安装说明](https://www.moonbitlang.com/download/) · [工具链指南](TOOLCHAIN_COMPATIBILITY_zh.md)

库和两个 CLI 示例覆盖 WASM、JavaScript（Node.js 22.22.1）与 native。演示站用 pnpm 11.14.0 和已提交的锁文件打包 WebAssembly。CI 在 Ubuntu 上以固定编译器和官方 `latest` 检查三个目标。Pages 与 Copilot 使用固定版本。

```powershell
moon version --all
moon check
moon build
moon test
moon test --target js
moon test --target native
moon run cmd/main
moon run cmd/registration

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

Unicode 表来自九个记录哈希的官方数据文件。Node 检查会先重建引擎。纯库没有第三方运行时依赖。

</details>

## 许可

[Apache-2.0](../LICENSE)。
