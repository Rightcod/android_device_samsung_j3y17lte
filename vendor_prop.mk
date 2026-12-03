#
# Copyright (C) 2026 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#

# Display / Density (720x1280 xhdpi)
PRODUCT_PROPERTY_OVERRIDES += \
    ro.sf.lcd_density=320

# 64-bit Graphics (Mesa Panfrost via libdrm-kbase on Mali-T720 r29p0) + 64-bit gralloc mapper
# 32-bit processes fall back to vendor/lib/egl/libGLES_mali.so via libGLES_mesa.so symlink
PRODUCT_PROPERTY_OVERRIDES += \
    ro.hardware.egl=mesa \
    ro.opengles.version=131072 \
    ro.hardware.gralloc=exynos7570 \
    ro.surface_flinger.blur_disabled_by_default=true

# Audio (single mic echo tuning)
PRODUCT_PROPERTY_OVERRIDES += \
    audio_hal.disable_two_mic=true

# Telephony / RIL (SM-J330F Shannon 310 DSDS)
PRODUCT_PROPERTY_OVERRIDES += \
    ro.telephony.default_network=9 \
    ro.vendor.multisim.simslotcount=2

# Camera
PRODUCT_PROPERTY_OVERRIDES += \
    ro.camera.notify_nfc=0
