#!/usr/bin/env -S PYTHONPATH=../../../tools/extract-utils python3
#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

from extract_utils.fixups_blob import (
    blob_fixup,
    blob_fixups_user_type,
)
from extract_utils.fixups_lib import (
    lib_fixup_remove,
    lib_fixups,
    lib_fixups_user_type,
)
from extract_utils.main import (
    ExtractUtils,
    ExtractUtilsModule,
)

namespace_imports = [
    'device/samsung/universal7570-common',
    'device/samsung/j3y17lte',
    'hardware/samsung',
    'hardware/samsung_slsi-linaro/exynos',
    'hardware/samsung_slsi-linaro/graphics',
]


def lib_fixup_vendor_suffix(lib: str, partition: str, *args, **kwargs):
    return f'{lib}_{partition}' if partition == 'vendor' else None


def lib_fixup_j3y17lte_suffix(lib: str, *args, **kwargs):
    return f'{lib}.j3y17lte'


lib_fixups: lib_fixups_user_type = {
    **lib_fixups,
    (
        'vendor.samsung.hardware.radio@1.2',
        'vendor.samsung.hardware.radio.channel@1.0',
        'vendor.samsung.hardware.radio.configsvc@1.0',
        'vendor.samsung.hardware.radio.secbridge@1.0',
        'vendor.samsung.hardware.radio.sechook@1.0',
    ): lib_fixup_vendor_suffix,
    (
        'android.hardware.configstore-utils',
        'android.hardware.configstore@1.0',
        'android.hardware.configstore@1.1',
        'camera.device@1.0-impl',
        'camera.device@3.2-impl',
        'camera.device@3.3-impl',
        'camera.device@3.4-impl',
        'libcsc',
        'libexynosutils',
        'libexynosv4l2',
        'libgui_vendor',
        'libhwc2on1adapter',
        'libhwc2onfbadapter',
        'libhwminijail',
        'libion_exynos',
        'libnbaio_mono',
        'libsensorndkbridge',
        'libstagefright_omx_utils',
        'libstagefright_xmlparser',
        'libteecl',
        'libuuid',
    ): lib_fixup_j3y17lte_suffix,
    'libwpa_client': lib_fixup_remove,
}

blob_fixups: blob_fixups_user_type = {
    'vendor/lib/libril-samsung.so': blob_fixup()
        .fix_soname(),
    'vendor/bin/hw/rild': blob_fixup()
        .replace_needed('libril.so', 'libril-samsung.so'),
    (
        'vendor/lib/libsec-ril.so',
        'vendor/lib/libsec-ril-dsds.so',
    ): blob_fixup()
        .replace_needed('libril.so', 'libril-samsung.so')
        .replace_needed('libcrypto.so', 'libcrypto-sec.so')
        .add_needed('libcutils_shim_vendor.so')
        .remove_needed('libnetutils.so'),
    'vendor/lib/libcrypto-sec.so': blob_fixup()
        .fix_soname(),
    'vendor/lib/libssl-sec.so': blob_fixup()
        .fix_soname()
        .replace_needed('libcrypto.so', 'libcrypto-sec.so'),
    (
        'vendor/lib/libsecpkcs11_engine.so',
        'vendor/bin/hw/gpsd',
    ): blob_fixup()
        .replace_needed('libcrypto.so', 'libcrypto-sec.so')
        .replace_needed('libssl.so', 'libssl-sec.so'),
    (
        'vendor/lib/lib_SoundAlive_play_plus_ver127a.so',
        'vendor/lib/lib_SoundBooster_ver710.so',
    ): blob_fixup()
        .replace_needed('libstdc++.so', 'libstdc++_vendor.so'),
    'vendor/lib/libstagefright_foundation_sec.so': blob_fixup()
        .fix_soname(),
    (
        'vendor/lib/hw/android.hardware.drm@1.0-impl.so',
        'vendor/lib/mediadrm/libwvdrmengine.so',
        'vendor/lib/libstagefright_bufferqueue_helper_vendor.so',
        'vendor/lib/libstagefright_omx_utils.so',
        'vendor/lib/libstagefright_omx_vendor.so',
        'vendor/lib/libstagefright_soft_g711dec.so',
        'vendor/lib/libstagefright_soft_opusdec.so',
        'vendor/lib/libstagefright_soft_rawdec.so',
        'vendor/lib/libstagefright_soft_vorbisdec.so',
    ): blob_fixup()
        .replace_needed('libstagefright_foundation.so', 'libstagefright_foundation_sec.so'),
    'vendor/lib64/libdrm_kbase.so': blob_fixup()
        .fix_soname(),
    (
        'vendor/lib64/egl/libEGL_mesa.so',
        'vendor/lib64/libgallium_dri.so',
    ): blob_fixup()
        .replace_needed('libdrm.so', 'libdrm_kbase.so'),
}  # fmt: skip

module = ExtractUtilsModule(
    'j3y17lte',
    'samsung',
    blob_fixups=blob_fixups,
    lib_fixups=lib_fixups,
    namespace_imports=namespace_imports,
)

if __name__ == '__main__':
    utils = ExtractUtils.device(module)
    utils.run()
