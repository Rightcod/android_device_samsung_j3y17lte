#
# Copyright (C) 2017-2026 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#

DEVICE_PATH := device/samsung/j3y17lte

# Assert
TARGET_OTA_ASSERT_DEVICE := j3y17lte,j3y17lteser,j3y17ltexx,j3y17lteub

# Display
TARGET_SCREEN_WIDTH := 720
TARGET_SCREEN_HEIGHT := 1280
TARGET_SCREEN_DENSITY := 320

# Inherit common Exynos 7570 board config
TARGET_DISABLE_ARM32_MONOLITH_FEATURES := true
-include device/samsung/universal7570-common/BoardConfigCommon.mk

# Partitions (SM-J330F PIT layout, vendor packaged inside /system/vendor)
BOARD_BOOTIMAGE_PARTITION_SIZE := 33554432
BOARD_RECOVERYIMAGE_PARTITION_SIZE := 39845888
BOARD_SYSTEMIMAGE_PARTITION_SIZE := 2883584000
BOARD_CACHEIMAGE_PARTITION_SIZE := 209715200
BOARD_USERDATAIMAGE_PARTITION_SIZE := 12314476544
BOARD_RAMDISK_USE_XZ := true

# Kernel (3.18.140 BakaSU + SUSFS + Android 17 readiness)
TARGET_KERNEL_CONFIG := exynos7570-j3y17lte_a17_defconfig

# Audio (stock J330F audio@2.0 + TFA9896 container)
BOARD_USE_TFA_AMP := true
TARGET_BOARD_TFA_MODEL := 9896

# Bluetooth (Samsung SCSC mx140 over /dev/s5n2560udi0 & /dev/scsc_h4_0)
BOARD_HAVE_BLUETOOTH := true
BOARD_HAVE_SAMSUNG_BLUETOOTH := true
BOARD_BLUETOOTH_BDROID_BUILDCFG_INCLUDE_DIR := $(DEVICE_PATH)/bluetooth

# Wi-Fi (Samsung SCSC slsi mx140, NOT bcmdhd)
BOARD_WLAN_DEVICE                := slsi
WPA_SUPPLICANT_VERSION           := VER_0_8_X
BOARD_WPA_SUPPLICANT_DRIVER      := NL80211
BOARD_WPA_SUPPLICANT_PRIVATE_LIB := lib_driver_cmd_slsi
BOARD_HOSTAPD_DRIVER             := NL80211
BOARD_HOSTAPD_PRIVATE_LIB        := lib_driver_cmd_slsi
WIFI_HIDL_FEATURE_DUAL_INTERFACE := true
WIFI_HIDL_UNIFIED_SUPPLICANT_SERVICE_RC_ENTRY := true
WIFI_DRIVER_FW_PATH_PARAM        := "/sys/module/scsc_wlan/parameters/EnableTestMode"

# Camera (SM-J330F S5K3L2 rear + S5K5E3 front)
BOARD_BACK_CAMERA_ROTATION := 90
BOARD_FRONT_CAMERA_ROTATION := 270
BOARD_BACK_CAMERA_SENSOR := SENSOR_NAME_S5K3L2
BOARD_FRONT_CAMERA_SENSOR := SENSOR_NAME_S5K5E3

# Init
TARGET_INIT_VENDOR_LIB := //$(DEVICE_PATH):libinit_j3y17lte
TARGET_RECOVERY_DEVICE_MODULES := libinit_j3y17lte

# VINTF / HIDL
DEVICE_MANIFEST_FILE := $(DEVICE_PATH)/configs/manifest.xml

# RIL
SIM_COUNT := 2

# Inherit from proprietary vendor
-include vendor/samsung/j3y17lte/BoardConfigVendor.mk
