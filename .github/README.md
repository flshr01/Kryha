# Kryha 1.0 · PenguinOS 17.1.1

POCO F6 / Redmi Turbo 3 (`peridot`) · `6.1.194-Kryha-v1.0`

| Branch | Tag | Use |
| --- | --- | --- |
| [kryha-6.1](https://github.com/flshr01/Kryha/tree/kryha-6.1) | [v1.0](https://github.com/flshr01/Kryha/tree/v1.0) | Base for other ROMs. Stock GPU levels, standard WALT, no peridot memory counters. |
| [penguinos](https://github.com/flshr01/Kryha/tree/penguinos) | [v1.0-penguinos](https://github.com/flshr01/Kryha/tree/v1.0-penguinos) | Release sources for PenguinOS 17.1.1, GMS and Vanilla. |

## PenguinOS changes

- WALT implements the KProfiles interface at `/sys/kernel/kprofiles/kp_mode`.
- CMA allocation changes and memory counters at `/proc/peridot_mm`.
- Goodix firmware error handling v2, touch resume fixes, RMNET suspend fixes, WLAN REO and QTI charger changes.
- Normal RCU grace periods after boot on both SoCs. The Clover GPU voltage curve applies to `cliffs` only. `cliffs7` keeps stock levels.

[Build instructions](../kryha/BUILD.md) · [Release config](../kryha/peridot.config) · [Patches](../kryha/patches) · [Release checksums](../kryha/release.sha256)

## Credits and license

Based on [LineageOS SM8635](https://github.com/LineageOS/android_kernel_xiaomi_sm8635/tree/3e8a8881854c15081e8704a8d3c5c829a273e1f4) and [Android 14 LTS](https://android.googlesource.com/kernel/common/+/56ad3316d796018d71ae69bde83a51b3cce4c61e). Thanks to Linux and Android kernel contributors, Qualcomm, Xiaomi and the peridot maintainers.

- [Lazy RCU fix](https://kernel.googlesource.com/pub/scm/linux/kernel/git/next/linux-next/+/8d6902373fdc3d48de46178d6bd3defe33f8de6e) by Chris Wiseman.
- [RCU after boot](../kryha/patches/rcu-after-boot.patch) and [GPU levels](https://github.com/peridot-resources/android_kernel_xiaomi_sm8635-devicetrees/commit/a368aa25561d5ac07ad8d899f070b85697dadca1) by Farrukh Seyer Hasan, The Clover Project / peridot-resources.
- [KProfiles](https://github.com/beakthoven/Kprofiles) userspace interface, implemented here for WALT.

Linux kernel under [GPLv2](../COPYING). Individual files retain their original license notices.
