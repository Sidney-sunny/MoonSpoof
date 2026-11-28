# 工具链兼容记录

[English](TOOLCHAIN_COMPATIBILITY.md) · [README](README_zh.md)

当前 `main` 固定 `moonc 1.0.0-rc1+3c0520448`，该版本于 2026 年 11 月 26 日发布。CI、Pages 和 Copilot 安装这一精确构建。GitHub `v0.3.0` 标签保留当时的 `0.10.20` 配置。[MoonBit 1.0 RC 公告](https://www.moonbitlang.com/blog/moonbit-1-0-rc)

## 旧工具链验证记录

2026-11-14 在 Windows x64 验证。[MoonBit 官方下载页](https://www.moonbitlang.com/download/)的正式版安装器将 `latest` 解析为 `moonc 0.10.20+65efd5b93`（2026-11-05），这一版本保存在 [`v0.3.0` 标签](https://github.com/Sidney-sunny/MoonSpoof/blob/v0.3.0/.moon-version)。安装后的全部二进制文件均通过官方 `moonbit-windows-x86_64.sha256` 校验。

## 实际工具链

本次使用 `A:\DevEnv\SDKs\MoonBit\moonspoof-latest-20261114` 中的工具链。`moon version --all` 的实际输出：

```text
moon 0.1.20261104 (940aa18 2026-11-04) A:\DevEnv\SDKs\MoonBit\moonspoof-latest-20261114\bin\moon.exe
moonc v0.10.20+65efd5b93 (2026-11-05) A:\DevEnv\SDKs\MoonBit\moonspoof-latest-20261114\bin\moonc.exe
moonrun 0.1.20261104 (940aa18 2026-11-04) A:\DevEnv\SDKs\MoonBit\moonspoof-latest-20261114\bin\moonrun.exe

Feature flags enabled: rr_moon_mod,rr_moon_pkg
```

JavaScript 检查使用 Node.js 22.22.1、pnpm 11.14.0。可选参考对照使用 ICU4J 76.1、Java 24.0.2；CI 为该对照安装 Temurin 21。

## 源码与依赖适配

- 浏览器绑定与注册 CLI 改用 `@json.to_json(value)`。原有隐式 `value.to_json()` 方法被移除，曾导致 40 个编译错误；注册 CLI 现已显式导入 `moonbitlang/core/json`。
- 使用 `moon fmt` 将类型后的 `derive(...)` 迁移为 `#derive(...)`，并再生成 `.mbti`。接口差异为对应语法变化，公开函数签名及类型字段保持不变。
- 现有 `moon.mod` 和包清单格式仍受支持。纯库无第三方运行时依赖；前端冻结安装通过，无需修改依赖版本或锁文件。
- 发布工具接受本次新验证的编译器，同时保留对使用 `0.10.18+6c83a7f62` 构建的原始 0.2.0 归档的验证能力。

## 验证结果

| 入口 | 结果 |
| --- | --- |
| `wasm`、`js`、`native` 的 `moon check`、`moon build`、`moon test` | 均通过，各 99 项测试 |
| 三个后端的 `moon run cmd/main`、`moon run cmd/registration` | 均通过 |
| 前端冻结安装及 `pnpm --dir playground run check` | 通过，14 项 ABI/Worker 测试及 Vite 生产构建 |
| `pnpm --dir playground run verify:unicode` | 通过：19,965 组归一化向量、99,825 项归一化断言、6,355 条映射、1,557 条大小写折叠、4,456,448 项属性断言及九份来源校验值 |
| Mooncakes 0.1.0、0.2.0 公开包消费样例 | WASM/JS 均通过，另核对 0.2.0 版本与声明文件 |
| 生成器与发布包回归测试 | 通过，19 项生成器测试、16 项发布包测试 |
| ICU 参考对照 | 通过，七项工具测试及 42 组对照，含 210 项精确断言、500 项属性断言 |
| Unicode 再生成、`moon info`、`moon fmt` | 通过，生成表内容与仓库版本一致 |
| CI、Pages、Copilot 工作流定义 | 通过 actionlint 及 ShellCheck |

以上命令在本地 Windows x64 执行；GitHub Actions 配置面向 Ubuntu，本轮本地验证未在远端执行修改后的工作流。未测试其他操作系统或后端。编译器仍会对现有隐式 trait 方法提升给出弃用警告，编译及上述检查均可完成。

## 复现

使用校验脚本输出的安装版本字符串，脚本会对下载地址中的 `+` 进行 URL 编码。PowerShell 示例：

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

Linux/macOS 在运行官方 Unix 安装器前执行 `export MOONBIT_INSTALL_VERSION="$(python3 tools/verify-toolchain.py --installer-version)"`，安装后将 `$HOME/.moon/bin` 加入 `PATH`。

## 持续检查

[引擎与演示站 CI](../.github/workflows/ci.yml)在推送、PR、手动触发及每周一 UTC 03:00 对 `pinned`、`latest` 两组工具链执行检查。每个后端均运行检查、构建、测试和两个公开 API 示例；两组工具链也都运行前端冻结构建、ABI/Worker 测试、Unicode 校验及独立公开包消费样例。每次安装后输出 `moon version --all`。

滚动版本任务显式使用 `verify-toolchain.py --allow-unpinned`，浏览器引擎构建设置 `MOONSPOOF_ALLOW_UNPINNED_TOOLCHAIN=1`。普通构建、Pages、Copilot 仍核对已验证的固定版本；发布验证仍要求归档元数据中的实际编译器与记录版本相符。

[0.2.0 发布说明](RELEASE_0.2.0_zh.md)及[验收检查](ACCEPTANCE_zh.md)保留 2026-10-30 发布时的验证结果。复现该版本时应检出 `v0.2.0`，使用当时固定的 0.10.18 工具链。
