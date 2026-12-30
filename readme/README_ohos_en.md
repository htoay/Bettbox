<h4 align="right">
  <a href="../README.md">简体中文</a> | <strong>English</strong> | <a href="README_en.md">Upstream README</a>
</h4>

# Bettbox for HarmonyOS NEXT

[![Upstream](https://img.shields.io/badge/Upstream-v1.20.6-blue)](https://github.com/appshubcc/Bettbox)
[![Platform](https://img.shields.io/badge/Platform-HarmonyOS%20NEXT%20%7C%20arm64--v8a-0A59F7)](#background--features)
[![License](https://img.shields.io/badge/License-GPL--3.0-green)](../LICENSE)
[![Changelog](https://img.shields.io/badge/Changelog-Keep%20a%20Changelog%201.1.0-orange)](../CHANGELOG.md)

Unofficial **HarmonyOS NEXT / OpenHarmony (`arm64-v8a`)** port of [appshubcc/Bettbox](https://github.com/appshubcc/Bettbox), synced with upstream **v1.20.6**. Upstream behaviour is preserved outside HarmonyOS-specific adaptations.

> [!WARNING]
> **Disclaimer summary**: This is an unofficial, community-maintained third-party port with no affiliation with or endorsement by the upstream authors, Huawei, or any service provider.
> It is a generic proxy client providing no proxy service, servers, or subscriptions, intended solely for learning, research, and lawful network debugging.
> You are solely responsible for compliance with all applicable laws and service terms; the software is provided "AS IS" without warranty.
> Read the full terms in **[DISCLAIMER_en.md](../DISCLAIMER_en.md)** (中文: **[DISCLAIMER.md](../DISCLAIMER.md)**).

## Table of Contents

- [Background & Features](#background--features)
- [Install](#install)
- [Build from Source](#build-from-source)
- [Architecture & Adaptations](#architecture--adaptations)
- [Known Limitations](#known-limitations)
- [Maintainers & Contributing](#maintainers--contributing)
- [Acknowledgements & License](#acknowledgements--license)

## Background & Features

This fork maintains HarmonyOS support only and merges tagged upstream releases via the `upstream` remote. See [CHANGELOG.md](../CHANGELOG.md) for the complete version history.

### Feature Matrix

| Feature | Status | Notes |
| --- | --- | --- |
| VPN (TUN) & mixed proxy (HTTP / SOCKS5) | ✅ Supported | Rule / Global / Direct modes, `allow-lan`, and TUN IPv6 |
| Delay history, health ranking & smart routing | ✅ Supported | 7-day local latency trends, health scoring, smart switch sensitivity, and easy smart takeover |
| Network toolbox & speed test | ✅ Supported | IP lookup & risk detection, traffic stats, Ping, Traceroute, NAT, DNS, MRS, iPerf3, AGE, and Speedtest |
| Profile management & script overrides | ✅ Supported | Profile merge, managed scripts, shared node library, batch node delete, and bundled Rust engine (`libcode_forge.so` / rquickjs) |
| Background keep-alive & crash recovery | ✅ Supported | Continuous task (`dataTransfer` live-view heartbeat / audio / compute), cancel self-healing, foreground restore, watchdog, and abnormal-exit recovery |
| Physical DNS push & DNS cache flush | ✅ Supported | Pushes physical network DNS servers to core; optional DNS cache flush on network change |
| Deep-link import & native QR scanner | ✅ Supported | Supports `clash://install-config?url=...` and HarmonyOS Scan Kit |
| Dashboard network info & usage | ✅ Supported | Native `getNetworkInfo` (type / gateway / DNS), single-row usage style, and cached profile node counts |
| System-wide DNS override | ⚠️ Partial | HarmonyOS exposes no system DNS API; applies under vNIC DNS semantics |
| App enumeration & per-app routing | ⚠️ Limited | System restrictions prevent listing installed apps; manual/clipboard package entry is supported, while `PROCESS-*` rules do not match |

## Install

Releases distribute **unsigned HAP** files and matching `.sha256` checksums only (no developer certificates or signing profiles; see [docs/release_process_ohos.md](../docs/release_process_ohos.md)).

1. Download `bettbox-<version>-ohos-vc<versionCode>-unsigned.hap` and its `.sha256` file from [Releases](https://github.com/htoay/Bettbox/releases).
2. Verify the checksum:

   ```bash
   sha256sum -c bettbox-<version>-ohos-vc<versionCode>-unsigned.hap.sha256
   ```

3. Sign the unsigned HAP using your own HarmonyOS developer certificate and profile (via DevEco Studio `Build > Generate Signed HAP/APP` or `hapsigner`).
4. Install via `hdc`:

   ```bash
   hdc install -r <signed>.hap
   ```

## Build from Source

### Prerequisites

| Component | Notes |
| --- | --- |
| **Flutter OHOS toolchain** | OpenHarmony fork of Flutter supporting `TargetPlatform.ohos` (configurable via `FLUTTER_OHOS_BIN`) |
| **HarmonyOS SDK** | HarmonyOS SDK (API 26) from DevEco Studio or Command Line Tools (NDK, `ohpm`, `hvigor`, Node.js, JBR) |
| **Go** | Go 1.24+ for cross-compiling Mihomo core (`libmeta.so`) |
| **Rust** | With `aarch64-unknown-linux-ohos` target for `libcode_forge.so` |
| **Python 3** | Build and release automation scripts (Linux and Windows) |

### Fetch Bundled Assets

Geo databases and rule bundles (`geoip.metadb`, `GeoSite.dat`, `ASN.mmdb`, `BundleMRS.7z`, `zash.zip`) are excluded from Git and must be fetched before building:

```bash
dart run setup.dart assets --force
```

### One-Command HAP Build

```bash
python3 scripts/build_ohos.py                 # Unsigned release HAP (injects APP_ENV=stable)
python3 scripts/build_ohos.py --debug         # Debug HAP (injects extensionProcessMode)
python3 scripts/build_ohos.py --app-env pre   # Pre-release build (displays PRE badge)
python3 scripts/build_ohos.py --sign          # Sign using local signingConfigs in ohos/build-profile.json5
python3 scripts/build_ohos.py --version-code 2026122401  # Temporary versionCode override (restored after build)
```

Output is written to `build/ohos/hap/entry-default-unsigned.hap`. The script synchronizes versions from `pubspec.yaml` to `ohos/AppScope/app.json5`, temporarily applies `ohos/pubspec_overrides.yaml`, gzip-compresses geo databases inside the HAP (~5.5 MiB savings, decompressed transparently on first launch), and verifies `APP_ENV=stable`, `libapp.so`, absence of `kernel_blob.bin`, icon tree-shaking, and bundled assets.

> [!IMPORTANT]
> **Single-pass packaging requirement**: `flutter build hap` passes dart-defines to hvigor via `-p DART_DEFINES=<base64>`.
> Running `devecocli build` or `hvigorw assembleHap` afterwards re-runs `flutter assemble` without `DART_DEFINES`, overwriting the AOT snapshot with `isPre=true`.

### Rebuilding Native Libraries & Icons

Whenever upstream updates `core/` or `plugins/code_forge/rust/`, rebuild the native shared libraries:

```bash
python3 scripts/build_native.py              # Build both libcode_forge.so and libmeta.so
python3 scripts/build_native.py --go-only    # Build Go core (libmeta.so) only
python3 scripts/build_native.py --rust-only  # Build Rust engine (libcode_forge.so) only
```

Regenerate HarmonyOS icons from Android vector sources (requires `rsvg-convert` and `Pillow`):

```bash
python3 scripts/gen_ohos_icon.py
```

### Generating Release Artifacts

```bash
python3 scripts/release_ohos.py
```

Validates the unsigned HAP (rejecting any artifact containing a signing profile) and outputs the versioned HAP, `.sha256` checksum, and rendered release note under `build/ohos/hap/`. See [docs/release_process_ohos.md](../docs/release_process_ohos.md) for full details.

## Architecture & Adaptations

### Key Platform Adaptations

- **Abstract-namespace Unix socket TUN handover**: Release VPN extensions run in an isolated `vpn_isolate_hap` SELinux domain where file-backed Unix sockets return `EACCES`. Handover uses a Linux abstract-namespace socket (`@bettbox_tun_<token>`) with a 128-bit `Random.secure()` token, bounded non-blocking `connect + poll` `SCM_RIGHTS` delivery from C++, and `SO_PEERCRED` UID verification in Go.
- **Dialog & lifecycle compatibility**: `CommonDialog` explicitly sets `scrollable: false` to counter `flutter_ohos`'s default `scrollable: true`; `EntryAbility` calls `super` in `onForeground`/`onBackground` to keep Flutter rendering active.
- **Continuous-task keep-alive & VPN state sync**: Requested from `UIAbility` before VPN startup under the Stage model. `dataTransfer` mode reuses the task `notificationId` to send periodic system proxy live-view progress updates (`1..99` loop) to avoid the 10-minute idle cancellation timeout. Cancel listeners trigger fast re-application (budget reset on success and foreground return), `onForeground` restores missing tasks, and a 30s watchdog provides fallback. VPN extension events carry a `sessionId` for race-free restarts, and `BEARER_VPN` interface monitoring reconciles silent drops. `taskKeeping` requires the `ohos.permission.KEEP_BACKGROUND_RUNNING_SYSTEM` ACL permission.
- **Typography fallback**: Explicitly targets `HarmonyOS Sans` when bundled font override is off, and places `assets/fonts/SpaceFix.ttf` (`U+0020`) first in `fontFamilyFallback` so ASCII digits and spaces are not picked up by the system emoji font.
- **Core & security hardening**: Go overlay injects HarmonyOS CA paths and musl `dlopen` TLS patches; system DNS resolver uses `atomic.Pointer`; CommonEvents restrict publisher/subscriber bundle names; file picker and external/deep links enforce path-traversal and `http`/`https` allowlist checks.
- **Single-ABI packaging**: Ships `arm64-v8a` only.

### Directory Layout (HarmonyOS)

```text
ohos/                                   # HarmonyOS Stage-model project
  AppScope/app.json5                    # App metadata & version (synced by build script)
  entry/src/main/ets/
    entryability/EntryAbility.ets       # Main ability & deep-link dispatch
    vpnability/BettboxVpnAbility.ets    # VPN extension (vNIC setup & TUN fd handover)
    plugins/VpnPlugin.ets               # VPN channel, network info & system DNS
    plugins/AppPlugin.ets               # Continuous tasks, scanner, file picker & URLs
  entry/src/main/cpp/entry.cpp          # Native SCM_RIGHTS fd delivery
core/
  lib_ohos.go                           # HarmonyOS CGo entry & abstract socket TUN bridge
  Clash.Meta/dns/patch_ohos.go          # HarmonyOS system DNS resolver adapter
scripts/
  build_ohos.py                         # One-command HAP build & verification
  build_native.py                       # Go core + Rust engine cross-compilation
  ohos_build.py                         # Go OHOS overlay & TLS relocation check
  release_ohos.py                       # Release verification, naming, checksum & notes
  gen_ohos_icon.py                      # HarmonyOS icon generator
docs/
  commit_conventions.md                 # Commit & documentation writing conventions
  release_process_ohos.md               # Release process & artifact naming rules
```

## Known Limitations

- **Per-app routing & process attribution**: Third-party apps cannot enumerate installed packages on HarmonyOS, and `uid -> package` resolution is not wired into the core; `PROCESS-NAME` / `PROCESS-PATH` rules do not match and connection rows omit app names/icons.
- **System HTTP proxy & system-wide DNS**: HarmonyOS exposes no system HTTP proxy or system DNS override API; proxy-bypass UI items are hidden and clients needing an HTTP/SOCKS5 proxy must point to `127.0.0.1:<mixed-port>`.
- **Unavailable OS integrations**: Persistent speed notifications, launcher shortcuts, and battery-optimization whitelisting remain hidden.
- **Smart auto-stop**: Stops/restarts the full VPN tunnel on HarmonyOS.
- **Unsigned distribution**: No signed packages or certificates are distributed; sign artifacts yourself before installing.

## Maintainers & Contributing

### Branch Model

| Branch / Tag | Purpose |
| --- | --- |
| `main` | Fast-forward mirror of upstream [appshubcc/Bettbox](https://github.com/appshubcc/Bettbox) releases |
| `ohos-port` (remote public branch) | Sanitized release branch appending one anonymous snapshot per release |
| `ohos-vX.Y.Z` | HarmonyOS release tag aligned with upstream `vX.Y.Z` |

### Specifications

- Changelog: [CHANGELOG.md](../CHANGELOG.md) (Keep a Changelog 1.1.0 & SemVer 2.0.0)
- Writing conventions: [docs/commit_conventions.md](../docs/commit_conventions.md)
- Release process: [docs/release_process_ohos.md](../docs/release_process_ohos.md)

Ensure all commits and documentation exclude local paths, usernames, device models/serials, and testing chatter.

## Acknowledgements & License

- Upstream project: [appshubcc/Bettbox](https://github.com/appshubcc/Bettbox) (Flutter + Mihomo core).
- License: **GNU General Public License v3.0 (GPL-3.0)** — see [LICENSE](../LICENSE).
- Disclaimer: Read [DISCLAIMER_en.md](../DISCLAIMER_en.md) (中文: [DISCLAIMER.md](../DISCLAIMER.md)) before using or redistributing this software.
