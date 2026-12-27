<div align="center">

# 💡 iQOO 15 Ultra 背面常亮氛围灯定时开关

**免 Root · 零广告 · 黑屏真断电 · 亮屏快闪恢复呼吸跑马灯**

![Device](https://img.shields.io/badge/设备-iQOO%2015%20Ultra%20(V2546A)-orange?style=flat-square)
![OS](https://img.shields.io/badge/系统-OriginOS%207%20(Android%2017)-blue?style=flat-square)
![Root](https://img.shields.io/badge/Root-免%20Root-brightgreen?style=flat-square)
![Tool](https://img.shields.io/badge/依赖-Automate%20免费版-2EA44F?style=flat-square)
![License](https://img.shields.io/badge/License-MIT-lightgrey?style=flat-square)

</div>

---

## ✨ 为什么要折腾这个？

iQOO 15 Ultra 背面的氛围灯平时常亮（尤其是紫色呼吸跑马灯）挺好看，但 OriginOS 7 里只有来电/通知/游戏这类特定场景才给设生效时段，**「常亮」模式偏偏没有定时开关**。晚上睡觉忘了关，不仅黑漆漆的宿舍里晃眼，亮一通宵也白掉电；每天睡前手动关、醒来手动开又太麻烦。

折腾了几天、踩遍了橘子 7 底层的各种坑（什么改了设置项物理灯珠不灭、第三方广播被 Android 17 拦了、一键清理把服务杀崩溃、系统休眠把早 8 点冻迟 24 分钟……），终于打磨出这套**全自动、免 Root、基本零耗电**的稳态方案，分享给同样被这事烦到的酷友/机友。

---

## 🎯 实际效果

- 🌙 **每晚 `00:00` 自动灭灯（纯后台无感）**
  - 锁屏、黑屏照样直接切断背面物理灯珠供电，**完全不亮屏、零弹窗、不打扰睡觉**；哪怕半夜 12 点正在打游戏也毫无感知，灯自己悄无声息就灭了。
- ☀️ **每天 `08:00` 自动亮灯（含紫色呼吸跑马灯）**
  - 如果 8 点你还在睡，流程会零耗电静默等着，**绝不提前亮屏吵你**；
  - 等你 8 点后第一次解锁手机的瞬间，自动快闪约 **`0.7 秒`** 控制台把物理灯和呼吸动效真正点亮，随后自动按返回退回原界面。
- 🛡️ **自带防翻车机制**
  - 全局 `Failure catch` + 15 秒自动重试，遇到偶发异常绝不会永久停机；
  - 自带「当前时间二次校验」，防止手机重启/恢复时把昨晚错过的关灯事件误触发到白天；
  - 定时走 `Alarm clock` 闹钟级通道，不被系统冻结推迟，实测全天后台耗电 `< 0.1%`（12 小时 CPU 累计运行不到 0.05 秒）。

---

## 🧠 踩坑原理（不想看可直接跳过）

在 iQOO 15 Ultra（`V2546A` / OriginOS 7）上实测 `VivoLightManagerService` 后，摸清了它一套挺奇葩的逻辑：

1. 控制常亮开关的底层键值是 `secure` 层的：
   - 开关：`vivo_rear_atmosphere_light_effect_toggle_state`（`0` 关 / `1` 开）
   - 亮度：`vivo_rear_lighting_effects_brightness_progress`（`0 ~ 100`）
2. **后台直接改 `0/1` 没用**：只改配置项，设置里的 UI 开关会动，但**背面物理灯珠根本不听话**。
3. **免 Root 真灭 & 真亮的正确姿势**：
   - **真灭灯**：Android 17 拦截了第三方 App 直接发系统关灯广播 `com.vivo.MOOD_VLIGHT_DATA_CH`。但开启常亮时，系统会在通知栏挂一条 `android (uid=1000)` 的常驻通知（通道 `light_atomosphere_channel` / tag `VLIGHT_MOOD`，“气氛光效已开启”），上面自带原生「关闭」按钮。让 Automate 纯后台触发这个按钮，实际执行者是系统自己，**锁屏黑屏 7ms 直接断硬件电**。
   - **真亮灯**：底层把直接点灯接口锁在了系统签名里，免 Root 下必须让 `控制台`（`com.vivo.vivoconsole/.MainActivity`）短暂切到前台（实测 15U 冷启动只要 ~220ms，留余量设 `450ms + 250ms`），再写入 `1`，物理灯珠和呼吸跑马灯就会稳稳亮起来。

```mermaid
flowchart TD
    A[开始 Flow beginning] --> B[全局异常捕获 Failure catch]
    B -->|正常| C{到达 00:00 / 08:00 ?}
    B -->|任何异常| E[等待 15 秒自愈] --> B

    C -->|00:00 进入熄灯时段| D{二次校验: 当前确实在 00:00~08:00 ?}
    D -->|是| F[查系统常驻通知 VLIGHT_MOOD]
    F -->|找到| G[纯后台触发原生 关闭 按钮] --> H[补发广播] --> C
    F -->|未找到| H
    D -->|否: 过滤过期事件| I

    C -->|08:00 离开熄灯时段| I{手机已解锁 ?}
    I -->|否| J[静默等待首次解锁] --> K
    I -->|是| K[快闪控制台 0.45s → 写入 toggle=1 → 等 0.25s → 自动返回] --> C
```

---

## 📦 仓库文件说明

| 文件 | 用途 |
| :--- | :--- |
| `flows/RearLight_00_08.flo` | 已经连好线的 Automate 流程文件，导入即用（默认 00:00 关、08:00 开，共 13 个块） |
| `scripts/grant_permissions.ps1` | Windows 一键 ADB 授权脚本（自动保留已有无障碍服务如 GKD） |
| `scripts/grant_permissions.sh` | macOS / Linux 一键 ADB 授权脚本 |
| `scripts/rollback.ps1` | 一键撤销授权脚本（以后不想用了可以干净还原） |

---

## 🚀 保姆级配置步骤（3 分钟搞定）

### 第一步：装软件 & 导入流程
1. 手机安装 **Automate**（认准开发者 **LlamaLab**，Google Play 或可信渠道下载，免费版支持 30 块以内永久免费、无广告）。
2. 把本仓库里的 `flows/RearLight_00_08.flo` 传到手机，点击用 **Automate** 导入。
3. 打开 Automate 左上角 **`≡ → Settings`**：
   - 勾选 **`Run on system startup`**（重启手机后自动恢复）
   - 把 **`Timing accuracy workaround`** 改成 **`Alarm clock`**（核心！防止被橘子系统休眠冻结推迟）

### 第二步：连电脑跑一次 ADB 授权
手机打开「设置 → 系统管理 → 开发者选项 → **USB 调试**」，数据线连电脑，在电脑终端里运行对应脚本：

**Windows（PowerShell）：**
```powershell
.\scripts\grant_permissions.ps1
```

**macOS / Linux：**
```bash
chmod +x ./scripts/grant_permissions.sh
./scripts/grant_permissions.sh
```

> 跑完就可以**直接拔线、关掉 USB 调试**，权限会永久保留，重启不掉。

### 第三步：OriginOS 防杀设置（最容易踩坑，一定要做！）
橘子系统对后台管得很严，不配这三项，重启或点一键清理就会把服务杀掉：
1. **i管家 / 权限管理 → 权限**：找到 Automate，把 **自启动、悬浮窗、锁屏显示、后台弹出界面** 这 4 项全部打开。
2. **应用信息 → Automate → 电量 → 后台耗电管理**：设为 **允许后台高耗电**（只是防止被冻死，不会真的耗电）。
3. **多任务界面（后台卡片）**：上滑进入多任务，找到 Automate 卡片，点顶部下拉箭头 **加锁（🔒）**——以后随便点小扫把「一键清理」都不会误杀它。

### 第四步：启动运行
回到 Automate 点进 **`RearLight_00_08`**，确认下面 **Privileges** 列表里的权限全部打勾，点 **`START`** 即可。看到按钮变成 **`STOP (1)`** 就大功告成！

---

## ⚙️ 想改其他开关时间？

进 Automate 点开 `RearLight_00_08` → 点右下角蓝色铅笔进流程图，找到里面那两个 **`Time window?`** 块（主等待块 `#2` 和二次校验块 `#20`），把两个块里的数值改成一样的就行：

| 想要的效果 | `Time of day`（关灯起始秒数） | `Duration`（熄灯时长秒数） |
| :--- | :--- | :--- |
| **00:00 关 → 08:00 开**（默认） | `0` | `28800`（8 小时） |
| **23:00 关 → 07:00 开** | `82800` | `28800`（8 小时） |
| **23:30 关 → 08:00 开** | `84600` | `30600`（8.5 小时） |
| **01:00 关 → 09:00 开** | `3600` | `28800`（8 小时） |

> 计算公式：`Time of day = 小时 × 3600 + 分钟 × 60`，`Duration = 熄灯小时数 × 3600`。

---

## ❓ 常见问题 & 注意事项

- **通知栏里那条「气氛光效已开启」能点「本次不再提醒」吗？**
  **千万别点！** 放着不管就行（可以折叠/静音），半夜 0 点纯后台灭灯靠的就是它上面的原生关闭按钮；每天自动开关一次会自动续期，不会过期。
- **开灯那 0.7 秒快闪能不能纯后台不弹界面？**
  免 Root 下不行，底层把直接亮灯接口锁死了，只能闪一下控制台。不过每天也就醒来第一次解锁那 0.7 秒，基本眨个眼就回桌面了。
- **其他 iQOO / vivo（OriginOS）机型能用吗？**
  原理大概率相通，如果旧机型冷启动控制台慢一点导致偶尔没点亮，把流程图里的 `Delay 450ms` 和 `Delay 250ms` 稍微调大到 `800ms` 和 `500ms` 就稳了。
- **会伤系统或影响保修/OTA 吗？**
  完全不会。不 Root、不改系统文件，只用安卓标准权限，哪天不想要了直接卸载 Automate（或跑一下 `scripts/rollback.ps1`）就干干净净。

---

如果帮到了你，欢迎顺手点个 ⭐ **Star**！有其他机型的适配反馈也欢迎提 Issue。
