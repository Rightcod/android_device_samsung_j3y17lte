#
# Copyright (C) 2026 The LineageOS / crDroid Android Project
#
# SPDX-License-Identifier: Apache-2.0
#

# SM-J330F launched on Android 7.0 (API 24)
# Using prebuilt Pie 32-bit OMX service (vendor/bin/hw/android.hardware.media.omx@1.0-service)
TARGET_SUPPORTS_OMX_SERVICE := false

$(call inherit-product, $(SRC_TARGET_DIR)/product/product_launched_with_n.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base_telephony.mk)

# Android 17 incremental Soong workaround (keeps peak RAM manageable on 16GB hosts)
PRODUCT_SOONG_INCREMENTAL_ANALYSIS := false

PRODUCT_SOONG_NAMESPACES += \
    hardware/samsung_slsi/libbt \
    hardware/samsung_slsi/scsc_wifibt/wifi_hal \
    hardware/samsung_slsi/scsc_wifibt/wpa_supplicant_lib \
    hardware/google/pixel/power-libperfmgr \
    hardware/samsung_slsi-linaro/exynos \
    hardware/samsung_slsi-linaro/graphics

# crDroid 17 UI / 2GB RAM optimizations
TARGET_SUPPORTS_BLUR := false
TARGET_FACE_UNLOCK_SUPPORTED := false
PRODUCT_COMPRESSED_APEX := false
PRODUCT_ENABLE_UFFD_GC := false

# Inherit device hardware setup
$(call inherit-product, device/samsung/j3y17lte/device.mk)

# Inherit common crDroid / Lineage mobile phone config
$(call inherit-product, vendor/lineage/config/common_full_phone.mk)

PRODUCT_DEVICE := j3y17lte
PRODUCT_NAME := crdroid_j3y17lte
PRODUCT_BRAND := samsung
PRODUCT_MODEL := SM-J330F
PRODUCT_MANUFACTURER := samsung

TARGET_VENDOR := samsung
PRODUCT_GMS_CLIENTID_BASE := android-samsung
TARGET_BOOT_ANIMATION_RES := 720
