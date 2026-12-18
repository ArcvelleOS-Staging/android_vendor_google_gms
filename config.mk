#
# Copyright (C) 2021 The Android Open Source Project
#
# SPDX-License-Identifier: Apache-2.0
#

ifneq ($(wildcard vendor/google/gms/.split-packages-failed),)
$(error GMS split package verification failed. Check vendor/google/gms and source build/envsetup.sh again)
endif

# Automated
$(call inherit-product, vendor/google/gms/gms-vendor.mk)

ifeq ($(TARGET_SUPPORTS_NOW_PLAYING), true)
# Keep the recognizer, Private Compute Services and the history app together.
PRODUCT_PACKAGES += \
    DevicePersonalizationAiAiPrebuiltPixel2026 \
    DeviceIntelligenceNetworkPrebuiltAstrea \
    NowPlayingPrebuilt

PRODUCT_COPY_FILES += \
    vendor/google/gms/nowplaying/pixel_experience_2025.xml:$(TARGET_COPY_OUT_PRODUCT)/etc/sysconfig/pixel_experience_2025.xml \
    vendor/google/gms/nowplaying/pixel_experience_2026.xml:$(TARGET_COPY_OUT_PRODUCT)/etc/sysconfig/pixel_experience_2026.xml \
    vendor/google/gms/nowplaying/privapp-permissions-nowplaying-asi.xml:$(TARGET_COPY_OUT_PRODUCT)/etc/permissions/privapp-permissions-nowplaying-asi.xml \
    vendor/google/gms/nowplaying/nowplaying_app_26q1.xml:$(TARGET_COPY_OUT_PRODUCT)/etc/sysconfig/nowplaying_app_26q1.xml \
    vendor/google/gms/nowplaying/default-permissions_nowplaying.xml:$(TARGET_COPY_OUT_PRODUCT)/etc/default-permissions/default-permissions_nowplaying.xml

# Default to ACD only when this product has a Qualcomm music model.
ifneq ($(wildcard vendor/*/$(patsubst aospa_%,%,$(TARGET_PRODUCT))/proprietary/vendor/etc/models/acd/music.eai),)
TARGET_NOW_PLAYING_ENGINE ?= qcom_acd
endif
ifeq ($(TARGET_NOW_PLAYING_ENGINE), qcom_acd)
PRODUCT_COPY_FILES += \
    vendor/google/gms/nowplaying/qcom-acd.xml:$(TARGET_COPY_OUT_PRODUCT)/etc/sysconfig/nowplaying-qcom-acd.xml \
    vendor/google/gms/nowplaying/music_detector.descriptor:$(TARGET_COPY_OUT_PRODUCT)/etc/firmware/music_detector.descriptor \
    vendor/google/gms/nowplaying/music_detector.sound_model:$(TARGET_COPY_OUT_PRODUCT)/etc/firmware/music_detector.sound_model \
    vendor/google/gms/nowplaying/music_detector.sound_model_tflite:$(TARGET_COPY_OUT_PRODUCT)/etc/firmware/music_detector.sound_model_tflite
endif
endif

# A full Mainline distribution supplies its own provider and overlay.
ifneq ($(TARGET_EXCLUDE_GMODULES), true)
ifeq ($(wildcard vendor/google/modules/build/mainline_modules.mk),)
PRODUCT_PACKAGES += \
    VertexModuleMetadata \
    GmsModuleMetadataOverlay
endif
endif

# Android Build system uncompresses DEX files (classes*.dex) in the privileged
# apps by default, which breaks APK v2/v3 signature. Because some privileged
# GMS apps are still shipped with compressed DEX, we need to disable
# uncompression feature to make them work correctly.
DONT_UNCOMPRESS_PRIV_APPS_DEXS := true

# Overlays
PRODUCT_PACKAGES += \
    GmsConfigOverlayASI \
    GmsConfigOverlayCommon \
    GmsConfigOverlayComms \
    GmsConfigOverlayGeotz \
    GmsConfigOverlayGSA \
    GmsConfigOverlayPersonalSafety \
    GmsConfigOverlayPhotos \
    GmsContactsProviderOverlay \
    GmsSettingsOverlay \
    GmsSettingsOverlayPersonalSafety \
    GmsSettingsOverlaySafetyCenter \
    GmsSettingsOverlayTurbo \
    GmsSettingsProviderOverlay \
    GmsSystemUIOverlay \
    GmsSystemUIOverlayPersonalSafety \
    GmsTelecommOverlay \
    GmsTelephonyOverlay

# Packages
PRODUCT_PACKAGES += \
    PartnerBookmarksProvider

# Properties
PRODUCT_PRODUCT_PROPERTIES += \
    ro.com.google.gmsversion=17_202606 \
    ro.opa.eligible_device=true \
    ro.setupwizard.rotation_locked=true \
    setupwizard.theme=glif_expressive

ifeq ($(PRODUCT_GMS_CLIENTID_BASE),)
PRODUCT_PRODUCT_PROPERTIES += \
    ro.com.google.clientidbase=android-google
else
PRODUCT_PRODUCT_PROPERTIES += \
    ro.com.google.clientidbase=$(PRODUCT_GMS_CLIENTID_BASE)
endif
