# Kryha 2.0.1 · PenguinOS 17.1.1

POCO F6 / Redmi Turbo 3 (`peridot`) · `6.12.123-android16-7-Kryha-v2.0.1` · 4 KiB pages · strict Clang CFI · RCU Lazy

| Branch | Tag | Use |
| --- | --- | --- |
| [kryha-6.12](https://github.com/flshr01/Kryha/tree/kryha-6.12) | [v2.0.1](https://github.com/flshr01/Kryha/tree/v2.0.1) | Clean 6.12.123 base for other ROMs. Standard WALT, no KProfiles. |
| [penguinos-6.12](https://github.com/flshr01/Kryha/tree/penguinos-6.12) | [v2.0.1-penguinos](https://github.com/flshr01/Kryha/tree/v2.0.1-penguinos) | Exact release sources for PenguinOS 17.1.1 Celerity (GMS 1910 & Vanilla 2000). |
| [kryha-6.1](https://github.com/flshr01/Kryha/tree/kryha-6.1) | [v1.0](https://github.com/flshr01/Kryha/tree/v1.0) | Previous 6.1.194 LTS base. |
| [penguinos](https://github.com/flshr01/Kryha/tree/penguinos) | [v1.0-penguinos](https://github.com/flshr01/Kryha/tree/v1.0-penguinos) | Previous 6.1.194 PenguinOS release sources. |

## PenguinOS changes over v2.0.1

- WALT implements the [KProfiles](https://github.com/beakthoven/Kprofiles) userspace interface at `/sys/kernel/kprofiles/kp_mode` (modes 0–3 for Takt).
- `kryha/dtbs.sh` appends the release AVB footer to the raw DTBO.
- `kryha/release.sha256` pins all shipped kernel prebuilt files before ROM packaging.
- Core kernel tree (`Image`) and `kryha/peridot.config` are identical to `kryha-6.12`.

[Build instructions](../kryha/BUILD.md) · [Release config](../kryha/peridot.config) · [Patch series](../kryha/series) · [Release checksums](../kryha/release.sha256)

## Credits and license

Based on [Android Common Kernel android16-6.12](https://android.googlesource.com/kernel/common/+/c3107f4a076a1f825f2e38c89df5769144ad493a) and [redzrush101 SM8635 6.12](https://github.com/redzrush101/android_kernel_xiaomi_sm8635/tree/f778406c0e5379dc8491e2298767c47a30816488) ([devicetrees](https://github.com/redzrush101/android_kernel_xiaomi_sm8635-devicetrees/tree/7a3f83e256a6f6bc30ebb59ab88dd26da78eb772)). Thanks to Linux and Android kernel contributors, Qualcomm, Xiaomi, LineageOS and the peridot maintainers.

- [KProfiles](https://github.com/beakthoven/Kprofiles) userspace interface, implemented here for WALT.

Linux kernel under [GPLv2](../COPYING). Individual files retain their original license notices.
