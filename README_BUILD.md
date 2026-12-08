# 14_patch → iPhone 8 / iOS 16.7.16 rootless deb 构建说明

仓库：https://github.com/dpp951923/14_patch
内容：Theos tweak `MotionSpoof`（hook CoreMotion：CMAccelerometerData / CMGyroData /
CMDeviceMotion / CMAttitude / CMMotionActivity），把传感器读数替换成时间函数生成的
拟真数据（手抖 1/f 噪声 + 姿态事件 + 行走窗口），只改值不改投递节奏。

## 目标环境
- 设备：iPhone 8（iPhone10,1 / iPhone10,4，A11，arm64）
- 系统：iOS 16.7.16（16.x，palera1n 支持范围）
- 越狱：palera1n rootless（默认根目录 /var/jb）；roothide 也行但要改 scheme
- 包架构：iphoneos-arm64（rootless 自动）

## 上手前必须先改的 4 处（否则要么编译失败、要么装上不生效）
1. `Makefile` 里的注释 `//` → `#`
   make 不认识 `//`，会直接报 `missing separator`。
2. `Makefile`: `ARCHS = arm64`（A11 没有 arm64e 切片；多设备可写 `arm64 arm64e`）
3. `MotionSpoof.plist`: `Bundles` 里的 `com.bbb.ccc` → 目标 App 的 bundle id
   （原注释指向 X：`com.atebits.Tweetie2`）。不改 = tweak 不注入任何进程。
4. `control`: `Depends: mobilesubstrate | ellekit, firmware (>= 15.0)`
   iOS 15/16 rootless 的注入器是 ellekit，官方虚拟包名也要能命中。
5. 顺手修 `MotionEngine.m` 的种子路径（见 PATCH_seed_path.md），否则每次启动种子都变。

## GitHub Actions 构建
1. Fork 或新建仓库，把本目录的 `Makefile`、`control`、`MotionSpoof.plist`、
   `MotionTweak.xm`、`MotionEngine.h`、`MotionEngine.m` 拷进去。
2. 放入 `.github/workflows/build.yml`。
3. push 到 main（或 Actions 页面点 Run workflow）。
4. 跑完在 Actions → 该次 run → Artifacts 下载 `motionspoof-rootless-deb`。
5. 打 tag push 会自动挂到 Release：`git tag v1.0.0 && git push origin v1.0.0`。

## 安装（rootless）
```bash
# 手机上（NewTerm / ssh，root）
dpkg -i motionspoof_1.0.0_iphoneos-arm64.deb
# 或用 Sileo / Zebra / Filza 直接开 deb
killall -9 Twitter   # 或 sbreload 也行，但杀 App 就够
ls /var/jb/Library/MobileSubstrate/DynamicLibraries/   # 应看到 MotionSpoof.dylib + .plist
```
Sileo 装：把 deb 传到手机，用 Filza 点开 → 用 Sileo 打开 → 队列安装。

## 生效验证
```bash
# 1) 进程里有没有加载
frida -U -n Twitter -e "Process.enumerateModules().filter(m=>m.name.includes('Motion'))" 
# 或
ps aux | grep -i Twitter

# 2) 注入器是否正常
ls /var/jb/usr/lib/libellekit.dylib

# 3) 日志
log stream --predicate 'process == "Twitter"' --level debug | grep -i -E 'Motion|substrate'
```

## 常见报错
| 现象 | 原因 | 处理 |
|---|---|---|
| `missing separator` | Makefile 里 `//` 注释 | 换 `#` |
| `ldid: command not found` | runner 没装 ldid | `brew install ldid`，PATH 加 brew 的 ldid/bin |
| `TARGET iphoneos SDK not found` | 只装了 CommandLineTools | 用 `macos-14` runner 或 `xcode-select -s /Applications/Xcode.app` |
| 装上没反应 | filter plist 的 bundle id 是占位符 | 改成目标 App 真实 bundle id |
| App 一开就崩 | 目标 App 有反注入 / 用了 Swift 强校验 / 架构不匹配 | 确认 ARCHS 含 arm64；先只留 `CMAccelerometerData` 一个 hook 二分定位 |
| `dpkg: dependency problems` | 没装 ellekit | Sileo 装 ellekit / 加 `--force-depends` |
| 数值不变 | App 读的是 `CMMotionManager` 的私有通道或走了 `CMHeadphoneMotionManager` | 补 hook `CMMotionManager` 的 start 方法或对应数据类 |

## 本地构建（不想用 Actions）
- macOS：`brew install ldid` → `git clone --recursive https://github.com/theos/theos` →
  `export THEOS=~/theos` → `./build.sh`
- Windows：WSL2 + Ubuntu，装 theos、clang/llvm、ldid，`export THEOS` 后 `./build.sh`
  （Linux 上 arm64e 需要较新 clang；本目标只用 arm64，没问题）
