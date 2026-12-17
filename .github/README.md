# Kryha 1.0

Android kernel for the POCO F6 and Redmi Turbo 3 (`peridot`, Snapdragon 8s Gen 3).

**Kernel release** `6.1.194-Kryha-v1.0` · **Status** Build tested. Device testing pending.

Based on [LineageOS SM8635](https://github.com/LineageOS/android_kernel_xiaomi_sm8635/tree/3e8a8881854c15081e8704a8d3c5c829a273e1f4) and [Android 14 LTS](https://android.googlesource.com/kernel/common/+/56ad3316d796018d71ae69bde83a51b3cce4c61e). Uses the standard Qualcomm WALT scheduler and stock GPU power levels.

## Changes

- Fall back to the regular page allocator when a redirected CMA allocation fails.
- Keep pending RCU timers intact when another CPU queues a lazy wakeup. Switch to normal grace periods after boot.
- Avoid a redundant RMNET flow control request during suspend.
- Restore pending Goodix gestures when SPI resumes or suspend is cancelled.
- Fix error handling in the Qualcomm SPI, interconnect, QRTR and charger drivers.

## Build

Use a Linux x86_64 host with an ARM64 kernel build environment. The build was tested with Android Clang `r547379` and pahole 1.25. Put the LLVM tools and pahole on your PATH. You also need GNU Make, bc, bison, flex, Python 3, OpenSSL and the development headers for OpenSSL and libelf.

```sh
git clone --depth 1 -b v1.0 https://github.com/flshr01/Kryha.git sm8635
cd sm8635
./kryha/prepare.sh
./kryha/build.sh
./kryha/modules.sh
```

The [setup script](../kryha/prepare.sh) fetches pinned copies of the [device trees](https://github.com/LineageOS/android_kernel_xiaomi_sm8635-devicetrees/tree/d4c946acbfe6d6dcf51e46d4f01df610bfb12ab9) and [drivers](https://github.com/LineageOS/android_kernel_xiaomi_sm8635-modules/tree/3f05dcf5fc90e38a2a8bc941ff1c5442e52038e6) alongside `sm8635`. Keep these directory names. Set `JOBS` to limit parallel builds.

| Output | Path from the kernel tree |
| --- | --- |
| Image | `../out/sm8635/arch/arm64/boot/Image` |
| Device trees | `../out/sm8635/arch/arm64/boot/dts/vendor/qcom/` |
| Staged modules | `../out/staging/lib/modules/6.1.194-Kryha-v1.0/` |

This tag contains source code only. ROM integration requires matching modules, signing and device-specific image packaging.

## Credits

Linux and Android kernel contributors, LineageOS, Qualcomm, Xiaomi and the peridot maintainers. The lazy RCU change adapts [Chris Wiseman’s fix](https://kernel.googlesource.com/pub/scm/linux/kernel/git/next/linux-next/+/8d6902373fdc3d48de46178d6bd3defe33f8de6e). The [RCU boot change](../kryha/patches/rcu-after-boot.patch) is by Farrukh Seyer Hasan.

[Kernel license](../COPYING) · [Android common kernel contribution guide](../README.md)
