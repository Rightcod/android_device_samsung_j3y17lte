# Android 17 / crDroid 17 Device Tree for Samsung Galaxy J3 2017 (SM-J330F / j3y17lte)

- **SoC**: Exynos 7570 (Quad Cortex-A53) + Mali-T720 MP1 (`kbase r29p0`)
- **Architecture**: `arm64-v8a` primary + `armeabi-v7a` 2nd-arch (`zygote64_32`) for legacy stock 32-bit binderized HIDL HALs
- **64-bit GPU**: Mesa Panfrost (`GLES 2.0`) over `libdrm-kbase` + MIT `gralloc.exynos7570` (`64-bit` mapper) paired with stock 32-bit `allocator@2.0` + `composer@2.1`
- **Wi-Fi / BT**: Samsung SCSC `mx140` (`wlbtd` + `libwifi-hal-slsi` + `libbt-vendor`)
- **Kernel**: `3.18.140` with BakaSU + SUSFS v2.4.0 (`Rightcod/android_kernel_samsung_j3y17lte`)
- **Partitions**: Stock `SM-J330F` PIT (`SYSTEM` `~2.68 GiB`, `/system/vendor`, no separate `/vendor` partition required)
