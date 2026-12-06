#!/usr/bin/env bash
set -euo pipefail

# Fetches & combines SM-J330F arch-independent firmware/configs (obedtech0/samsung_j3y17lte_dump)
# with 64-bit Mesa-Panfrost + libdrm-kbase (manoedinata/proprietary_vendor_samsung_j4lte stock-arm64),
# then generates vendor/samsung/j3y17lte via crDroid/Lineage python extract_utils (arm64-only).

MY_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ANDROID_ROOT="$(cd "${MY_DIR}/../../.." && pwd)"
TMP_DIR="${ANDROID_ROOT}/vendor/samsung/tmp/sources"
MERGED_SRC="${TMP_DIR}/j3y17lte_merged"
mkdir -p "${TMP_DIR}"
cd "${MY_DIR}"
export PYTHONPATH="${ANDROID_ROOT}/tools/extract-utils${PYTHONPATH:+:${PYTHONPATH}}"

if [ ! -d "${TMP_DIR}/j3y17lte_dump" ]; then
    echo "[*] Cloning SM-J330F Pie Treble dump (sparse: system/vendor)..."
    git clone --depth=1 --filter=blob:none --sparse https://github.com/obedtech0/samsung_j3y17lte_dump.git "${TMP_DIR}/j3y17lte_dump"
    git -C "${TMP_DIR}/j3y17lte_dump" sparse-checkout set system/vendor
fi

if [ ! -d "${TMP_DIR}/j4lte_arm64_gfx" ]; then
    echo "[*] Cloning 64-bit Mesa/Panfrost + libdrm-kbase Exynos7570 stack..."
    git clone --depth=1 -b stock-arm64 https://github.com/manoedinata/proprietary_vendor_samsung_j4lte.git "${TMP_DIR}/j4lte_arm64_gfx"
fi

echo "[*] Staging arm64-only merged vendor tree in ${MERGED_SRC}..."
rm -rf "${MERGED_SRC}"
mkdir -p "${MERGED_SRC}/system/vendor"
cp -a "${TMP_DIR}/j3y17lte_dump/system/vendor/etc" "${MERGED_SRC}/system/vendor/"
cp -a "${TMP_DIR}/j3y17lte_dump/system/vendor/firmware" "${MERGED_SRC}/system/vendor/"

mkdir -p "${MERGED_SRC}/system/vendor/lib64/egl"
cp -af "${TMP_DIR}/j4lte_arm64_gfx/lib64/." "${MERGED_SRC}/system/vendor/lib64/"
mv -f "${MERGED_SRC}/system/vendor/lib64/libdrm.so" "${MERGED_SRC}/system/vendor/lib64/libdrm_kbase.so"

echo "[*] Running extract-files.py..."
python3 "${MY_DIR}/extract-files.py" "${MERGED_SRC}"

echo "[+] Done! vendor/samsung/j3y17lte generated for arm64-only crDroid 17."
