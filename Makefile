# MotionSpoof —— CoreMotion 注入
# 目标设备：iPhone 8 (iPhone10,1 / iPhone10,4, A11, 纯 arm64)，iOS 16.7.16
# 越狱形态：palera1n rootless（checkm8），装到 /var/jb
# 只在目标 App 进程内注入，不做全局注入
#
# 注意：make 的注释符是 #，不能用 //，否则报 "missing separator"（原仓库就是这个问题）

ARCHS = arm64
# 若还要兼顾 A12+ 设备：ARCHS = arm64 arm64e

# 部署目标：16.7.16 属 16.x，这里写 15.0 作为最低兼容线
TARGET = iphone:clang:latest:15.0

# 安装/覆盖后自动杀掉的进程名（进程名，不是 bundle id）
INSTALL_TARGET_PROCESSES = Twitter

# 无根越狱：产物装到 /var/jb，Architecture 自动变成 iphoneos-arm64
THEOS_PACKAGE_SCHEME = rootless
# roothide 越狱改这里：THEOS_PACKAGE_SCHEME = roothide

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = MotionSpoof
MotionSpoof_FILES = MotionTweak.xm MotionEngine.m
MotionSpoof_CFLAGS = -fobjc-arc -Wno-unused-variable
MotionSpoof_FRAMEWORKS = Foundation UIKit CoreMotion
MotionSpoof_PRIVATE_FRAMEWORKS =

include $(THEOS_MAKE_PATH)/tweak.mk
