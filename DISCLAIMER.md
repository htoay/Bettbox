# 免责声明 / Disclaimer

**本项目（Bettbox 鸿蒙移植分支）仅供学习、研究与合法的网络技术调试使用。**
**English version: [DISCLAIMER_en.md](DISCLAIMER_en.md)**
**This project (the HarmonyOS port of Bettbox) is provided for learning, research and lawful
network debugging purposes only.**

---

## 1. 非官方移植，无关联与背书

本仓库是 [appshubcc/Bettbox](https://github.com/appshubcc/Bettbox) 的**第三方鸿蒙（HarmonyOS NEXT /
OpenHarmony）移植分支**，由社区维护者独立开发。

- 与上游项目作者、华为技术有限公司及任何网络服务提供商**均无隶属、合作、赞助或背书关系**；
- 本分支不代表上游立场，上游亦不对本分支的功能、安全性与合规性负责；
- “Bettbox”“HarmonyOS”“OpenHarmony”等名称与商标归各自权利人所有，本项目仅作事实性指称。

## 2. 使用目的与合规责任（重要）

本软件是通用的网络代理客户端，**本身不提供任何代理/翻墙服务、节点、订阅或带宽**。
所有服务器地址、订阅链接与配置均由使用者自行提供。

使用者**必须自行确认并承担**：

1. 遵守所在国家/地区及使用地的**全部适用法律法规**，包括但不限于电信、网络安全、
   数据与个人信息保护、密码与进出口管制等规定；
2. 不将本软件用于任何违法用途，包括但不限于未经授权的访问、规避法定监管、
   侵害他人合法权益、传播违法信息等；
3. 遵守所用网络服务提供商、运营商、企业或学校的服务条款与内部规定；
4. 自行判断跨境数据传输、加密通信等行为的合法性与合规性要求
   （部分国家/地区对加密与代理工具有专门限制或申报要求）。

**是否使用、以及在何种场景下使用本软件，完全由使用者自行决定并自负全部责任。
若你不确定自己的使用场景是否合法，请立即停止使用。**

## 3. 无担保

本软件按 **“现状（AS IS）”** 提供，不附带任何明示或暗示的担保，包括但不限于对
**适销性、特定用途适用性、权利无瑕疵及不侵权**的担保。存在以下风险，使用者需自行评估：

- 软件可能存在缺陷、导致网络中断、连接失败、配置或数据丢失；
- 使用代理可能被目标服务识别或限制，亦可能违反该服务的使用条款；
- 本仓库的适配结论基于特定设备与系统环境，**不保证在其他
  设备、系统版本或网络环境下同样有效**。

## 4. 责任限制

在适用法律允许的最大范围内，**本项目的作者与贡献者对因使用或无法使用本软件
而产生的任何直接、间接、附带、特殊、惩罚性或后果性损失（包括但不限于利润损失、
数据丢失、业务中断、设备损坏、法律责任或第三方索赔）均不承担任何责任**，
无论其基于合同、侵权或其他任何理论，即使已被告知该等损失的可能性。

## 5. 隐私与数据

- 本移植分支**不新增任何遥测、统计或用户数据上传**；
- 代理配置、订阅、日志与缓存均保存在**使用者本机**（应用沙箱内），卸载即清除；
- 应用会在**本机**读取系统网络信息（DNS、地址、网关）用于代理与保活，不会外发；
- 上游代码或第三方 SDK 若含网络请求（如版本检查、订阅更新），其行为以其各自声明为准；
- 请注意：**代理服务端、订阅提供方仍可看到你的网络元数据**，请自行评估其可信度。

## 6. 许可证

本项目沿用上游的 **GNU General Public License v3.0（GPL-3.0）**，详见 [LICENSE](LICENSE)。

- 你可以自由使用、修改与再分发，但**衍生作品必须以相同许可证开源**并提供完整源码；
- 分发时须保留版权声明与许可证文本，且**不得附加任何额外限制**；
- 因本软件不提供任何担保（见 GPL-3.0 第 15、16 条），本免责声明与之一致。

## 7. 分发与签名

- 本仓库**不提供已签名的应用包或开发者证书**；
- 发行页仅提供未签名 HAP，**仅供自行签名与测试**；由使用者自行完成签名与安装，
  并自行承担由此产生的全部后果；
- 请勿将本软件用于商业分发或声称其为官方版本。

## 8. 变更与联系

本免责声明可能随项目更新而调整，恕不另行通知；以本仓库最新版本为准。
如有疑问或发现合规问题，请通过本仓库的 Issues 反馈。

---

### English Summary

This is an **unofficial, community-maintained HarmonyOS port** of Bettbox, with **no affiliation
with, endorsement by, or support from** the upstream project, Huawei, or any service provider.
It is a generic proxy client and **provides no proxy service, servers or subscriptions**.

It is provided **"AS IS", without warranty of any kind**, under **GPL-3.0**. You are solely
responsible for ensuring that your use complies with all applicable laws and regulations in your
jurisdiction and with any service terms you are subject to. The authors and contributors accept
**no liability** for any damages or legal consequences arising from the use of this software.
No signed binaries are distributed here; build and sign it yourself for testing.
