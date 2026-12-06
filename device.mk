#
# Copyright (C) 2017-2026 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#

DEVICE_PATH := device/samsung/j3y17lte

PRODUCT_SOONG_NAMESPACES += $(DEVICE_PATH)

# Pure 64-bit (arm64-only) native source HALs paired with Mesa-Panfrost
TARGET_DEVICE_HAS_PREBUILT_AUDIO_HAL := false
TARGET_DEVICE_HAS_OSS_AUDIO_HAL := true
TARGET_DEVICE_HAS_TFA_AMP := true
TARGET_DEVICE_HAS_PREBUILT_GRAPHICS := false
TARGET_DEVICE_HAS_PREBUILT_CAMERA := true
TARGET_DEVICE_HAS_PREBUILT_SENSORS := false
TARGET_DEVICE_HAS_TEEGRIS := true
TARGET_DEVICE_HAS_SEC_RIL := false
TARGET_DEVICE_HAS_SEC_GNSS := false
TARGET_DEVICE_HAS_PREBUILT_CBD := false
TARGET_DEVICE_HAS_PREBUILT_MEMTRACK := true
BOARD_USE_VNDSECRIL := true
TARGET_DISABLE_ARM32_MONOLITH_FEATURES := true

# Exynos 7570 3.18 kernel uses legacy /dev/ion ABI
$(call soong_config_set_bool,libion,legacy_impl,true)

# Shipping API level
PRODUCT_SHIPPING_API_LEVEL := 24

# Screen
TARGET_SCREEN_WIDTH := 720
TARGET_SCREEN_HEIGHT := 1280
PRODUCT_AAPT_CONFIG := normal
PRODUCT_AAPT_PREF_CONFIG := xhdpi
PRODUCT_AAPT_PREBUILT_DPI := xhdpi hdpi

# Overlays
DEVICE_PACKAGE_OVERLAYS += \
    $(DEVICE_PATH)/overlay

# Bluetooth (SCSC libbt-vendor)
PRODUCT_PACKAGES += \
    android.hardware.bluetooth@1.0-impl \
    android.hardware.bluetooth@1.0.vendor \
    android.hardware.bluetooth@1.0-service \
    android.hardware.bluetooth.audio@2.0-impl \
    audio.bluetooth.default \
    libbt-vendor

PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/bluetooth/bt_vendor.conf:$(TARGET_COPY_OUT_VENDOR)/etc/bluetooth/bt_vendor.conf

# Wi-Fi (Samsung SCSC mx140)
PRODUCT_PACKAGES += \
    android.hardware.wifi-service \
    hostapd \
    libwifi-hal \
    libwpa_client \
    wificond \
    wpa_supplicant \
    wpa_supplicant.conf

PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/configs/wifi/p2p_supplicant_overlay.conf:$(TARGET_COPY_OUT_VENDOR)/etc/wifi/p2p_supplicant_overlay.conf \
    $(DEVICE_PATH)/configs/wifi/wpa_supplicant_overlay.conf:$(TARGET_COPY_OUT_VENDOR)/etc/wifi/wpa_supplicant_overlay.conf

# Audio mixer paths (SM-J330F COD3026X + TFA9896)
PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/configs/audio/mixer_paths_0.xml:$(TARGET_COPY_OUT_VENDOR)/etc/mixer_paths.xml

# Init scripts (SCSC wlbtd, Mali DVFS tuning)
PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/rootdir/etc/wifi_slsi.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/wifi_slsi.rc \
    $(DEVICE_PATH)/rootdir/etc/init.j3y17lte.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/init.j3y17lte.rc \
    $(DEVICE_PATH)/rootdir/etc/gpu-dvfs.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/gpu-dvfs.rc

# Properties
-include $(DEVICE_PATH)/vendor_prop.mk

# Memtrack AIDL (HIDL memtrack@1.0 was removed in Android 17)
PRODUCT_PACKAGES += \
    android.hardware.memtrack-service.example

# Inherit common Exynos 7570 setup
$(call inherit-product, device/samsung/universal7570-common/device-common.mk)

# Proprietary J330F + 64-bit Mesa-Panfrost blobs
$(call inherit-product-if-exists, vendor/samsung/j3y17lte/j3y17lte-vendor.mk)
