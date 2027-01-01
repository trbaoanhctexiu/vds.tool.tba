TARGET := iphone:clang:latest:14.0
INSTALL_TARGET_PROCESSES = VideoStar

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = ToolVDS

ToolVDS_FILES = Tweak.xm
ToolVDS_FRAMEWORKS = UIKit Foundation QuartzCore CoreGraphics

include $(THEOS_MAKE_PATH)/tweak.mk
