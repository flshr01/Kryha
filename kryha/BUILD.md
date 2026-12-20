# Building Kryha for peridot

Use a Linux x86_64 host with Git, GNU Make, GCC, bc, bison, flex, Python 3.9+,
OpenSSL, libelf and OpenSSL headers, kmod, Android Clang `r547379` and pahole 1.25.
Put Clang, LLVM and pahole on `PATH`. Set `JOBS` to limit parallel builds.

The device trees use the kernel's `dtc`, the Android overlay tools and
`mkdtimg` / `ufdt_apply_overlay` from [AOSP libufdt](https://android.googlesource.com/platform/prebuilts/misc/+/6e84ee6ddafe39d475876c511a516dbc9f2f19a6/linux-x86/libufdt/).
Keep the kernel's `fdtoverlay` off `PATH`. It changes the node order.

## Build

Start in an empty workspace with `ANDROID_BUILD_TOP` pointing to the Android source tree.

```sh
git clone --depth 1 -b v1.0-penguinos https://github.com/flshr01/Kryha.git sm8635
git init -q dtc-src
git -C dtc-src fetch --depth=1 https://github.com/Project-PenguinOS/external_dtc.git d6156ad79381fa89d1edfec49ed2ae56e274f3d9
git -C dtc-src switch --detach FETCH_HEAD
make -C dtc-src NO_PYTHON=1 EXTRA_CFLAGS='-std=gnu17 -Wno-error=sign-compare' fdtget fdtput fdtoverlay fdtoverlaymerge
export PATH="$PWD/dtc-src:$ANDROID_BUILD_TOP/prebuilts/misc/linux-x86/libufdt:$PATH"
export LD_LIBRARY_PATH="$PWD/dtc-src/libfdt${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export DTC_EXT="$ANDROID_BUILD_TOP/prebuilts/misc/linux-x86/dtc/dtc"

sm8635/kryha/prepare.sh
sm8635/kryha/build.sh
sm8635/kryha/modules.sh
sm8635/kryha/dtbs.sh
python3 sm8635/kryha/stage.py out/pineapple-kernel
```

[prepare.sh](prepare.sh) checks out the following trees next to `sm8635`, applies
the [patches](patches) and checks the resulting Git tree IDs.

- [sm8635-modules](https://github.com/LineageOS/android_kernel_xiaomi_sm8635-modules/tree/3f05dcf5fc90e38a2a8bc941ff1c5442e52038e6) — `modules.patch` includes touch-r2 and WLAN REO. RMNET1 and Goodix v2 follow. WALT and QTI charger sources live in the kernel tree.
- [sm8635-devicetrees](https://github.com/LineageOS/android_kernel_xiaomi_sm8635-devicetrees/tree/d4c946acbfe6d6dcf51e46d4f01df610bfb12ab9) — RCU after boot and the cliffs GPU table. [techpack.order](techpack.order) pins all 215 inputs to the DT merger.

[peridot.config](peridot.config) is the complete release `.config`. The build
compares it with the result of `olddefconfig`. The release version and module
SCM suffix are kept even when the Git checkout changes.

## Outputs

[stage.py](stage.py) creates a new directory. It copies the kernel, symbol
files and device trees, signs the selected modules with the local build key
and generates the module indexes. The [load lists](modules) select 447 of
461 modules across the vendor ramdisk (308), vendor DLKM (282) and system
DLKM (60). The ROM supplies its existing Android.bp and exported headers.

## Verify the distributed files

[release.sha256](release.sha256) covers the PenguinOS 17.1.1 kernel artifacts
in `device/qcom/pineapple-kernel` before Android image packaging. Run from
the Android source root with `KRYHA` set to the absolute path of `sm8635`.

```sh
(cd device/qcom/pineapple-kernel && sha256sum -c "$KRYHA/kryha/release.sha256")
"$KRYHA/scripts/extract-ikconfig" device/qcom/pineapple-kernel/Image | cmp - "$KRYHA/kryha/peridot.config"
```

Independent builds generate their own signing key. The embedded certificate,
module signatures and path-dependent build IDs can change the hashes.
For a comparison build, set `KRYHA_PUBLIC_CERT` to the release public certificate
in PEM format before the build and pass `--unsigned` to `stage.py`. Compare
module payloads separately from their appended signatures.
