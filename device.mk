#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

DEVICE_PATH := device/mainline/generic

# Inherit from mainline/common
$(call inherit-product, device/mainline/common/mainline_common.mk)

# APEX
OVERRIDE_PRODUCT_COMPRESSED_APEX := false

# Bootanimation
TARGET_SCREEN_WIDTH := 300
TARGET_SCREEN_HEIGHT := 300

# Camera
$(call soong_config_set_bool,camera_hal_mainline,include_all_permission_xmls,true)
$(call soong_config_set_bool,camera_hal_mainline,run_as_root,true)

# Dalvik heap
$(call inherit-product, frameworks/native/build/tablet-10in-xhdpi-2048-dalvik-heap.mk)

# Debugging
TARGET_CONSOLE_AS_ROOT := true
TARGET_ENABLE_LOGCAT_TO_SERIAL := true
TARGET_ENABLE_FBKEYBOARD := true

# Disable
TARGET_SUPPORTS_SUSPEND := false

# Display
PRODUCT_PACKAGES += \
    get_display_ppi

TARGET_ENABLE_BOOTSPLASH := true

$(call soong_config_set_bool,bootsplash,use_minimal_init_rc,true)

ifneq ($(wildcard packages/apps/DisplayModes/Android.bp),)
PRODUCT_PACKAGES += \
    DisplayModes
endif

# First stage init
PRODUCT_PACKAGES += \
    e2fsck.vendor_ramdisk \
    fsck.f2fs.vendor_ramdisk \
    linker.vendor_ramdisk \
    resize2fs.vendor_ramdisk \
    shell_and_utilities_vendor_ramdisk \
    tune2fs.vendor_ramdisk

# Graphics
PRODUCT_PACKAGES += \
    amdgpu.ids

# Graphics (Mesa)
TARGET_MESA_DO_NOT_SET_AS_DEFAULT := true
TARGET_MESA_ENABLE_SOFTWARE_RENDERER := true

# Graphics allocator
PRODUCT_PACKAGES += \
    com.android.hardware.graphics.allocator.fb \
    com.android.hardware.graphics.allocator.gm

PRODUCT_PACKAGES += \
    mapper.fb \
    mapper.gm

PRODUCT_PACKAGES += \
    dri_gbm \
    libgbm_mesa

TARGET_GRAPHICS_ALLOCATOR_HAL := minigbm-upstream
TARGET_MINIGBM_UPSTREAM_ENABLE_GBM_MESA_DRIVER := true

$(call soong_config_set,fb_graphics,RELEASE_SM_OPEN_DECLARED_PASSTHROUGH_HAL,$(RELEASE_SM_OPEN_DECLARED_PASSTHROUGH_HAL))

# Graphics composer
PRODUCT_PACKAGES += \
    com.android.hardware.graphics.composer.drmfb \
    com.android.hardware.graphics.composer.empty

TARGET_GRAPHICS_COMPOSER_HAL := drm_hwcomposer

# Graphics Vulkan
PRODUCT_PACKAGES += \
    org.lineageos.device.graphics.vulkan.no_apex \
    org.lineageos.device.graphics.vulkan.swiftshader

PRODUCT_PACKAGES += \
    android.hardware.vulkan.compute-0.prebuilt.xml \
    android.hardware.vulkan.level-1.prebuilt.xml \
    android.hardware.vulkan.version-1_3.prebuilt.xml \
    android.software.vulkan.deqp.level-latest.prebuilt.xml

## TODO(b/65201432): Swiftshader needs to create executable memory.
PRODUCT_REQUIRES_INSECURE_EXECMEM_FOR_SWIFTSHADER := true

# Health
PRODUCT_PACKAGES += \
    android.hardware.health-service.generic \
    android.hardware.health-service.generic_recovery \
    charger_res_images_vendor

TARGET_HEALTH_HAL := custom

# HIDL
PRODUCT_PACKAGES += \
    vndservicemanager

# HWDB
PRODUCT_PACKAGES += \
    60-sensor.hwdb \
    hwdb_d_pci_ids \
    hwdb_d_usb_ids

$(call soong_config_set_bool,hwdb_d,pci_ids_enabled,true)
$(call soong_config_set_bool,hwdb_d,usb_ids_enabled,true)

# Init
PRODUCT_COPY_FILES += \
    system/core/rootdir/ueventd.rc:$(TARGET_COPY_OUT_RAMDISK)/system/etc/ueventd.ramdisk.rc

PRODUCT_PACKAGES += \
    fstab.generic_init.addon.basic \
    generic_init_first_stage

PRODUCT_PACKAGES += \
    fstab.generic \
    init.generic.rc \
    ueventd.generic.rc

PRODUCT_PACKAGES += \
    console_override.rc \
    device_generic_bootsplash.rc \
    device_generic_logging.rc \
    device_generic_settings.rc \
    device_generic_settings.sh \
    first_stage.sh \
    init-chowns.sh \
    init_dev_config_override.rc

PRODUCT_PACKAGES += \
    use_memfd.rc \
    zram.rc

PRODUCT_PACKAGES += \
    hardware_detect \
    overlay_remounter_override

$(call soong_config_set_bool,generic_init,enabled,true)
$(call soong_config_set,mainline_common_libinit,set_properties_from,both)

# Input
PRODUCT_COPY_FILES += \
    $(call find-copy-subdir-files,*.kl,$(DEVICE_PATH)/configs/input/,$(TARGET_COPY_OUT_VENDOR)/usr/keylayout/)

TARGET_USES_TABLET_INPUT_AS_TOUCHSCREEN := true

# Installer
$(call inherit-product, packages/apps/MainlineGenericSystemInstaller/installer.mk)

# Images
PRODUCT_BUILD_BOOT_IMAGE := false
PRODUCT_BUILD_RAMDISK_IMAGE := true
PRODUCT_USE_DYNAMIC_PARTITION_SIZE := true

# Kernel
PRODUCT_OTA_ENFORCE_VINTF_KERNEL_REQUIREMENTS := false

# Kernel modules
PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/configs/modprobe/modules.load_prefix.ramdisk:$(TARGET_COPY_OUT_RAMDISK)/lib/modules/modules.load_prefix \
    $(DEVICE_PATH)/configs/modprobe/modules.options:$(TARGET_COPY_OUT_RAMDISK)/lib/modules/modules.options \
    $(DEVICE_PATH)/configs/modprobe/modules.options:$(TARGET_COPY_OUT_VENDOR_DLKM)/lib/modules/modules.options

# Cgroups
# The Debian kernel has no cpuset cgroup v1
ifeq ($(TARGET_NO_KERNEL),true)
PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/configs/cgroups/cgroups.json:$(TARGET_COPY_OUT_VENDOR)/etc/cgroups.json
endif

PRODUCT_PACKAGES += \
    modprobe_kernel

# Media
PRODUCT_COPY_FILES += \
    device/google/cuttlefish/shared/config/media_profiles.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_profiles_V1_0.xml \
    device/google/cuttlefish/shared/config/media_profiles.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_profiles_vendor.xml

# Overlays
DEVICE_PACKAGE_OVERLAYS += \
    $(DEVICE_PATH)/overlays/overlay

PRODUCT_PACKAGE_OVERLAYS += \
    $(DEVICE_PATH)/overlays/product_overlay-tablet

PRODUCT_PACKAGES += \
    MainlineGenericWifiOverlay

PRODUCT_PACKAGES += \
    AodDefaultOnOverlay

ifneq ($(LINEAGE_BUILD),)
DEVICE_PACKAGE_OVERLAYS += \
    $(DEVICE_PATH)/overlays/overlay-lineage
endif

# Permissions
PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/configs/permissions/android.hardware.type.pc.xml:$(TARGET_COPY_OUT_ODM)/etc/permissions/sku_pc/android.hardware.type.pc.xml \
    frameworks/native/data/etc/android.software.freeform_window_management.xml:$(TARGET_COPY_OUT_PRODUCT)/etc/permissions/device_mainline_generic-android.software.freeform_window_management.xml \
    frameworks/native/data/etc/tablet_core_hardware.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/tablet_core_hardware.xml

# Radio
TARGET_RADIO_HAL := mm-radio

# Scoped Storage
$(call inherit-product, $(SRC_TARGET_DIR)/product/emulated_storage.mk)

# Sensors
TARGET_SENSORS_HAL_MAINLINE_VIRTUAL_BACKEND := true

$(call soong_config_set_bool,sensors_hal_mainline,include_all_permission_xmls,true)
$(call soong_config_set_bool,sensors_hal_mainline,run_as_root,true)

# Shipping API level
TARGET_FOLLOWS_LATEST_SHIPPING_API_LEVEL := true

# Soong namespaces
PRODUCT_SOONG_NAMESPACES += \
    $(DEVICE_PATH) \
    kernel/mainline/configs

# USB
PRODUCT_PACKAGES += \
    com.android.hardware.usb.gadget.none

# Utilities
PRODUCT_PACKAGES += \
    sh_vendor_bootstrap \
    toybox_vendor_bootstrap

PRODUCT_PACKAGES += \
    qrbugreport \
    qrencode.vendor

# VINTF
TARGET_FOLLOWS_LATEST_VINTF_TARGET_LEVEL := true

# Virtualization
$(call inherit-product, packages/modules/Virtualization/apex/product_packages.mk)

# Wi-Fi
PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/configs/wifi/wpa_supplicant.conf:$(TARGET_COPY_OUT_VENDOR)/etc/wifi/wpa_supplicant.conf

TARGET_ENABLE_VIRT_WIFI := true
TARGET_HOSTAPD_AND_WPA_SUPPLICANT_FORM := legacy
