# 键盘皮肤替换 — 作者 Pgg
# 无根 (rootless):  make package FINALPACKAGE=1 THEOS_PACKAGE_SCHEME=rootless
# 隐根 (roothide):  make package FINALPACKAGE=1 THEOS_PACKAGE_SCHEME=roothide

THEOS_PACKAGE_SCHEME ?= rootless
TARGET := iphone:clang:16.5:15.0
INSTALL_TARGET_PROCESSES = SpringBoard

ifeq ($(THEOS_PACKAGE_SCHEME),roothide)
ARCHS = arm64e
else
ARCHS = arm64 arm64e
endif

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = KeyboardSkinReplace
KeyboardSkinReplace_FILES = Tweak.x KSRSkins.m
KeyboardSkinReplace_CFLAGS = -fobjc-arc -Wno-deprecated-declarations
KeyboardSkinReplace_FRAMEWORKS = UIKit QuartzCore
include $(THEOS_MAKE_PATH)/tweak.mk

SUBPROJECTS += KeyboardSkinReplacePreferences
include $(THEOS_MAKE_PATH)/aggregate.mk

internal-stage::
	mkdir -p "$(THEOS_STAGING_DIR)/DEBIAN"
	cp layout/DEBIAN/postinst "$(THEOS_STAGING_DIR)/DEBIAN/postinst"
	chmod 755 "$(THEOS_STAGING_DIR)/DEBIAN/postinst"
