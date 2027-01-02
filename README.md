<div align="center">

# iQOO 15 Ultra 背面常亮氛围灯定时开关

![Device](https://img.shields.io/badge/Device-iQOO%2015%20Ultra%20(V2546A)-orange?style=flat-square)
![OS](https://img.shields.io/badge/OS-OriginOS%207%20(Android%2017)-blue?style=flat-square)
![Root](https://img.shields.io/badge/Root-No%20Root-brightgreen?style=flat-square)
![License](https://img.shields.io/badge/License-MIT-lightgrey?style=flat-square)

<br/>

**[在线选时间生成 `.flo`](https://santosjorgenson.github.io/iqoo15u-rear-light-scheduler/)** &nbsp;|&nbsp; **[Releases 直接下载](https://github.com/Santosjorgenson/iqoo15u-rear-light-scheduler/releases/latest)**

</div>

---

## 干嘛用的

iQOO 15 Ultra 背面常亮氛围灯挺好看，但 OriginOS 7 只给来电、通知、游戏这类场景做了生效时段，**常亮模式没有定时开关**。晚上忘关晃眼还白耗电，天天手动开关又太麻烦。

这套方案基于免费版 [Automate (LlamaLab)](https://play.google.com/store/apps/details?id=com.llamalab.automate)（15 个块，不超免费版 30 块限制、无广告、免 Root）：

- **晚上到点关灯（默认 00:00）**：锁屏黑屏照样直接断背面物理灯电，不亮屏、无弹窗。
- **早上到点开灯（默认 08:00）**：8 点还在睡就静默等着不亮屏；醒来第一次解锁的瞬间，快闪约 `0.7s` 控制台把物理灯和呼吸跑马灯点亮，然后自动返回原界面。
- **防停机**：带全局 `Failure catch`（报错等 15 秒自动恢复）和当前时间二次校验，不会莫名其妙停掉，也不会在白天误触发昨晚的关灯。

---

## 怎么用

先选时间拿到 `.flo` 文件：
- **想自定义时间**：打开 **[在线生成器网页](https://santosjorgenson.github.io/iqoo15u-rear-light-scheduler/)**，选好关灯和开灯时间，点下载即可，不用自己算秒数。
- **直接用 00:00 关 / 08:00 开**：去 **[Releases](https://github.com/Santosjorgenson/iqoo15u-rear-light-scheduler/releases/latest)** 直接下 `RearLight_00_08.flo`。

然后在手机上装好 **Automate (LlamaLab)**、导入 `.flo`，进左上角 `≡ → Settings` 勾上 **`Run on system startup`**，把 **`Timing accuracy workaround`** 改成 **`Alarm clock`**（防止被系统冻结推迟）。

接下来做一次授权（安卓不让普通软件直接改系统隐藏开关，只需授一次，重启不掉），按自己的习惯二选一：

### 方式 A：新手（Windows 插线双击）
1. 手机进「设置 → 关于手机 → 版本信息」连点 7 次「软件版本号」，再去「系统管理 → 开发者选项」打开 **USB 调试**，数据线连电脑并在手机上点允许。
2. 去 [Releases](https://github.com/Santosjorgenson/iqoo15u-rear-light-scheduler/releases/latest) 下载 **`grant_permissions_win.bat`**，直接双击运行（电脑没装 ADB 会自动拉取谷歌官方工具，不用配环境变量）。
3. 跑完拔线、关掉 USB 调试。

### 方式 B：玩机党 / 免电脑（Shizuku / 黑阈 / 无线调试）
其实只有改系统设置这一条权限手机界面里点不了，直接跑这一行就行：
```bash
pm grant com.llamalab.automate android.permission.WRITE_SECURE_SETTINGS
```
剩下的无障碍、悬浮窗、通知使用权、忽略电池优化，进 Automate 流程页点 Privileges 下面的勾跳系统设置开就行（macOS/Linux 插线也可以用仓库里的 `scripts/grant_permissions.sh`）。

### 最后一步：OriginOS 防杀（必须做，不然容易被清掉）
1. **i管家 / 权限管理 → 权限**：给 Automate 开 **自启动、悬浮窗、锁屏显示、后台弹出界面**。
2. **应用信息 → Automate → 电量 → 后台耗电管理**：选 **允许后台高耗电**。
3. **多任务界面**：找到 Automate 卡片，点顶部下拉箭头 **加锁（🔒）**，防止一键清理把通知监听和无障碍杀掉。

最后回到 Automate 点进流程，确认下方 Privileges 全勾，点 **`START`** 变成 **`STOP (1)`** 就可以不管了（流程会从下一个到达的开关时间点开始触发）。

---

## Automate 被系统清理后的恢复

如果 OriginOS 清理了 Automate，可以另外安装[背灯调度恢复工具](watchdog/README.md)。它在默认开关灯时间前两分钟检查并恢复 Automate。该页面包含 [APK 下载](watchdog/README.md#下载和安装)、源码和授权步骤。

---

## 流程图（15 块明文）

`.flo` 是二进制文件，这里直接放出完整 15 块结构图与逐块说明，无联网、无隐藏操作，可以自己核对：

<div align="center">
  <img src="assets/flowchart.svg" alt="RearLight_00_08 完整流程图" width="820" />
</div>

| 块 | 名称 | 作用 |
| :---: | :--- | :--- |
| `#1` | `Flow beginning` | 入口 |
| `#18` / `#19` | `Catch failure` + `Delay 15s` | 全局异常捕获，出错等 15 秒回到主循环，避免流程死掉 |
| `#2` | `When in time window` | 守候关灯 / 开灯两个时间点（走 `Alarm clock` 闹钟） |
| `#20` | `Is in time window (Immediately)` | 关灯前再确认一次当前时间，避免重启恢复时把昨晚关灯误触发在白天 |
| `#13` / `#12` / `#5` | `Notification posted?` + `Action` + `Broadcast` | 后台触发系统常驻通知 `light_atomosphere_channel` 的原生「关闭」按钮断电 |
| `#11` / `#6` | `Device unlocked?` | 到开灯点时检查是否已解锁；锁屏时静默等到首次解锁 |
| `#7` / `#8` / `#4` / `#9` / `#10` | `Start app` → `Delay` → `Set setting` → `Delay` → `Back` | 拉起 `vivoconsole` 前台 450ms，写 `toggle=1`，等 250ms 按返回退回 |

---

## 踩坑记录（技术备忘）

在 iQOO 15 Ultra（`V2546A` / OriginOS 7）上测出来的两个坑：

1. 常亮开关对应 `settings put secure vivo_rear_atmosphere_light_effect_toggle_state 0|1`（亮度为 `vivo_rear_lighting_effects_brightness_progress`），但**后台直接写 `0/1` 只改设置 UI，物理灯珠没反应**。
2. **关灯**：Android 17 会拦第三方发 `com.vivo.MOOD_VLIGHT_DATA_CH`。但灯开着时系统会挂一条 `android (uid=1000)` 常驻通知（“气氛光效已开启”），后台触发它自带的「关闭」按钮即可由系统自身断电，锁屏黑屏照样有效。
3. **开灯**：直接点灯接口被系统签名锁死了，免 Root 只能把 `com.vivo.vivoconsole/.MainActivity` 拉到前台短暂触发一下（15U 冷启动 ~220ms，留余量设 `450ms + 250ms`）。

---

## 注意事项

- 通知栏里那条 **「气氛光效已开启」别点「本次不再提醒」**（放着不管或折叠就行），半夜后台关灯要靠它的关闭按钮；万一不小心点了，进控制台手动关一次再开就会重新出来。
- 其他 iQOO / vivo 机型如果冷启动控制台慢一点导致偶尔没亮，在 [在线生成器](https://santosjorgenson.github.io/iqoo15u-rear-light-scheduler/) 里选 **1.3 秒** 版本就行。
- 不想要了直接卸载 Automate（或跑一次 `scripts/rollback.ps1` 撤销权限），不修改系统分区，不留残留。

## License

MIT
