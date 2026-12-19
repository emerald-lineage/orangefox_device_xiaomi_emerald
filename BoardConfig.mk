#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-FileCopyrightText: The OrangeFox Recovery Project
# SPDX-License-Identifier: Apache-2.0
#
# OrangeFox Recovery device configuration for Xiaomi emerald (POCO M6 Pro 4G / Redmi Note 13 Pro 4G).
# Recovery-only tree for OrangeFox fox_16.0 (Android 16 AOSP base). Kernel/boot/vendor_boot values
# are taken from the LineageOS 24.0 emerald device tree (stock HyperOS 3 OS3.0.305.0.WNFMIXM).
#

DEVICE_PATH := device/xiaomi/emerald
KERNEL_PATH := device/xiaomi/emerald-kernel

# Architecture (mt6789: 2x Cortex-A76 + 6x Cortex-A55)
TARGET_ARCH := arm64
TARGET_ARCH_VARIANT := armv8-2a
TARGET_CPU_ABI := arm64-v8a
TARGET_CPU_ABI2 :=
TARGET_CPU_VARIANT := generic
TARGET_CPU_VARIANT_RUNTIME := cortex-a76

TARGET_2ND_ARCH := arm
TARGET_2ND_ARCH_VARIANT := armv8-2a
TARGET_2ND_CPU_ABI := armeabi-v7a
TARGET_2ND_CPU_ABI2 := armeabi
TARGET_2ND_CPU_VARIANT := generic
TARGET_2ND_CPU_VARIANT_RUNTIME := cortex-a55

TARGET_BOARD_PLATFORM := mt6789
TARGET_SUPPORTS_64_BIT_APPS := true

# Bootloader
TARGET_BOOTLOADER_BOARD_NAME := emerald
TARGET_NO_BOOTLOADER := true
TARGET_OTA_ASSERT_DEVICE := emerald

# A/B
AB_OTA_UPDATER := true

AB_OTA_PARTITIONS += \
    boot \
    dtbo \
    odm_dlkm \
    product \
    system \
    system_dlkm \
    system_ext \
    vbmeta \
    vbmeta_system \
    vbmeta_vendor \
    vendor \
    vendor_boot \
    vendor_dlkm

# Boot image (stock: boot header v4, kernel at 0x40000000, ramdisk at 0x66f00000,
# tags/dtb at 0x47c80000, page size 4096)
BOARD_BOOT_HEADER_VERSION := 4
BOARD_KERNEL_BASE := 0x3fff8000
BOARD_KERNEL_OFFSET := 0x00008000
BOARD_KERNEL_PAGESIZE := 4096
BOARD_RAMDISK_OFFSET := 0x26f08000
BOARD_KERNEL_TAGS_OFFSET := 0x07c88000
BOARD_DTB_OFFSET := 0x07c88000

BOARD_MKBOOTIMG_ARGS := --ramdisk_offset $(BOARD_RAMDISK_OFFSET)
BOARD_MKBOOTIMG_ARGS += --tags_offset $(BOARD_KERNEL_TAGS_OFFSET)
BOARD_MKBOOTIMG_ARGS += --dtb_offset $(BOARD_DTB_OFFSET)
BOARD_MKBOOTIMG_ARGS += --header_version $(BOARD_BOOT_HEADER_VERSION)

# Stock vendor_boot command line and bootconfig
BOARD_KERNEL_CMDLINE := bootopt=64S3,32N2,64N2
BOARD_BOOTCONFIG := \
    kernel.rcu_nocbs=all \
    kernel.rcutree.enable_rcu_lazy=1 \
    kernel.rcupdate.rcu_cpu_stall_cputime=1

BOARD_MOVE_GSI_AVB_KEYS_TO_VENDOR_BOOT := true
BOARD_RAMDISK_USE_LZ4 := true

# Kernel: stock GKI 6.12.30, prebuilt in device/xiaomi/emerald-kernel
BOARD_USES_GENERIC_KERNEL_IMAGE := true
BOARD_KERNEL_IMAGE_NAME := Image.lz4
TARGET_PREBUILT_KERNEL := $(KERNEL_PATH)/Image.lz4
TARGET_PREBUILT_KERNEL_HEADERS := $(KERNEL_PATH)/kernel-uapi-headers.tar.gz

BOARD_INCLUDE_DTB_IN_BOOTIMG := true
BOARD_PREBUILT_DTBIMAGE_DIR := $(KERNEL_PATH)/dtb
BOARD_KERNEL_SEPARATED_DTBO := true
BOARD_PREBUILT_DTBOIMAGE := $(KERNEL_PATH)/dtbo.img

# Kernel modules: the vendor ramdisk set (from the stock vendor_boot vendor_ramdisk) must be
# packed; modules.load.recovery additionally loads the touchscreen modules (ft3683g, gt9916).
EMERALD_RAMDISK_MODULES_DIR := $(KERNEL_PATH)/vendor_ramdisk
BOARD_VENDOR_RAMDISK_KERNEL_MODULES_LOAD := $(strip $(shell cat $(EMERALD_RAMDISK_MODULES_DIR)/modules.load))
BOARD_VENDOR_RAMDISK_RECOVERY_KERNEL_MODULES_LOAD := $(strip $(shell cat $(EMERALD_RAMDISK_MODULES_DIR)/modules.load.recovery))
BOARD_VENDOR_RAMDISK_KERNEL_MODULES := $(wildcard $(EMERALD_RAMDISK_MODULES_DIR)/*.ko)

# Partitions (stock sizes)
BOARD_FLASH_BLOCK_SIZE := 262144 # (BOARD_KERNEL_PAGESIZE * 64)
BOARD_BOOTIMAGE_PARTITION_SIZE := 67108864
BOARD_VENDOR_BOOTIMAGE_PARTITION_SIZE := 67108864
BOARD_DTBOIMG_PARTITION_SIZE := 8388608

# Stock super: 7516192768 bytes, groups main_a/main_b of 7505707008 bytes each
BOARD_SUPER_PARTITION_SIZE := 7516192768
BOARD_SUPER_PARTITION_GROUPS := main
BOARD_MAIN_SIZE := 7505707008
BOARD_MAIN_PARTITION_LIST := \
    odm_dlkm \
    product \
    system \
    system_dlkm \
    system_ext \
    vendor \
    vendor_dlkm

# Filesystems (erofs in super, f2fs userdata, ext4 metadata)
BOARD_SYSTEMIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_SYSTEM_EXTIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_PRODUCTIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_VENDORIMAGE_PARTITION_SIZE := 777347072
# Recovery-only build does not produce the dlkm images, but the build system validates the
# filesystem type when TARGET_COPY_OUT_*_DLKM is set (stock partitions are erofs).
BOARD_VENDOR_DLKMIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_ODM_DLKMIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_SYSTEM_DLKMIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_USERDATAIMAGE_FILE_SYSTEM_TYPE := f2fs
TARGET_USERIMAGES_USE_F2FS := true
TARGET_USERIMAGES_USE_EXT4 := true
TARGET_USES_MKE2FS := true
BOARD_USES_METADATA_PARTITION := true

TARGET_COPY_OUT_ODM_DLKM := odm_dlkm
TARGET_COPY_OUT_PRODUCT := product
TARGET_COPY_OUT_SYSTEM_DLKM := system_dlkm
TARGET_COPY_OUT_SYSTEM_EXT := system_ext
TARGET_COPY_OUT_VENDOR := vendor
TARGET_COPY_OUT_VENDOR_DLKM := vendor_dlkm

# Recovery: lives in vendor_boot (no separate recovery partition)
BOARD_INCLUDE_RECOVERY_RAMDISK_IN_VENDOR_BOOT := true
BOARD_MOVE_RECOVERY_RESOURCES_TO_VENDOR_BOOT := true
TARGET_RECOVERY_PIXEL_FORMAT := BGRA_8888

# Verified Boot (unlocked bootloader, verification off; test keys as in LineageOS build)
BOARD_AVB_ENABLE := true
BOARD_AVB_MAKE_VBMETA_IMAGE_ARGS += --flags 3

BOARD_AVB_BOOT_KEY_PATH := external/avb/test/data/testkey_rsa2048.pem
BOARD_AVB_BOOT_ALGORITHM := SHA256_RSA2048
BOARD_AVB_BOOT_ROLLBACK_INDEX := 1
BOARD_AVB_BOOT_ROLLBACK_INDEX_LOCATION := 1

BOARD_AVB_VBMETA_SYSTEM := product system system_ext
BOARD_AVB_VBMETA_SYSTEM_KEY_PATH := external/avb/test/data/testkey_rsa2048.pem
BOARD_AVB_VBMETA_SYSTEM_ALGORITHM := SHA256_RSA2048
BOARD_AVB_VBMETA_SYSTEM_ROLLBACK_INDEX := 1
BOARD_AVB_VBMETA_SYSTEM_ROLLBACK_INDEX_LOCATION := 2

BOARD_AVB_VBMETA_VENDOR := vendor
BOARD_AVB_VBMETA_VENDOR_KEY_PATH := external/avb/test/data/testkey_rsa2048.pem
BOARD_AVB_VBMETA_VENDOR_ALGORITHM := SHA256_RSA2048
BOARD_AVB_VBMETA_VENDOR_ROLLBACK_INDEX := 1
BOARD_AVB_VBMETA_VENDOR_ROLLBACK_INDEX_LOCATION := 3

# OrangeFox / TWRP
TW_THEME := portrait_hdpi
TW_FRAMERATE := 120
TW_MAX_BRIGHTNESS := 4095
TW_USE_LEGACY_BATTERY_SERVICES := true
# USB: fox init.rc owns the adb/fastboot/sideload configfs gadget; init.recovery.usb.rc
# adds the MTP function (ffs.mtp) and the mtp,adb composition (no f_mtp in kernel).
TW_EXCLUDE_DEFAULT_USB_INIT := true
TW_HAS_MTP := true
TW_INCLUDE_FASTBOOTD := true
# libxml2 is not linked by any recovery binary; drop it to keep vendor_boot under 64 MiB.
TW_EXCLUDE_LIBXML2 := true
# Decryption: FBE v2 + metadata encryption via the stock MITEE KeyMint 4.0 / gatekeeper stack
TW_INCLUDE_CRYPTO := true
TW_INCLUDE_CRYPTO_FBE := true
TW_INCLUDE_FBE_METADATA_DECRYPT := true
TW_USE_FSCRYPT_POLICY := 2
# recovery + libtar + fscryptpolicyget link libsysutils, but the build only compiles it into
# system/lib64 and never copies it into the recovery ramdisk. Without it linker fails and
# /system/bin/recovery exits with status 1 in 14 ms (builds 10/11, 2026-12-17).
TARGET_RECOVERY_DEVICE_MODULES += libsysutils
RECOVERY_LIBRARY_SOURCE_FILES += $(TARGET_OUT_SHARED_LIBRARIES)/libsysutils.so
# Non-empty TW_LOAD_VENDOR_MODULES is required to compile/enable KernelModuleLoader: it runs
# /system/bin/beforemodules.sh synchronously before Decrypt_Data (SPL sync + KeyMint restart).
# All modules are already loaded by first-stage init; haptic.ko is deduped from /proc/modules.
TW_LOAD_VENDOR_MODULES := "haptic.ko flashlight.ko flashlights-mt6789.ko"
TW_INCLUDE_NTFS_3G := true
TW_INCLUDE_F2FS := true
TW_EXCLUDE_APEX := true
TW_NO_SCREEN_BLANK := true
# Flashlight: stock MTK flashlight.ko/flashlights-mt6789.ko loaded via TW_LOAD_VENDOR_MODULES;
# gui/action.cpp drives /dev/flashlight directly.
OF_FLASHLIGHT_ENABLE := 1

# 1080x2400 panel (matches actual fb; OF_SCREEN_H must equal the real height or the
# theme is scaled non-uniformly vertically and icons look squashed)
OF_SCREEN_H := 2400
OF_STATUS_H := 96
OF_STATUS_INDENT_LEFT := 48
OF_STATUS_INDENT_RIGHT := 48

# NOTE: OF_AB_DEVICE_WITH_RECOVERY_PARTITION is intentionally NOT set — emerald has no recovery
# partition, the recovery ramdisk is packed into vendor_boot. Verify slot handling on device.

# Build workarounds for the minimal AOSP 16 tree
BUILD_BROKEN_DUP_RULES := true
BUILD_BROKEN_ELF_PREBUILT_PRODUCT_COPY_FILES := true
