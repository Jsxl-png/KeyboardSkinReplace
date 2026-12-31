THEOS_PACKAGE_SCHEME ?= rootless
TARGET := iphone:clang:16.5:15.0

ifeq ($(THEOS_PACKAGE_SCHEME),roothide)
ARCHS = arm64e
else
ARCHS = arm64 arm64e
endif

include $(THEOS)/makefiles/common.mk

BUNDLE_NAME = KeyboardSkinReplacePreferences
KeyboardSkinReplacePreferences_FILES = KSRPrefController.m KSRSkins.m
KeyboardSkinReplacePreferences_INSTALL_PATH = /Library/PreferenceBundles
KeyboardSkinReplacePreferences_CFLAGS = -fobjc-arc
KeyboardSkinReplacePreferences_FRAMEWORKS = UIKit QuartzCore PhotosUI UniformTypeIdentifiers
KeyboardSkinReplacePreferences_PRIVATE_FRAMEWORKS = Preferences
include $(THEOS_MAKE_PATH)/bundle.mk
KeyboardSkinReplacePreferences_LDFLAGS = -lz
