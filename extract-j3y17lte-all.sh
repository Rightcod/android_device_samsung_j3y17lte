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
    echo "[*] Cloning SM-J330F Pie Treble dump (obedtech0/samsung_j3y17lte_dump)..."
    git clone --depth=1 https://github.com/obedtech0/samsung_j3y17lte_dump.git "${TMP_DIR}/j3y17lte_dump"
fi

if [ ! -d "${TMP_DIR}/j4lte_arm64_gfx" ]; then
    echo "[*] Cloning 64-bit Mesa/Panfrost + libdrm-kbase Exynos7570 stack..."
    git clone --depth=1 -b stock-arm64 https://github.com/manoedinata/proprietary_vendor_samsung_j4lte.git "${TMP_DIR}/j4lte_arm64_gfx"
fi

echo "[*] Staging merged vendor tree in ${MERGED_SRC}..."
rm -rf "${MERGED_SRC}"
mkdir -p "${MERGED_SRC}/system/vendor"
cp -a "${TMP_DIR}/j3y17lte_dump/system/vendor/." "${MERGED_SRC}/system/vendor/"
mkdir -p "${MERGED_SRC}/system/vendor/lib64/egl" "${MERGED_SRC}/system/vendor/lib64/hw"
cp -af "${TMP_DIR}/j4lte_arm64_gfx/lib64/." "${MERGED_SRC}/system/vendor/lib64/"

echo "[*] Running extract-files.py..."
"${MY_DIR}/extract-files.py" "${MERGED_SRC}"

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
