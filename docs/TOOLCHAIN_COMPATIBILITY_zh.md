# 工具链兼容记录

[English](TOOLCHAIN_COMPATIBILITY.md) · [README](README_zh.md)

[当前固定版本](../.moon-version)为 `moonc 1.0.0-rc3+59b6157b9`。固定版本 CI、Pages 和 Copilot 读取同一文件。[十一月验收快照](ACCEPTANCE_zh.md#十一月验收证据)使用 RC1，[`v0.3.0` 标签](https://github.com/Sidney-sunny/MoonSpoof/blob/v0.3.0/.moon-version)保留当时的 `0.10.20+65efd5b93`。

## RC3 验证记录

2027-01-01 核对了 Windows x64 工具链的 19 个二进制文件，全部符合[官方 `latest` 校验值](https://cli.moonbitlang.com/binaries/latest/moonbit-windows-x86_64.sha256)和 [RC3 校验值](https://cli.moonbitlang.com/binaries/1.0.0-rc3%2B59b6157b9/moonbit-windows-x86_64.sha256)。以下结果来自本地 Windows x64，使用 Node.js 22.22.1、pnpm 11.14.0 和 Java 21。GitHub Actions 在 Ubuntu 上单独运行。

```text
moon 0.1.20261218 (6ec65ea 2026-12-18)
moonc v1.0.0-rc3+59b6157b9 (2026-12-22)
moonrun 0.1.20261218 (6ec65ea 2026-12-18)
```

黑盒测试现在显式引用包名。绑定通过 [`#export_name`](https://docs.moonbitlang.com/zh-cn/stable/language/ffi.html) 声明导出函数，独立 JS 引擎的 15 个函数名和浏览器 Wasm 引擎的 7 个函数名均保持不变。注册示例将 `Registry` 声明为抽象类型，公开方法不变。主库公开签名和生成的 Unicode 数据表均无变化。

| 检查项 | 结果 |
| --- | --- |
| Wasm、JS、native | 三个后端检查均无警告，构建成功，各通过 102 项测试 |
| `cmd/main` 和 `cmd/registration` | 两个示例均在三个后端运行成功 |
| 前端冻结安装和生产构建 | 17 项 ABI 和 Worker 测试通过，Vite 构建成功 |
| Unicode 16.0.0 | 九份来源校验、19,965 组归一化向量、99,825 项归一化断言、6,355 条映射、1,557 条大小写折叠和 4,456,448 项属性断言均通过 |
| ICU4J 76.1 | 七项工具测试和 44 组对照通过，含 220 项精确断言和 540 项属性断言 |
| Mooncakes 独立消费样例 | 0.1.0、0.2.0 和 0.3.0 均通过 Wasm 和 JS 检查 |
| 生成器和发布工具 | 19 项生成器测试和 18 项发布包测试通过 |

## 复现

在仓库根目录运行以下 PowerShell 命令。校验脚本为[官方安装器](https://www.moonbitlang.com/download/)生成经过 URL 编码的版本号。若 `PATH` 已指向固定版本，可跳过前两行。

```powershell
$env:MOONBIT_INSTALL_VERSION = (python tools/verify-toolchain.py --installer-version)
Invoke-RestMethod https://cli.moonbitlang.com/install/powershell.ps1 | Invoke-Expression
moon version --all
python tools/verify-toolchain.py
python -m unittest discover -s tools/data-generator -p 'test_*.py'
python -m unittest discover -s tools -p 'test_package_release.py'
python tools/data-generator/generate.py
moon info
moon fmt

foreach ($backend in @('wasm', 'js', 'native')) {
  moon check --deny-warn --target $backend
  moon build --target $backend
  moon test --target $backend
  moon run cmd/main --target $backend
  moon run cmd/registration --target $backend
}

Push-Location playground
try {
  pnpm install --frozen-lockfile
  pnpm run check
  pnpm run verify:unicode
  pnpm run verify:icu
} finally {
  Pop-Location
}
node --test tools/icu-reference/reference.test.mjs
foreach ($version in @('0.1.0', '0.2.0', '0.3.0', '0.3.1')) {
  python tools/verify-registry-consumer.py --version $version
}
```

Linux/macOS 在运行官方 Unix 安装器前执行 `export MOONBIT_INSTALL_VERSION="$(python3 tools/verify-toolchain.py --installer-version)"`，安装后将 `$HOME/.moon/bin` 加入 `PATH`。

## 持续检查

[引擎与演示站 CI](../.github/workflows/ci.yml)在推送、PR、手动触发及每周一 UTC 03:00 对 `pinned`、`latest` 两组工具链执行检查。每个后端均运行检查、构建、测试和两个公开 API 示例；两组工具链也都运行前端冻结构建、ABI/Worker 测试、Unicode 校验及独立公开包消费样例。每次安装后输出 `moon version --all`。

滚动版本任务显式使用 `verify-toolchain.py --allow-unpinned`，浏览器引擎构建设置 `MOONSPOOF_ALLOW_UNPINNED_TOOLCHAIN=1`。普通构建、Pages、Copilot 仍核对已验证的固定版本；发布验证仍要求归档元数据中的实际编译器与记录版本相符。

[0.2.0 发布说明](RELEASE_0.2.0_zh.md)及[验收检查](ACCEPTANCE_zh.md)保留 2026-10-30 发布时的验证结果。复现该版本时应检出 `v0.2.0`，使用当时固定的 0.10.18 工具链。
