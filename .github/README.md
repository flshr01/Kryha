# Kryha 2.0.2

Android kernel for the POCO F6 and Redmi Turbo 3 (`peridot`, Snapdragon 8s Gen 3).

**Kernel release** `6.12.123-android16-7-Kryha-v2.0.2` · 4 KiB pages · strict Clang CFI · RCU Lazy

Based on [Android Common Kernel android16-6.12](https://android.googlesource.com/kernel/common/+/c3107f4a076a1f825f2e38c89df5769144ad493a) (`6.12.123`) with SM8635 driver and device-tree sources from [redzrush101](https://github.com/redzrush101/android_kernel_xiaomi_sm8635/tree/f778406c0e5379dc8491e2298767c47a30816488). Standard Qualcomm WALT scheduler without ROM-specific profile hooks.

| Branch | Tag | Use |
| --- | --- | --- |
| [kryha-6.12](https://github.com/flshr01/Kryha/tree/kryha-6.12) | [v2.0.2](https://github.com/flshr01/Kryha/tree/v2.0.2) | Clean 6.12.123 base for other ROMs. Standard WALT, no KProfiles. |
| [penguinos-6.12](https://github.com/flshr01/Kryha/tree/penguinos-6.12) | [v2.0.2-penguinos](https://github.com/flshr01/Kryha/tree/v2.0.2-penguinos) | Release sources for PenguinOS 17.1.1 (adds WALT KProfiles + release checksums). |
| [kryha-6.1](https://github.com/flshr01/Kryha/tree/kryha-6.1) | [v1.0](https://github.com/flshr01/Kryha/tree/v1.0) | Previous 6.1.194 LTS base. |
| [penguinos](https://github.com/flshr01/Kryha/tree/penguinos) | [v1.0-penguinos](https://github.com/flshr01/Kryha/tree/v1.0-penguinos) | Previous 6.1.194 PenguinOS release sources. |

## Changes in 2.0.2

- Connect the FSA4480 mux to UCSI and fix probe and detach races.
- Set up three DWC3 interrupters and track USB audio streams across QMI disconnects.
- Update the 5 GHz Wi-Fi rules for Indonesia (`ID`) on QCA6750.
- Count each FourSemi FS19xx amp on the shared DAI before registering the sound card.

## Build

See [kryha/BUILD.md](../kryha/BUILD.md) for the exact toolchain and build steps.

```sh
git clone --depth 1 -b kryha-6.12 https://github.com/flshr01/Kryha.git sm8635
sm8635/kryha/prepare.sh
sm8635/kryha/build.sh
sm8635/kryha/modules.sh
sm8635/kryha/dtbs.sh
python3 sm8635/kryha/stage.py out/pineapple-kernel
```

[Build instructions](../kryha/BUILD.md) · [Release config](../kryha/peridot.config) · [Patch series](../kryha/series)

## Credits and license

Linux and Android Common Kernel contributors, [redzrush101](https://github.com/redzrush101/android_kernel_xiaomi_sm8635) (SM8635 6.12 drivers and [devicetrees](https://github.com/redzrush101/android_kernel_xiaomi_sm8635-devicetrees)), Qualcomm, Xiaomi, LineageOS and the peridot maintainers.

Linux kernel under [GPLv2](../COPYING). Individual files retain their original license notices. · [ACK contribution guide](../README.md)
