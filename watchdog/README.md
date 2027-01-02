# 背灯调度恢复

用于 iQOO 15 Ultra（V2546A、OriginOS 7）上的 [Automate 背灯定时流程](../README.md)。系统清理 Automate 后，恢复工具会在本机时间 **23:58 和 07:58** 检查 Automate 的无障碍服务，尝试重新绑定已授权但掉线的服务，再请求 Automate 恢复运行中的流程。

检查时间为默认的 **00:00 关灯、08:00 后首次解锁亮灯**预留两分钟。如果你自定义了灯控时间，可以在 [Watchdog.java](Watchdog.java) 中调整检查时间并重新构建。

## 下载和安装

[下载 RearLightWatchdog.apk](https://raw.githubusercontent.com/Santosjorgenson/iqoo15u-rear-light-scheduler/main/watchdog/RearLightWatchdog.apk)

APK 的 SHA-256 为 `f0bca2dedfdb26b788999c2e061a24cdcc1663b098b38ae359ab34e5fc8ffec1`。这是本地签名的 APK。源码和 [权限声明](AndroidManifest.xml) 都在这个目录。

1. 按项目的 [Automate 使用说明](../README.md#怎么用)导入并启动背灯流程。给 Automate 开启无障碍、通知使用权和精确闹钟，把 `Timing accuracy workaround` 设为 `Alarm clock`。
2. 安装恢复工具 APK。也可以在启用 USB 调试后，使用 [Android Platform-Tools](https://developer.android.com/tools/releases/platform-tools)，在 APK 所在目录运行下面的命令。手机如有安装或调试确认，按系统提示处理。
3. 在「i管家 → 权限管理」开启**背灯调度恢复的自启动**和 **Automate 的关联启动**，确认 Automate 的自启动仍开启。
4. 在「设置 → 电池 → 后台耗电管理」为**背灯调度恢复**和 **Automate** 选择「允许后台耗电」。
5. 打开「背灯调度恢复」，按提示允许「闹钟和提醒」。页面显示「恢复闹钟已设置」后，可关闭 USB 调试。

~~~text
adb devices
adb install -r RearLightWatchdog.apk
adb shell pm grant local.rearlight.watchdog android.permission.WRITE_SECURE_SETTINGS
~~~

如果从手机界面安装 APK，仍须运行最后一条授权命令。`WRITE_SECURE_SETTINGS` 本身可以修改系统安全设置。这份源码用它读取和写回无障碍服务名单，重新绑定 Automate 时保留其他服务。恢复工具无需 Root、网络权限或通知读取权限。Automate 的权限仍按主项目说明设置。

## 真机验证和停用

已在 iQOO 15 Ultra 上锁屏熄屏，用 ADB 模拟结束 Automate 进程，再由临时恢复闹钟自动恢复。临时灯控流程随后在熄屏时关灯，开灯闹钟触发后等到首次解锁才开灯。

恢复检查在每天两个预设时间执行。手动强行停止应用、撤销闹钟权限或启用更严格的省电策略，都可能影响后台恢复。

直接卸载「背灯调度恢复」即可停用并撤销它的权限。也可以保留应用，单独撤销安全设置权限。撤销后，恢复工具无法重新绑定掉线的无障碍服务。

~~~text
adb shell pm revoke local.rearlight.watchdog android.permission.WRITE_SECURE_SETTINGS
~~~

## 从源码构建

在 Windows 上安装 JDK 11 或更高版本、Android SDK Platform 35 和 Build-Tools 35.0.1，然后执行：

~~~powershell
.\build.ps1 -AndroidSdk "C:\path\to\Android\Sdk" -Jdk "C:\path\to\jdk"
~~~

脚本生成 `build/RearLightWatchdog-unsigned.apk`。使用自己的 Android 应用签名密钥签名后即可安装。若自行签名的 APK 与这里下载的 APK 签名不同，切换前需卸载旧版，再重新授权。后续更新请使用同一签名密钥。
