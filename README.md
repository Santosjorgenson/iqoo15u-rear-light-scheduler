<div align="center">

# 💡 iQOO 15 Ultra 背面常亮氛围灯定时开关

**免 Root · 零广告 · 黑屏真断电 · 亮屏 0.7 秒快闪恢复呼吸跑马灯**

![Device](https://img.shields.io/badge/设备-iQOO%2015%20Ultra%20(V2546A)-orange?style=flat-square)
![OS](https://img.shields.io/badge/系统-OriginOS%207%20(Android%2017)-blue?style=flat-square)
![Root](https://img.shields.io/badge/Root-免%20Root-brightgreen?style=flat-square)
![Tool](https://img.shields.io/badge/依赖-Automate%20免费版-2EA44F?style=flat-square)
![License](https://img.shields.io/badge/License-MIT-lightgrey?style=flat-square)

<br/>

**[🎛️ 在线自定义开关时间 & 一键生成 `.flo`](https://santosjorgenson.github.io/iqoo15u-rear-light-scheduler/)** &nbsp;|&nbsp; **[📦 Releases 直接下载（默认 00:00~08:00）](https://github.com/Santosjorgenson/iqoo15u-rear-light-scheduler/releases/latest)**

</div>

---

## ✨ 为什么要折腾这个？

iQOO 15 Ultra 背面的氛围灯平时常亮（尤其是紫色呼吸跑马灯）挺好看，但 OriginOS 7 里只有来电/通知/游戏这类特定场景才给设生效时段，**「常亮」模式偏偏没有定时开关**。晚上睡觉忘了关，黑漆漆的宿舍里不仅晃眼，亮一通宵也白掉电；每天睡前手动关、醒来手动开又太麻烦。

折腾了几天、踩遍了橘子 7 底层的各种坑（改了设置项物理灯珠不灭、第三方广播被 Android 17 拦了、一键清理把服务杀崩溃、系统休眠把早 8 点冻迟 24 分钟……），终于打磨出这套**全自动、免 Root、基本零耗电**的稳态方案，顺手还做了个**可视化时间配置网页**，不用手算秒数就能直接生成属于你作息的 `.flo` 文件。

---

## 🎯 实际效果

- 🌙 **每晚到点自动灭灯（纯后台无感）**
  - 锁屏、黑屏照样直接切断背面物理灯珠供电，**完全不亮屏、零弹窗、不打扰睡觉**；哪怕半夜还在打游戏也毫无感知，灯自己悄无声息就灭了。
- ☀️ **每天早上自动亮灯（含紫色呼吸跑马灯）**
  - 如果到点时你还在睡，流程会零耗电静默等着，**绝不提前亮屏吵你**；
  - 等你醒后第一次解锁手机的瞬间，自动快闪约 **`0.7 秒`** 控制台把物理灯和呼吸动效真正点亮，随后自动按返回退回原界面。
- 🛡️ **自带防翻车机制**
  - 全局 `Failure catch` + 15 秒自动重试，遇到偶发异常绝不会永久停机；
  - 自带「当前时间二次校验」，防止手机重启/恢复时把昨晚错过的关灯事件误触发到白天；
  - 定时走 `Alarm clock` 闹钟级通道，不被系统冻结推迟，实测全天后台耗电 `< 0.1%`（12 小时 CPU 累计运行不到 0.05 秒）。

---

## 🚀 保姆级上手（3 分钟搞定）

### 第一步：下载你的专属 `.flo` 流程文件
- **想自定义时间（推荐）**：直接打开 **[🎛️ 在线时间配置页](https://santosjorgenson.github.io/iqoo15u-rear-light-scheduler/)**，选好你每天的关灯/开灯时间和快闪速度，点一下按钮纯本地生成专属 `.flo` 文件（比如 `RearLight_2330_0800.flo`）。
- **直接用默认 00:00 关 → 08:00 开**：直接去 **[Releases 页面](https://github.com/Santosjorgenson/iqoo15u-rear-light-scheduler/releases/latest)** 下载现成的 `RearLight_00_08.flo` 和一键授权脚本，不用克隆仓库。

### 第二步：装 Automate & 导入流程
1. 手机安装 **Automate**（认准开发者 **LlamaLab**，Google Play 或可信渠道下载，30 块以内永久免费、无广告）。
2. 把下载好的 `.flo` 文件传到手机，点击用 **Automate** 导入。
3. 打开 Automate 左上角 **`≡ → Settings`**：
   - 勾选 **`Run on system startup`**（重启手机后自动恢复）
   - 把 **`Timing accuracy workaround`** 改成 **`Alarm clock`**（核心！防止被橘子系统休眠冻结推迟）

### 第三步：连电脑跑一次 ADB 授权
手机打开「设置 → 系统管理 → 开发者选项 → **USB 调试**」，数据线连电脑，运行从 Releases 下载的脚本：

**Windows（PowerShell）：**
```powershell
.\grant_permissions.ps1
```

**macOS / Linux：**
```bash
chmod +x ./grant_permissions.sh
./grant_permissions.sh
```

> 授权是一次性操作，跑完即可**拔线、关掉 USB 调试**，权限永久保留，重启不掉。

### 第四步：OriginOS 防杀设置（最容易踩坑，一定要做！）
橘子系统对后台管得很严，不配这三项，重启或点一键清理就会把服务杀掉：
1. **i管家 / 权限管理 → 权限**：找到 Automate，把 **自启动、悬浮窗、锁屏显示、后台弹出界面** 这 4 项全部打开。
2. **应用信息 → Automate → 电量 → 后台耗电管理**：设为 **允许后台高耗电**（只是防止被冻死，不会真的耗电）。
3. **多任务界面（后台卡片）**：上滑进入多任务，找到 Automate 卡片，点顶部下拉箭头 **加锁（🔒）**——以后随便点小扫把「一键清理」都不会误杀它。

### 第五步：启动运行
回到 Automate 点进导入的流程，确认下方 **Privileges** 列表全部打勾，点 **`START`** 变成 **`STOP (1)`** 就大功告成！

---

## 🔍 流程图全览（13 块透明可审查）

由于 `.flo` 是 Automate 的二进制流程文件，这里直接放出完整的 13 个积木块截图和逐块说明，**无任何联网、无数据收集、100% 本地动作**，放心导入：

<div align="center">
  <img src="assets/flowchart.png" alt="Automate RearLight_00_08 完整 13 块流程图" width="460" />
</div>

| 块编号 | 块名称 | 作用说明 |
| :---: | :--- | :--- |
| `#1` | `Flow beginning` | 流程入口 |
| `#18` | `Catch failure` | 全局异常捕获，任何一步偶发报错都不会导致流程停机 |
| `#19` | `Delay 15s awake` | 捕获异常后等 15 秒自动回到 `#18` 重新守候 |
| `#2` | `When in time window` | 监听每天关灯 / 开灯两个精确时间节点（走 `Alarm clock`） |
| `#20` | `Is in time window (Immediately)` | 二次校验当前是否真的在熄灯时段，防止过期事件白天误关灯 |
| `#13` | `Has notification "android"` | 查找系统常驻通知（通道 `light_atomosphere_channel`） |
| `#12` | `Action notification nid` | 纯后台触发该系统通知的原生「关闭」按钮（`uid=1000` 真断硬件电） |
| `#5` | `Send broadcast` | 补发一次状态同步广播后返回 `#2` |
| `#11` / `#6` | `Is / When device unlocked` | 到开灯点时检查是否已解锁；锁屏中则零耗电静默等到首次解锁 |
| `#7` | `Start app (vivoconsole)` | 拉起 `com.vivo.vivoconsole/.MainActivity` 到前台触发硬件点灯 |
| `#8` | `Delay 450ms awake` | 等待控制台就绪（实测 15U 冷启动 ~220ms，留足余量） |
| `#4` | `Set setting` | 写入 `secure/vivo_rear_atmosphere_light_effect_toggle_state = 1` |
| `#9` / `#10` | `Delay 250ms` + `Interact Back` | 等待灯效激活后自动按返回键退回原界面，循环回 `#2` |

---

## 🧠 底层踩坑原理（极客向）

在 iQOO 15 Ultra（`V2546A` / OriginOS 7）上实测 `VivoLightManagerService` 后，发现两个系统级坑：

1. **后台直接写开关没用**：开关对应 `settings put secure vivo_rear_atmosphere_light_effect_toggle_state 0|1`（亮度是 `vivo_rear_lighting_effects_brightness_progress`），但后台直接写只改设置 UI，不真正控制背面硬件 LED。
2. **免 Root 真灭 & 真亮的破局点**：
   - **真灭灯**：Android 17 拦截了第三方直接发 `com.vivo.MOOD_VLIGHT_DATA_CH`。但开启常亮时系统会挂一条 `android (uid=1000)` 常驻通知（“气氛光效已开启”），Automate 纯后台点击它的原生「关闭」`PendingIntent`，由系统自己断电，**黑屏锁屏 7ms 真灭**。
   - **真亮灯**：底层把直接亮灯接口锁在了系统签名里，免 Root 下拉起 `控制台` 到前台 0.45 秒再写 `1` 即可点亮物理灯珠 + 恢复紫色呼吸跑马灯，再过 0.25 秒自动返回。

---

## ❓ 常见问题 & 注意事项

- **通知栏里那条「气氛光效已开启」能点「本次不再提醒」吗？**
  **千万别点！** 放着不管就行（可以折叠/静音），半夜纯后台灭灯靠的就是它上面的原生关闭按钮；每天自动开关一次会自动续期，不会过期。
- **其他 iQOO / vivo（OriginOS）机型能用吗？**
  原理大概率相通。如果旧机型冷启动控制台慢一点导致偶尔未点亮，直接在 **[在线生成器](https://santosjorgenson.github.io/iqoo15u-rear-light-scheduler/)** 里勾选 **「稳妥 1.3 秒」** 生成新版 `.flo` 即可。
- **会伤系统或影响保修 / OTA 吗？**
  完全不会。不 Root、不改系统文件，只用安卓标准权限，哪天不想用了卸载 Automate（或跑一次 `rollback.ps1`）即可完全还原。

---

## 📦 仓库结构

```text
.
├── docs/
│   └── index.html               # GitHub Pages 在线时间配置 & .flo 二进制生成器
├── assets/
│   └── flowchart.png            # Automate 完整 13 块流程图截图
├── flows/
│   └── RearLight_00_08.flo      # 默认版 Automate 流程文件（00:00 关 / 08:00 开）
├── scripts/
│   ├── grant_permissions.ps1    # Windows 一键 ADB 授权脚本（保留 GKD 等已有无障碍）
│   ├── grant_permissions.sh     # macOS / Linux 一键 ADB 授权脚本
│   └── rollback.ps1             # 一键撤销授权脚本
├── LICENSE
└── README.md
```

如果帮到了你，欢迎顺手点个 ⭐ **Star**！其他机型的实测反馈也欢迎提 Issue。
