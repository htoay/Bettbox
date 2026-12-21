# Disclaimer

**This project (the HarmonyOS port of Bettbox) is provided for learning, research and lawful
network debugging purposes only.**

> 中文版见 [DISCLAIMER.md](DISCLAIMER.md)

---

## 1. Unofficial Port; No Affiliation or Endorsement

This repository is a **third-party HarmonyOS NEXT / OpenHarmony port** of
[appshubcc/Bettbox](https://github.com/appshubcc/Bettbox), independently maintained by community
contributors.

- It has **no affiliation, partnership, sponsorship or endorsement** relationship with the
  upstream project or its authors, with Huawei Technologies Co., Ltd., or with any network
  service provider.
- This port does not represent the position of the upstream project, and the upstream project is
  not responsible for this port's functionality, security or compliance.
- Names and trademarks such as "Bettbox", "HarmonyOS" and "OpenHarmony" belong to their respective
  owners and are used here for factual reference only.

## 2. Purpose of Use and Compliance Responsibility (Important)

This software is a **generic proxy client**. It **does not provide any proxy service, server, node,
subscription or bandwidth**. Every server address, subscription link and configuration is supplied
by the user.

**You, the user, are solely responsible for ensuring and verifying that:**

1. Your use complies with **all applicable laws and regulations** in your country/region and at
   your place of use, including but not limited to telecommunications, cybersecurity, data and
   personal-information protection, cryptography, and import/export control rules;
2. You do not use this software for any unlawful purpose, including but not limited to
   unauthorized access, circumventing legally mandated supervision, infringing the rights of
   others, or distributing unlawful content;
3. You comply with the terms of service and internal policies of any network provider, carrier,
   employer or educational institution you are subject to;
4. You independently assess the legality and compliance requirements of cross-border data
   transfer and encrypted communications (some countries/regions impose specific restrictions or
   filing requirements on encryption and proxy tools).

**Whether and how you use this software is entirely your own decision and your own
responsibility. If you are unsure whether your intended use is lawful, stop using it
immediately.**

## 3. No Warranty

This software is provided **"AS IS"**, without warranty of any kind, express or implied, including
but not limited to the warranties of **merchantability, fitness for a particular purpose, title and
non-infringement**. You must assess the following risks yourself:

- The software may contain defects and may cause network interruption, connection failures, or
  loss of configuration or data;
- Using a proxy may be detected or restricted by target services, and may violate their terms;
- Compatibility conclusions in this repository are based on specific devices and OS versions, and
  **are not guaranteed to hold on other devices, OS versions or networks**.

## 4. Limitation of Liability

To the maximum extent permitted by applicable law, **the authors and contributors of this project
accept no liability whatsoever** for any direct, indirect, incidental, special, punitive or
consequential damages (including but not limited to loss of profit, loss of data, business
interruption, device damage, legal liability or third-party claims) arising out of or related to
the use of, or inability to use, this software, whether based on contract, tort or any other
theory, even if advised of the possibility of such damages.

## 5. Privacy and Data

- This port **adds no telemetry, analytics or user-data uploads**;
- Proxy configuration, subscriptions, logs and caches are stored **locally on your device**
  (inside the application sandbox) and are removed when the application is uninstalled;
- The application reads system network information (DNS servers, addresses, gateways) **locally**
  for proxying and keep-alive purposes; this information is not transmitted;
- Upstream code or third-party SDKs may perform network requests (for example version checks or
  subscription updates); their behaviour is governed by their own notices;
- Note that **your proxy server and subscription provider can still observe your network
  metadata** — assess their trustworthiness yourself.

## 6. License

This project follows the upstream **GNU General Public License v3.0 (GPL-3.0)**; see
[LICENSE](LICENSE).

- You may use, modify and redistribute it freely, but **derivative works must be released under
  the same license with complete source code**;
- When distributing, you must retain copyright notices and the license text and **may not impose
  any further restrictions**;
- This software comes with no warranty, consistent with sections 15 and 16 of GPL-3.0, and with
  this disclaimer.

## 7. Distribution and Signing

- This repository does **not** distribute signed application packages or signing certificates;
- Release artifacts are unsigned HAP files intended **for self-signing and testing only**; you sign
  and install them yourself and bear all consequences of doing so;
- Do not use this software for commercial distribution or present it as an official build.

## 8. Changes and Contact

This disclaimer may be updated as the project evolves, without separate notice; the latest version
in this repository prevails. For questions or compliance concerns, please open an issue in this
repository.
