# Leicam 6.7 Mt6768 v2.0.12, maintained by MrShockWAVEog.
LOCAL_PATH := $(call my-dir)

ifneq ($(filter lancelot galahad merlin merlinx merlinnfc,$(TARGET_DEVICE)),)

leica67_jni_files := $(notdir $(wildcard $(LOCAL_PATH)/lib/arm64/*.so))
leica67_jni_modules := $(addprefix Leica67_,$(basename $(leica67_jni_files)))

include $(CLEAR_VARS)
LOCAL_MODULE := Leica67
LOCAL_OVERRIDES_PACKAGES := Aperture ApertureOverlayMerlinx ApertureOverlayLancelot Camera2
LOCAL_MODULE_CLASS := APPS
LOCAL_MODULE_TAGS := optional
LOCAL_MODULE_SUFFIX := .apk
LOCAL_INSTALLED_MODULE_STEM := Leica67.apk
LOCAL_SRC_FILES := Leica67.apk
LOCAL_CERTIFICATE := PRESIGNED
LOCAL_PRIVILEGED_MODULE := true
LOCAL_MODULE_PATH := $(TARGET_OUT_APPS_PRIVILEGED)
LOCAL_MULTILIB := 64
LOCAL_DEX_PREOPT := false
LOCAL_OPTIONAL_USES_LIBRARIES := \
    miui-cameraopt \
    com.android.extensions.appfunctions \
    androidx.window.extensions \
    androidx.window.sidecar
# Copy the test-signed APK byte for byte, including its compressed DEX.
# Repacking or re-signing would change the tested APK/update identity.
LOCAL_REPLACE_PREBUILT_APK_INSTALLED := $(LOCAL_PATH)/Leica67.apk
LOCAL_REQUIRED_MODULES := \
    $(leica67_jni_modules) \
    privapp-permissions-leica67 \
    leica67-hiddenapi
include $(BUILD_PREBUILT)

# Keep JNI private to the app, at the same paths used by the working module.
# These names must never replace system-wide libc++, libion or libjpeg.
define leica67_app_jni
include $$(CLEAR_VARS)
LOCAL_MODULE := Leica67_$(basename $(1))
LOCAL_MODULE_CLASS := SHARED_LIBRARIES
LOCAL_MODULE_TAGS := optional
LOCAL_MODULE_SUFFIX := .so
LOCAL_MODULE_STEM := $(basename $(1))
LOCAL_SRC_FILES := lib/arm64/$(1)
LOCAL_MODULE_PATH := $$(TARGET_OUT_APPS_PRIVILEGED)/Leica67/lib/arm64
LOCAL_MULTILIB := 64
LOCAL_STRIP_MODULE := false
# App-bundled JNI resolves inside the app's linker namespace at runtime.
LOCAL_CHECK_ELF_FILES := false
LOCAL_SYSTEM_SHARED_LIBRARIES :=
include $$(BUILD_PREBUILT)
endef
$(foreach library,$(leica67_jni_files),$(eval $(call leica67_app_jni,$(library))))

include $(CLEAR_VARS)
LOCAL_MODULE := privapp-permissions-leica67
LOCAL_MODULE_CLASS := ETC
LOCAL_MODULE_TAGS := optional
LOCAL_MODULE_STEM := privapp-permissions-leica67.xml
LOCAL_SRC_FILES := privapp-permissions-leica67.xml
LOCAL_MODULE_PATH := $(TARGET_OUT_ETC)/permissions
include $(BUILD_PREBUILT)

include $(CLEAR_VARS)
LOCAL_MODULE := leica67-hiddenapi
LOCAL_MODULE_CLASS := ETC
LOCAL_MODULE_TAGS := optional
LOCAL_MODULE_STEM := leica67.xml
LOCAL_SRC_FILES := leica67.xml
LOCAL_MODULE_PATH := $(TARGET_OUT_ETC)/sysconfig
include $(BUILD_PREBUILT)

leica67_jni_files :=
leica67_jni_modules :=
leica67_app_jni :=
endif
