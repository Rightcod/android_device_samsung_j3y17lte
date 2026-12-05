#!/usr/bin/env bash
set -euo pipefail

# Fetches & combines stock SM-J330F Pie blobs (obedtech0/samsung_j3y17lte_dump)
# with 64-bit Mesa-Panfrost + libdrm-kbase (manoedinata/proprietary_vendor_samsung_j4lte stock-arm64),
# then generates vendor/samsung/j3y17lte via crDroid/Lineage python extract_utils.

MY_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ANDROID_ROOT="$(cd "${MY_DIR}/../../.." && pwd)"
TMP_DIR="${ANDROID_ROOT}/vendor/samsung/tmp/sources"
MERGED_SRC="${TMP_DIR}/j3y17lte_merged"
mkdir -p "${TMP_DIR}"
cd "${MY_DIR}"
export PYTHONPATH="${ANDROID_ROOT}/tools/extract-utils${PYTHONPATH:+:${PYTHONPATH}}"

if [ ! -d "${TMP_DIR}/j3y17lte_dump" ]; then
    echo "[*] Cloning SM-J330F Pie Treble dump (sparse: system/vendor + system/lib)..."
    git clone --depth=1 --filter=blob:none --sparse https://github.com/obedtech0/samsung_j3y17lte_dump.git "${TMP_DIR}/j3y17lte_dump"
    git -C "${TMP_DIR}/j3y17lte_dump" sparse-checkout set system/vendor system/lib
fi

if [ ! -d "${TMP_DIR}/j4lte_arm64_gfx" ]; then
    echo "[*] Cloning 64-bit Mesa/Panfrost + libdrm-kbase Exynos7570 stack..."
    git clone --depth=1 -b stock-arm64 https://github.com/manoedinata/proprietary_vendor_samsung_j4lte.git "${TMP_DIR}/j4lte_arm64_gfx"
fi

echo "[*] Staging merged vendor tree in ${MERGED_SRC}..."
rm -rf "${MERGED_SRC}"
mkdir -p "${MERGED_SRC}/system/vendor"
cp -a "${TMP_DIR}/j3y17lte_dump/system/vendor/." "${MERGED_SRC}/system/vendor/"

# Stage Pie system/lib runtime dependencies omitted in Android 17 / lineage-24.0
for lib in \
    android.hardware.bluetooth.a2dp@1.0.so \
    android.hardware.configstore-utils.so \
    android.hardware.configstore@1.0.so \
    android.hardware.configstore@1.1.so \
    lib_SoundAlive_play_plus_ver127a.so \
    lib_SoundBooster_ver710.so \
    libfloatingfeature.so \
    libsecnativefeature.so \
    libbufferhubqueue.so \
    libpdx_default_transport.so \
    libremotedesktop_client.knox.samsung.so \
    libExynosHWCService.so \
    libexynosdisplay.so \
    libexynosgscaler.so \
    libexynosscaler.so \
    libhdmi.so \
    libhwcutils.so \
    libvirtualdisplay.so \
    vendor.samsung.hardware.camera.device@1.0.so \
    vendor.samsung.hardware.camera.device@3.2.so \
    vendor.samsung.hardware.camera.device@3.3.so \
    vendor.samsung.hardware.camera.device@3.4.so \
    vendor.samsung.hardware.camera.provider@2.4.so \
    vendor.samsung.hardware.gnss@1.0.so \
    vendor.samsung_slsi.hardware.ExynosHWCServiceTW@1.0.so \
    vendor.samsung_slsi.hardware.configstore-utils.so \
    vendor.samsung_slsi.hardware.configstore@1.0.so; do
    cp -af "${TMP_DIR}/j3y17lte_dump/system/lib/${lib}" "${MERGED_SRC}/system/vendor/lib/${lib}"
done

# Rename vendor libraries that collide with AOSP base_vendor / external/libdrm
cp -af "${MERGED_SRC}/system/vendor/lib/libril.so" "${MERGED_SRC}/system/vendor/lib/libril-samsung.so"
cp -af "${MERGED_SRC}/system/vendor/lib/libstagefright_foundation.so" "${MERGED_SRC}/system/vendor/lib/libstagefright_foundation_sec.so"
cp -af "${MERGED_SRC}/system/vendor/lib/libcrypto.so" "${MERGED_SRC}/system/vendor/lib/libcrypto-sec.so"
cp -af "${MERGED_SRC}/system/vendor/lib/libssl.so" "${MERGED_SRC}/system/vendor/lib/libssl-sec.so"

mkdir -p "${MERGED_SRC}/system/vendor/lib64/egl" "${MERGED_SRC}/system/vendor/lib64/hw"
cp -af "${TMP_DIR}/j4lte_arm64_gfx/lib64/." "${MERGED_SRC}/system/vendor/lib64/"
mv -f "${MERGED_SRC}/system/vendor/lib64/libdrm.so" "${MERGED_SRC}/system/vendor/lib64/libdrm_kbase.so"

echo "[*] Running extract-files.py..."
python3 "${MY_DIR}/extract-files.py" "${MERGED_SRC}"

VENDOR_DIR="${ANDROID_ROOT}/vendor/samsung/j3y17lte"
if ! grep -q "libGLES_mesa_symlink32" "${VENDOR_DIR}/Android.bp" 2>/dev/null; then
    cat << 'EOF' >> "${VENDOR_DIR}/Android.bp"

install_symlink {
    name: "libGLES_mesa_symlink32",
    vendor: true,
    installed_location: "lib/egl/libGLES_mesa.so",
    symlink_target: "/vendor/lib/egl/libGLES_mali.so",
}
EOF
fi
if ! grep -q "libGLES_mesa_symlink32" "${VENDOR_DIR}/j3y17lte-vendor.mk" 2>/dev/null; then
    cat << 'EOF' >> "${VENDOR_DIR}/j3y17lte-vendor.mk"

# 32-bit EGL fallback symlink (32-bit binaries use Mali ES 3.2, 64-bit uses Mesa/Panfrost)
PRODUCT_PACKAGES += \
    libGLES_mesa_symlink32
EOF
fi

echo "[+] Done! vendor/samsung/j3y17lte generated for crDroid 17 / LineageOS 24.0."
