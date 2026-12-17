#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-FileCopyrightText: The OrangeFox Recovery Project
# SPDX-License-Identifier: Apache-2.0
#

DEVICE_PATH := device/xiaomi/emerald

# Inherit from OrangeFox/TWRP common configuration
$(call inherit-product, vendor/twrp/config/common.mk)

# Inherit device-specific recovery configuration
$(call inherit-product, $(DEVICE_PATH)/device-emerald.mk)

# Identity
PRODUCT_RELEASE_NAME := emerald
PRODUCT_DEVICE := emerald
PRODUCT_NAME := twrp_emerald
PRODUCT_BRAND := Xiaomi
PRODUCT_MODEL := 23117RA68G
PRODUCT_MANUFACTURER := Xiaomi
