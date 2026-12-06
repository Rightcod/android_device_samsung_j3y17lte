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

lib_fixups: lib_fixups_user_type = {
    **lib_fixups,
    'libwpa_client': lib_fixup_remove,
}

blob_fixups: blob_fixups_user_type = {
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
