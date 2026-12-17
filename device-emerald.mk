#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#
# Recovery-only product configuration for emerald (OrangeFox / fox_16.0).
#

DEVICE_PATH := device/xiaomi/emerald

# Inherit from common AOSP config (as the reference OrangeFox fox_16.0 device tree does):
# base_vendor.mk brings the recovery module, init_second_stage.recovery, shell utilities, etc.
$(call inherit-product, $(SRC_TARGET_DIR)/product/base.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit_only.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/emulated_storage.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/developer_gsi_keys.mk)

PRODUCT_SOONG_NAMESPACES += $(DEVICE_PATH)

# The prebuilt magiskboot (OrangeFox fox_16.0) is aligned to 4K pages, while the default
# Android 16 arm64 check expects 16K-aligned ELF segments. The device uses 4K pages
# (BOARD_KERNEL_PAGESIZE := 4096), so skip the check for prebuilts.
PRODUCT_CHECK_PREBUILT_MAX_PAGE_SIZE := false

# Recovery root files: USB setup from the stock 305 recovery ramdisk (same file as in the
# LineageOS 24.0 device tree). TARGET_COPY_OUT_RECOVERY installs into the recovery ramdisk root.
PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/recovery/root/init.recovery.mt6789.rc:$(TARGET_COPY_OUT_RECOVERY)/root/init.recovery.mt6789.rc \
    $(DEVICE_PATH)/recovery/root/init.recovery.usb.rc:$(TARGET_COPY_OUT_RECOVERY)/root/init.recovery.usb.rc \
    $(DEVICE_PATH)/recovery/root/system/etc/twrp.flags:$(TARGET_COPY_OUT_RECOVERY)/root/system/etc/twrp.flags

# Recovery fstab (TWRP/OrangeFox). Initially the stock fstab.mt6789; see README "Статус".
TARGET_RECOVERY_FSTAB := $(DEVICE_PATH)/recovery/root/system/etc/recovery.fstab

# Display density of the stock panel; recovery UI uses its own scaling (OF_SCREEN_* in BoardConfig).
PRODUCT_PROPERTY_OVERRIDES += \
    ro.sf.lcd_density=432
