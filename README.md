<h4 align="right">
  <strong>简体中文</strong> | <a href="readme/README_ohos_en.md">English</a> | <a href="readme/README_zh.md">上游原版说明</a>
</h4>

# Bettbox for HarmonyOS NEXT

[![Upstream](https://img.shields.io/badge/Upstream-v1.20.6-blue)](https://github.com/appshubcc/Bettbox)
[![Platform](https://img.shields.io/badge/Platform-HarmonyOS%20NEXT%20%7C%20arm64--v8a-0A59F7)](#背景与特性)
[![License](https://img.shields.io/badge/License-GPL--3.0-green)](LICENSE)
[![Changelog](https://img.shields.io/badge/Changelog-Keep%20a%20Changelog%201.1.0-orange)](CHANGELOG.md)

[appshubcc/Bettbox](https://github.com/appshubcc/Bettbox) 的非官方 **HarmonyOS NEXT / OpenHarmony（`arm64-v8a`）** 移植分支，当前同步至上游 **v1.20.6**。除鸿蒙平台适配外保持上游行为一致。

> [!WARNING]
> **免责声明摘要**：本项目为社区维护的第三方移植分支，与上游作者、华为及任何服务提供商无关联或背书。
> 本软件仅作为通用代理客户端，不提供任何代理服务、节点或订阅，仅供学习、研究与合法的网络技术调试使用。
> 使用者须自行确保符合所在地区适用法律法规及服务条款，软件按“现状”提供且不附带担保。
> 完整条款见 **[DISCLAIMER.md](DISCLAIMER.md)**（English: **[DISCLAIMER_en.md](DISCLAIMER_en.md)**）。

## 目录

- [背景与特性](#背景与特性)
- [安装](#安装)
- [从源码构建](#从源码构建)
- [架构与鸿蒙适配](#架构与鸿蒙适配)
- [已知限制](#已知限制)
- [维护与贡献](#维护与贡献)
- [致谢与许可证](#致谢与许可证)

## 背景与特性

本仓库仅维护 Bettbox 的鸿蒙端适配，上游新版本通过 `upstream` 远程按正式版本标签定期合入（变更记录见 [CHANGELOG.md](CHANGELOG.md)）。

### 支持状态一览

| 模块 / 能力 | 支持状态 | 说明 |
| --- | --- | --- |
| VPN（TUN）转发与混合代理（HTTP / SOCKS5） | ✅ 支持 | 支持规则 / 全局 / 直连模式、局域网连接（`allow-lan`）与 TUN IPv6 |
| 延迟历史、健康度排行与智能选路 | ✅ 支持 | 延迟走势（最长 7 天）、健康度评分、智能切换灵敏度与简易智能接管 |
| 网络工具箱与网页测速 | ✅ 支持 | IP 查询与风险检测、流量统计、Ping、路由跟踪、NAT、DNS、MRS、iPerf3、AGE 与 Speedtest |
| 配置管理与脚本覆写 | ✅ 支持 | 多订阅合并、托管脚本、共享节点库、节点批量删除、Rust 脚本引擎（`libcode_forge.so` / rquickjs） |
| 后台保活与异常退出恢复 | ✅ 支持 | 长时任务（数据传输实况窗心跳 / 音频播放 / 计算任务）、取消自愈、回前台补拉、看门狗兜底与异常退出配置恢复 |
| 物理网络 DNS 下推与切网清缓存 | ✅ 支持 | 读取设备物理网络 DNS 下发至核心，提供网络变化时自动清理 DNS 缓存开关 |
| 深链导入与原生扫码 | ✅ 支持 | 支持 `clash://install-config?url=...` 深链与原生 Scan Kit 扫码 |
| 仪表盘网络信息与订阅用量 | ✅ 支持 | 原生 `getNetworkInfo` 展示网络类型/网关/DNS；支持单行用量样式与节点计数 |
| 系统级 DNS 覆写 | ⚠️ 部分支持 | 鸿蒙不开放系统 DNS 接口，按 vNIC DNS 语义生效 |
| 应用列表全量枚举 / 按应用分流 | ⚠️ 受限 | 系统限制无法枚举已安装应用，支持手动添加或剪贴板导入包名；`PROCESS-*` 规则不生效 |

## 安装

Releases 仅提供 **未签名 HAP** 与同名 `.sha256` 校验文件，不包含开发者证书或签名 Profile（原因见 [docs/release_process_ohos.md](docs/release_process_ohos.md)）。安装步骤如下：

1. 从 [Releases](https://github.com/htoay/Bettbox/releases) 下载对应版本的 `bettbox-<version>-ohos-vc<versionCode>-unsigned.hap` 与 `.sha256` 文件。
2. 校验文件完整性：

   ```bash
   sha256sum -c bettbox-<version>-ohos-vc<versionCode>-unsigned.hap.sha256
   ```

3. 准备自己的鸿蒙开发者证书与调试 Profile（可通过 DevEco Studio 自动签名生成），使用 DevEco Studio（`Build > Generate Signed HAP/APP`）或 `hapsigner` 对未签名 HAP 完成签名。
4. 通过 `hdc` 安装到目标设备：

   ```bash
   hdc install -r <已签名的>.hap
   ```

## 从源码构建

### 构建依赖

| 组件 | 要求与说明 |
| --- | --- |
| **Flutter OHOS 工具链** | 需使用支持 `TargetPlatform.ohos` 的 OpenHarmony Flutter 分支（官方原版 Flutter 暂不支持鸿蒙目标）；可通过 `FLUTTER_OHOS_BIN` 指定路径 |
| **HarmonyOS SDK** | DevEco Studio / Command Line Tools 提供的 HarmonyOS SDK（API 26，含 NDK / `ohpm` / `hvigor` / Node.js / JBR） |
| **Go** | Go 1.24+，用于交叉编译 Mihomo 核心 `libmeta.so` |
| **Rust** | 安装 `aarch64-unknown-linux-ohos` 目标，用于编译脚本引擎 `libcode_forge.so` |
| **Python 3** | 运行构建与发行脚本（支持 Linux 与 Windows） |

### 准备随包资产

Geo 数据与内置规则集资产（`geoip.metadb`、`GeoSite.dat`、`ASN.mmdb`、`BundleMRS.7z`、`zash.zip`）不随代码入库，首次构建前需拉取：

```bash
dart run setup.dart assets --force
```

### 一键构建 HAP

```bash
python3 scripts/build_ohos.py                 # 构建未签名 Release HAP（默认注入 APP_ENV=stable）
python3 scripts/build_ohos.py --debug         # 构建 Debug HAP（自动注入 extensionProcessMode）
python3 scripts/build_ohos.py --app-env pre   # 构建预发布版本（显示 PRE 角标）
python3 scripts/build_ohos.py --sign          # 使用 ohos/build-profile.json5 中已配置的本地签名材料签名
python3 scripts/build_ohos.py --version-code 2026122401  # 临时指定构建号，构建后自动还原
```

默认产物位于 `build/ohos/hap/entry-default-unsigned.hap`。脚本会自动完成以下处理与校验：

- 同步 `pubspec.yaml` 版本号至 `ohos/AppScope/app.json5`；
- 注入 `ohos/pubspec_overrides.yaml` 并在构建结束后还原，避免污染 `pubspec.lock`；
- 构建期将 `geoip.metadb`、`GeoSite.dat`、`ASN.mmdb` 以 gzip 形式随包（减小约 5.5 MiB），运行时由 `ClashCore.loadGeoAsset()` 透明解压，构建后自动还原原文件；
- 核对 hvigor 报告中的 `DART_DEFINES`（确保 `APP_ENV=stable` 生效）及包内结构（含 `libapp.so`、不含 `kernel_blob.bin`、图标字体已 tree-shake、随包资产无缺失）。

> [!IMPORTANT]
> **单次成包约束**：`flutter build hap` 会通过 hvigor 扩展参数 `-p DART_DEFINES=<base64>` 传递编译期宏。
> 请勿在 `flutter build hap` 之后再叠加执行 `devecocli build` 或直接调用 `hvigorw assembleHap`，
> 否则会在缺失 `DART_DEFINES` 的情况下重跑 `flutter assemble`，导致产物退化为 `isPre=true`（出现 PRE 角标且关闭更新检查）。

### 重建原生核心与生成图标

同步上游或改动 `core/`、`plugins/code_forge/rust/` 后，须重建原生动态库以避免 Dart 与原生接口错配：

```bash
python3 scripts/build_native.py              # 同时编译 libcode_forge.so 与 libmeta.so
python3 scripts/build_native.py --go-only    # 仅编译 Go 核心 libmeta.so
python3 scripts/build_native.py --rust-only  # 仅编译 Rust 脚本引擎 libcode_forge.so
```

若上游更新了应用图标，可重新从 Android 矢量源生成鸿蒙分层图标与启动页图标（需要 `rsvg-convert` 与 `Pillow`）：

```bash
python3 scripts/gen_ohos_icon.py
```

### 生成发行交付件

```bash
python3 scripts/release_ohos.py
```

脚本会校验未签名 HAP（扫描并拒绝含签名 Profile 的产物），在 `build/ohos/hap/` 下生成符合命名规范的交付件：

- `bettbox-<version>-ohos-vc<versionCode>-unsigned.hap`
- `bettbox-<version>-ohos-vc<versionCode>-unsigned.hap.sha256`
- `release-note-ohos-v<version>.md`（由 [.github/release_template_ohos.md](.github/release_template_ohos.md) 渲染）

完整发行规则见 [docs/release_process_ohos.md](docs/release_process_ohos.md)。

## 架构与鸿蒙适配

### 关键适配机制

- **抽象命名空间 socket 交接 TUN fd**：Release 构建下 VPN 扩展运行于隔离的 `vpn_isolate_hap` SELinux 域，连接主进程的文件型 Unix socket 会返回 `EACCES`。鸿蒙端改用带 `Random.secure()` 128 位随机令牌的 Linux 抽象命名空间 socket（`@bettbox_tun_<token>`），原生侧非阻塞 `connect + poll` 限时投递 `SCM_RIGHTS`，核心侧通过 `SO_PEERCRED` 严格校验对端 UID 与本进程一致。
- **弹窗与生命周期适配**：显式为 `CommonDialog` 设置 `scrollable: false`（规避 `flutter_ohos` 默认 `scrollable: true` 导致自定义滚动弹窗不显示的问题）；`EntryAbility` 覆写 `onForeground`/`onBackground` 时调用 `super` 维持 Flutter 视图渲染。
- **长时任务保活与 VPN 状态同步**：在 Stage 模型下由 `UIAbility` 统一申请长时任务，并在 VPN 启动前完成申请；`dataTransfer` 模式复用任务返回的 `notificationId` 通过系统代理实况窗周期刷新进度（`1..99` 循环），避免 10 分钟无进度更新被取消；监听取消事件以秒级重申请（成功或回前台时重置预算），回前台自动补拉失效任务并辅以 30s 看门狗兜底；VPN 扩展事件带 `sessionId` 会话关联并监听 `BEARER_VPN` 接口状态以防止重启竞态与静默掉线假连接。使用计算任务模式（`taskKeeping`）需配置 ACL 权限 `ohos.permission.KEEP_BACKGROUND_RUNNING_SYSTEM`。
- **字体回退修复**：未开启内置字体时显式指定系统族名 `HarmonyOS Sans`，并在 `fontFamilyFallback` 首位引入 `assets/fonts/SpaceFix.ttf`（提供 `U+0020`），避免系统 emoji 字体接管 ASCII 数字与空格造成字距异常。
- **核心与安全加固**：通过 Go 构建 overlay 注入鸿蒙系统 CA 路径与 musl `dlopen` TLS 补丁；核心系统 DNS 解析器使用 `atomic.Pointer` 防并发竞争；公共事件（CommonEvent）限定本应用包名，文件选择器与外链导入均执行路径穿越与协议白名单校验。
- **单架构打包**：仅打包 `arm64-v8a`，剔除模拟器架构库以缩减体积。

### 目录结构（鸿蒙相关）

```text
ohos/                                   # HarmonyOS Stage 模型工程
  AppScope/app.json5                    # 应用元数据与版本号（由构建脚本同步）
  entry/src/main/ets/
    entryability/EntryAbility.ets       # 主 Ability 入口与深链转发
    vpnability/BettboxVpnAbility.ets    # VPN 扩展（建立 vNIC、交接 TUN fd）
    plugins/VpnPlugin.ets               # VPN 通道、网络状态与物理 DNS 获取
    plugins/AppPlugin.ets               # 长时任务保活、扫码、文件选择与外链
  entry/src/main/cpp/entry.cpp          # 原生 SCM_RIGHTS fd 传递
core/
  lib_ohos.go                           # 鸿蒙核心 CGo 入口与 TUN 抽象 socket 桥接
  Clash.Meta/dns/patch_ohos.go          # 鸿蒙系统 DNS 解析器适配
scripts/
  build_ohos.py                         # 一键构建、资产压缩与产物校验
  build_native.py                       # Go 核心 + Rust 脚本引擎交叉编译
  ohos_build.py                         # Go 鸿蒙 overlay 生成与 TLS 检查
  release_ohos.py                       # 发行校验、重命名、校验和与说明生成
  gen_ohos_icon.py                      # 鸿蒙应用图标生成
docs/
  commit_conventions.md                 # 提交信息与入库文本写作规范
  release_process_ohos.md               # 鸿蒙发行流程与产物命名规则
```

## 已知限制

- **按应用分流与进程识别**：鸿蒙三方应用无法枚举已安装应用，核心侧未接入 `uid -> 包名` 回调；`PROCESS-NAME` / `PROCESS-PATH` 规则不会命中，连接页不展示应用名与图标。
- **系统 HTTP 代理与系统级 DNS 覆写**：鸿蒙未开放对应系统 API，「系统代理 / 绕过域名」入口已隐藏，系统级 DNS 覆写按 vNIC DNS 语义生效；需走 HTTP/SOCKS5 代理的程序请手动配置为 `127.0.0.1:<混合端口>`。
- **特定平台能力**：常驻通知速率、桌面快捷方式与电池优化白名单无对应系统接口，相关入口保持隐藏。
- **智能停机**：鸿蒙端表现为整机停止/启动，恢复时需重新建立 VPN。
- **签名分发**：本仓库不提供已签名安装包或签名证书，产物须由使用者自行签名。

## 维护与贡献

### 分支模型

| 分支 / 标签 | 说明 |
| --- | --- |
| `main` | 上游 [appshubcc/Bettbox](https://github.com/appshubcc/Bettbox) 纯镜像，仅快进至上游正式版本 |
| `ohos-port`（远端公开分支） | 脱敏发布分支，每版在上一次快照上追加匿名提交 |
| `ohos-vX.Y.Z` | 对应上游 `vX.Y.Z` 的鸿蒙发行标签 |

### 文档与规范

- 更新日志：[CHANGELOG.md](CHANGELOG.md)（遵循 Keep a Changelog 1.1.0 与 SemVer 2.0.0）
- 提交与文本规范：[docs/commit_conventions.md](docs/commit_conventions.md)
- 发行流程与命名规范：[docs/release_process_ohos.md](docs/release_process_ohos.md)

提交代码或文档前，请确认不包含任何本地路径、账号、设备信息或测试过程流水描述。

## 致谢与许可证

- 上游项目：[appshubcc/Bettbox](https://github.com/appshubcc/Bettbox)（Flutter + Mihomo 核心）。
- 许可证：沿用上游 **GNU General Public License v3.0（GPL-3.0）**，详见 [LICENSE](LICENSE)。
- 免责声明：使用或分发本项目前请完整阅读 [DISCLAIMER.md](DISCLAIMER.md)（English: [DISCLAIMER_en.md](DISCLAIMER_en.md)）。
