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


lib_fixups: lib_fixups_user_type = {
    **lib_fixups,
    (
        'vendor.samsung.hardware.radio@1.2',
        'vendor.samsung.hardware.radio.channel@1.0',
        'vendor.samsung.hardware.radio.configsvc@1.0',
        'vendor.samsung.hardware.radio.secbridge@1.0',
        'vendor.samsung.hardware.radio.sechook@1.0',
    ): lib_fixup_vendor_suffix,
    'libwpa_client': lib_fixup_remove,
}

blob_fixups: blob_fixups_user_type = {
    'vendor/lib/hw/vendor.samsung.hardware.camera.provider@2.4-impl.so': blob_fixup()
        .replace_needed('libgui.so', 'libgui_vendor.so'),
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
