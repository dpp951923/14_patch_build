// MotionEngine.m —— 见 14_CoreMotion注入_tweak设计.md
//
//  全部输出都是 elapsed 时间的纯函数：同一次会话内任意两次调用只要时间不同，
//  值就不同；不依赖后台线程、不依赖真实传感器、不会因为掉帧而"卡住不动"。
//
//  【iOS 16.7.16 rootless 适配补丁】
//  原代码把种子写到 /var/mobile/Library/Preferences/motionspoof.seed。
//  tweak 被注入到 App 后运行在 App 自己的沙盒里，写不了这个全局路径，
//  结果每次启动都重新随机，种子不稳定。改成 App 容器内的路径：
//
//      - (uint64_t)loadSeed {
//          static NSString *const kPath = @"/var/mobile/Library/Preferences/motionspoof.seed";
//          NSString *s = [NSString stringWithContentsOfFile:kPath encoding:NSUTF8StringEncoding error:nil];
//
//  改成：
//
//      - (uint64_t)loadSeed {
//          NSString *dir  = [NSHomeDirectory() stringByAppendingPathComponent:@"Library/Preferences"];
//          [[NSFileManager defaultManager] createDirectoryAtPath:dir
//                                    withIntermediateDirectories:YES attributes:nil error:nil];
//          NSString *kPath = [dir stringByAppendingPathComponent:@"motionspoof.seed"];
//          NSString *s = [NSString stringWithContentsOfFile:kPath encoding:NSUTF8StringEncoding error:nil];
//
//  其余逻辑不用动（末尾 writeToFile 那段保持不变）。
