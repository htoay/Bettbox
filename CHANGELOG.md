# 更新日志

本项目的所有重要变更均记录于此文件。

格式遵循 [Keep a Changelog](https://keepachangelog.com/zh-CN/1.1.0/) 1.1.0 规范，
版本号遵循 [语义化版本 2.0.0](https://semver.org/lang/zh-CN/) 规范并与上游 Bettbox 主版本号对齐
（Git 发布标签格式为 `ohos-vMAJOR.MINOR.PATCH`）。

## [未发布]

## [1.20.5] - 2026-12-21

### 新增

- 同步上游 Bettbox v1.20.5（`1424c808`），`versionName` 升至 `1.20.5`、`versionCode` 升至 `2026121801`。
- 延迟历史与健康度排行：本地记录测速结果（最长保留 7 天），支持趋势图表、节点健康度评分排序与按配置清理。
- 智能切换灵敏度配置与简易智能接管模式。
- 节点列表多选批量删除，以及向脚本覆写传入共享节点库与跨脚本节点绑定。
- 配置卡片显示带缓存的节点计数；订阅用量新增单行样式，支持按量计费自动识别与成员顺序保持。
- 应用访问控制新增一键取消全选；恢复测速地址覆盖开关；关于页新增贡献者列表与项目链接。
- 按 Keep a Changelog 1.1.0 与语义化版本 2.0.0 规范新增 `CHANGELOG.md`，仓库纳入 `DISCLAIMER.md` 与 `DISCLAIMER_en.md`。

### 变更

- 内核（Mihomo / Clash.Meta）集成维护分支 `mipstack` 与 `sing-tun`，优化配置解析、TUN 数据通路与异步转发，升级 `go-iperf3`、`sevenzip`、`mieru`、`wazero` 等依赖。
- 同步上游控制器、状态管理、网络工具与搜索视图拆分结构，并将鸿蒙平台逻辑完整迁入拆分模块。
- `lib/common/ohos.dart` 适配 `getSortProxies` 异步签名及必填 `groupName` 参数；补齐鸿蒙常亮保活（`holdWakelock`）、退出停止 VPN 与各页面触感反馈。
- 补全 Phosphor 图标覆盖，优化弹窗子菜单滑动过渡、固定标题栏下方渐隐、搜索防抖与无障碍状态语义。
- 按 Standard Readme 规范重写 `README.md` 与英文版 `readme/README_ohos_en.md`，同步 `docs/release_process_ohos.md` 与 `.github/release_template_ohos.md`。

### 移除

- 移除仓库中误跟踪的临时文件 `assets/data/geoip.metadb.tmp`，并在 `.gitignore` 补充 `/assets/data/*.tmp` 规则。
- 清理 `docs/` 下已归档的开发规划、排查、验证及上游合并过程记录文档（保留维护规范 `commit_conventions.md` 与 `release_process_ohos.md`），移除过时副本 `readme/README_zh_upstream.md`。

### 修复

- 鸿蒙核心系统 DNS 解析器（`core/Clash.Meta/dns/patch_ohos.go`）改用 `atomic.Pointer` 消除并发读写竞争，修复空地址切片处理。
- 鸿蒙核心缓冲动作入口（`invokeActionBuffered`）改走 `dispatchAction` 串行化状态更新；停止 TUN 时同步刷盘流量统计、延迟历史与待写 FakeIP，补充导出 `updateNetworkKey` 与 `networkChanged`。
- 拒绝非配置内容的订阅更新；备份恢复时跳过无效配置并展示具体失败明细；修复空白覆写、合并配置保留节点 DNS 与分组标签动画释放问题。

## [1.20.4] - 2026-12-15

### 新增

- 同步上游 Bettbox v1.19.9 至 v1.20.4（`5ddc7f0f`），包含节点库、WARP 注册、代理组配置读取、拨号组、本地规则集、WebDAV 客户端重构与多项界面能力。
- 原生构建脚本 `scripts/build_native.py` 与 `scripts/ohos_build.py` 适配 Windows 交叉编译环境（含 8.3 短路径、Clang/LLVM-AR 与 Go 1.24 鸿蒙 overlay 补丁）。

### 变更

- `plugins/code_forge/rust/Cargo.toml` 鸿蒙目标升级 `rquickjs` 至 `0.15`；`core/memory_linux.go` 补充 `!ohos` 构建标签避免与移动端内存接口冲突。
- 保留 Dart `>=3.12.0` 约束、14 项鸿蒙国际化键、`HarmonyOS Sans` 与 `SpaceFix` 字体回退配置以及 `ClashLibHandler` 鸿蒙核心桥接。

### 修复

- 修复备份恢复设置时未按 `system.isMobile` 选择移动端仪表盘组件的问题。

### 安全

- TUN 抽象命名空间 socket 路径改用 `Random.secure()` 生成 128 位随机令牌，核心侧接受连接时循环校验 `SO_PEERCRED` 对端 UID 等于本进程 UID。
- 鸿蒙原生文件选择器对 URI 解码后的文件名过滤路径分隔符与控制字符，拒绝 `.` 与 `..`，防范路径穿越。
- 深链与配置导入日志脱敏：ArkTS `hilog` 改用 `%{private}s`，Dart 侧仅记录 `scheme://host`。
- 鸿蒙公共事件（CommonEvent）发布与订阅均限定 `com.appshub.bettbox` 包名，防止外部应用伪造状态事件。
- 原生 `openUrl` 与 `clash://install-config` 强制校验 `http`/`https` 协议白名单。

## [1.19.8] - 2026-11-14

### 新增

- 同步上游 Bettbox v1.19.8（`88b9597a`），包含订阅用量展示、IP 风险检测、核心侧流量统计、多订阅配置合并、内置托管脚本与路由表，以及核心 TUN IPv6 支持。
- `ohos/entry/src/main/module.json5` 声明 `ohos.permission.VIBRATE` 权限以支持导航栏触感反馈。
- 构建与发行脚本补全 `BundleMRS.7z` 随包资产完整性校验。

### 变更

- 采纳亮度级主题缓存重构与 route SVG 媒体平台图标；保留鸿蒙字体回退配置与「网络变化时清理 DNS 缓存」设置项。
- 同步上游智能停机重写逻辑（`NetworkMatcher.shouldStop`）；对仅限 Android 的桌面小组件通道按 `system.isAndroid` 隔离。

### 修复

- 修复 `ClashOhosLib` 解析核心 `header\npayload` 分段帧格式导致的核心启动无响应问题，统一经 `handleResultMessage` 解码。
- 修复扫码页在鸿蒙原生 Scan Kit 返回前误挂载 `MobileScanner` 的占位保护。

## [1.19.7] - 2026-10-23

### 新增

- 同步上游 Bettbox v1.19.7（`5df714e0`），引入网络工具箱（IP 查询、本地 Ping、路由跟踪、NAT 类型测试、DNS 查询、MRS 规则查询、iPerf3 内网测速、AGE 加密）、网页测速服务器选择与 14 天历史、WebDAV 自动备份、TUN `dns-mode` 与核心调色板动态取色。

### 变更

- 重设计仪表盘卡片布局与尺寸管理（按 `system.isMobile` 归并移动端配置），活跃连接卡片支持 TCP/UDP 分类计数与历史柱状图，鸿蒙侧通过轻量 `getConnectionsStats()` 统计。
- 重建 `libmeta.so`（集成 `core/toolbox` 与 `go-iperf3`）与 `libcode_forge.so`。

## [1.19.6] - 2026-10-17

### 新增

- 同步上游 Bettbox v1.19.6（`9582976d`），包含带运行状态胶囊的运行模式卡片、重构的底部导航栏（跟手滑动指示器、跨页滑动与页面保活）、统一超椭圆视觉样式、编辑器双指缩放、运行时配置合成（`core/runtime_config.go`）、脚本模式覆盖规则与禁用分组过滤。
- 新增鸿蒙异常退出自动恢复：读写 `is_vpn_running` 标记并在异常退出后重新应用配置。
- 新增发行交付工具链 `scripts/release_ohos.py`、发行说明模板 `.github/release_template_ohos.md` 与规范文档 `docs/release_process_ohos.md`、`docs/commit_conventions.md`。

### 变更

- 首页运行状态胶囊按鸿蒙 VPN 语义展示，点击直达 VPN 面板并隐藏鸿蒙不支持的系统 HTTP 代理胶囊。
- 重建 `libmeta.so` 以支持运行时配置合成；重新生成 7 语言国际化资源。

## [1.19.5] - 2026-10-16

### 新增

- 首个基于上游 Bettbox v1.19.5（`111c5d91`）的公开脱敏 HarmonyOS NEXT / OpenHarmony（`arm64-v8a`）移植版本。
- 完整 VPN（TUN）数据通路与代理转发（HTTP / SOCKS5），支持规则 / 全局 / 直连模式与局域网共享（`allow-lan`）。
- 抽象命名空间 Unix socket（`@name`）TUN fd 交接机制，兼容 release 构建下 VPN 扩展隔离域（`vpn_isolate_hap`）。
- 长时任务后台保活（数据传输 / 音频播放 / 计算任务），支持系统取消监听、秒级重申请与 30s 看门狗自愈。
- 原生能力接入：物理网络 DNS 下推、仪表盘网络信息（`getNetworkInfo`）、`clash://install-config?url=...` 深链导入、原生扫码、分应用代理手动添加包名与切网清理 DNS 缓存。
- Rust 脚本引擎 `libcode_forge.so`（rquickjs）随包集成，支持脚本覆写。
- 上游官方应用图标与启动页图标自动生成脚本 `scripts/gen_ohos_icon.py`，应用桌面名称统一为 `Bettbox`。
- 单次成包脚本 `scripts/build_ohos.py`（自动同步版本号、校验 `APP_ENV=stable` 注入、gzip 压缩随包 geo 数据并校验产物结构）。

### 修复

- 修复鸿蒙平台 `AlertDialog` 默认 `scrollable: true` 导致弹窗内容不可见的问题。
- 修复 `EntryAbility` 生命周期回调未调用 `super` 导致的页面渲染停滞。
- 修复鸿蒙上默认回退至 emoji 字体导致数字与中英混排空格过宽的问题（显式指定 `HarmonyOS Sans` 并引入 `SpaceFix.ttf` 字体回退）。
- 对齐鸿蒙 vNIC MTU 取值范围 `[576, 1500]`；注入 Go CA 证书路径与 musl `dlopen` TLS 补丁。

[未发布]: https://github.com/htoay/Bettbox/compare/ohos-v1.20.5...ohos-port
[1.20.5]: https://github.com/htoay/Bettbox/compare/ohos-v1.20.4...ohos-v1.20.5
[1.20.4]: https://github.com/htoay/Bettbox/compare/ohos-v1.19.8...ohos-v1.20.4
[1.19.8]: https://github.com/htoay/Bettbox/compare/ohos-v1.19.7...ohos-v1.19.8
[1.19.7]: https://github.com/htoay/Bettbox/compare/ohos-v1.19.6...ohos-v1.19.7
[1.19.6]: https://github.com/htoay/Bettbox/compare/ohos-v1.19.5...ohos-v1.19.6
[1.19.5]: https://github.com/htoay/Bettbox/releases/tag/ohos-v1.19.5
