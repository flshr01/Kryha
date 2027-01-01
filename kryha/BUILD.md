# Building Kryha for peridot

Use Linux x86_64 with Git, GNU Make, GCC, bc, bison, flex, Python 3.9+,
OpenSSL, libelf, libdw and their headers. Put Android Clang r536225, LLVM,
Rust 1.82.0.p2, bindgen 0.69.5 and pahole 1.25 on PATH.
Set LIBCLANG_PATH to Clang's lib directory and JOBS to limit parallel builds.

Put AOSP avbtool 1.4.0 on PATH.
Start in an empty directory. Set ANDROID_BUILD_TOP to the Android source tree.

```sh
git clone --depth 1 -b v2.0.3-penguinos https://github.com/flshr01/Kryha.git sm8635
git init -q dtc-src
git -C dtc-src fetch --depth=1 https://github.com/Project-PenguinOS/external_dtc.git d6156ad79381fa89d1edfec49ed2ae56e274f3d9
git -C dtc-src switch --detach FETCH_HEAD
make -C dtc-src NO_PYTHON=1 EXTRA_CFLAGS='-std=gnu17 -Wno-error=sign-compare' fdtget fdtput fdtoverlay fdtoverlaymerge
export PATH="$PWD/dtc-src:$ANDROID_BUILD_TOP/prebuilts/misc/linux-x86/libufdt:$PATH"
export LD_LIBRARY_PATH="$PWD/dtc-src/libfdt${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"

sm8635/kryha/prepare.sh
sm8635/kryha/build.sh
sm8635/kryha/modules.sh
sm8635/kryha/dtbs.sh
python3 sm8635/kryha/stage.py out/pineapple-kernel
```

[prepare.sh](prepare.sh) fetches the [drivers](https://github.com/redzrush101/android_kernel_xiaomi_sm8635/tree/f778406c0e5379dc8491e2298767c47a30816488/soc-repo)
and [device trees](https://github.com/redzrush101/android_kernel_xiaomi_sm8635-devicetrees/tree/7a3f83e256a6f6bc30ebb59ab88dd26da78eb772).
It copies the [ports](ports), applies [series](series) in order and checks
both source manifests.
[build.sh](build.sh) checks the full [config](peridot.config) and kernel release.
[techpack.order](techpack.order) pins all 215 inputs to the DT merger.

[stage.py](stage.py) signs 362 modules with the local build key and copies
them to the [planned partitions](modules/plan.json). It also copies patches
0062 through 0067 and 0069 through 0073 to `patches/` in the output directory.
Pass `--rom DIR` to copy Android.bp and kernel-headers from an existing
pineapple-kernel tree.

## PenguinOS 17.1.1

This branch adds the [KProfiles](https://github.com/beakthoven/Kprofiles)
interface to WALT on top of [v2.0.3](https://github.com/flshr01/Kryha/tree/v2.0.3).
Takt writes modes 0–3 to `/sys/kernel/kprofiles/kp_mode`.
The kernel tree and config are unchanged.
[dtbs.sh](dtbs.sh) adds the release AVB footer to the raw DTBO.
[release.sha256](release.sha256) covers the shipped files before ROM packaging.

```sh
KRYHA=$PWD/sm8635
(cd "$ANDROID_BUILD_TOP/device/qcom/pineapple-kernel" && sha256sum -c "$KRYHA/kryha/release.sha256")
```

Local signing keys change the embedded certificate and module signatures.
