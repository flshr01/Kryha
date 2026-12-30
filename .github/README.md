# Kryha 2.0.1

Android kernel for the POCO F6 and Redmi Turbo 3 (`peridot`, Snapdragon 8s Gen 3).

**Kernel release** `6.12.123-android16-7-Kryha-v2.0.1` · 4 KiB pages · strict Clang CFI · RCU Lazy

Based on [Android Common Kernel android16-6.12](https://android.googlesource.com/kernel/common/+/c3107f4a076a1f825f2e38c89df5769144ad493a) (`6.12.123`) with SM8635 driver and device-tree sources from [redzrush101](https://github.com/redzrush101/android_kernel_xiaomi_sm8635/tree/f778406c0e5379dc8491e2298767c47a30816488). Standard Qualcomm WALT scheduler without ROM-specific profile hooks.

| Branch | Tag | Use |
| --- | --- | --- |
| [kryha-6.12](https://github.com/flshr01/Kryha/tree/kryha-6.12) | [v2.0.1](https://github.com/flshr01/Kryha/tree/v2.0.1) | Clean 6.12.123 base for other ROMs. Standard WALT, no KProfiles. |
| [penguinos-6.12](https://github.com/flshr01/Kryha/tree/penguinos-6.12) | [v2.0.1-penguinos](https://github.com/flshr01/Kryha/tree/v2.0.1-penguinos) | Release sources for PenguinOS 17.1.1 (adds WALT KProfiles + release checksums). |
| [kryha-6.1](https://github.com/flshr01/Kryha/tree/kryha-6.1) | [v1.0](https://github.com/flshr01/Kryha/tree/v1.0) | Previous 6.1.194 LTS base. |
| [penguinos](https://github.com/flshr01/Kryha/tree/penguinos) | [v1.0-penguinos](https://github.com/flshr01/Kryha/tree/v1.0-penguinos) | Previous 6.1.194 PenguinOS release sources. |

## Changes

- Rebased onto ACK `android16-6.12` (`6.12.123`) with 4 KiB pages, strict Clang CFI (`CONFIG_CFI_PERMISSIVE` unset), and `CONFIG_RCU_LAZY` enabled by default.
- Allowed Thermal HAL `trip_point_*_hyst` writes strictly on `passive` OF trips while keeping `critical` hysteresis read-only (`0444`).
- Fixed USB FunctionFS ep0 unlock-before-reset ordering and USB-IPA `cnoc_main` routing.
- Updated SM8635 camera, EVA and VIDC drivers (H.264/HEVC encoding, AV1 decoding), QCA6750 Wi-Fi 6 / RMNET, Qualcomm GLINK zero-copy, QTI charger and AW86927 haptic brake-pattern parsing.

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
