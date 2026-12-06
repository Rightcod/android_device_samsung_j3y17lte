#
# Copyright (C) 2026 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#

# Display / Density (720x1280 xhdpi)
PRODUCT_PROPERTY_OVERRIDES += \
    ro.sf.lcd_density=320

# 64-bit Graphics (Mesa Panfrost via libdrm-kbase on Mali-T720 r29p0) + native 64-bit HWC2/gralloc
PRODUCT_PROPERTY_OVERRIDES += \
    ro.hardware.egl=mesa \
    ro.opengles.version=131072 \
    ro.hardware.gralloc=exynos7570 \
    ro.hardware.hwcomposer=universal7570 \
    ro.surface_flinger.blur_disabled_by_default=true

# Audio (single mic echo tuning)
PRODUCT_PROPERTY_OVERRIDES += \
    audio_hal.disable_two_mic=true

ifneq ($(TARGET_DISABLE_ARM32_MONOLITH_FEATURES),true)
# Telephony / RIL (SM-J330F Shannon 310 DSDS)
PRODUCT_PROPERTY_OVERRIDES += \
    ro.telephony.default_network=9 \
    ro.vendor.multisim.simslotcount=2

# Camera
PRODUCT_PROPERTY_OVERRIDES += \
    ro.camera.notify_nfc=0
endif
