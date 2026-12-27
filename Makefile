THEOS ?= $(HOME)/theos
TARGET := iphone:clang:latest:14.0
ARCHS := arm64 arm64e

include $(THEOS)/makefiles/common.mk

LIBRARY_NAME = SafeESP
SafeESP_FILES = src/SafeESP.mm
SafeESP_CFLAGS = -fobjc-arc
SafeESP_CCFLAGS = -std=c++17
SafeESP_FRAMEWORKS = UIKit QuartzCore
SafeESP_INSTALL_PATH = /usr/local/lib

include $(THEOS_MAKE_PATH)/library.mk
