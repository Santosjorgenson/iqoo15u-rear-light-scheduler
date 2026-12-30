<#
.SYNOPSIS
    一键为 Automate (LlamaLab) 授予 iQOO 15 Ultra / OriginOS 7 定时氛围灯所需 ADB 权限。
.DESCRIPTION
    需提前连接手机并开启「USB 调试」。授权后可拔线并关闭 USB 调试，权限永久保留。
#>

param(
    [string]$AdbPath = "adb"
)

$ErrorActionPreference = "Stop"
$pkg = "com.llamalab.automate"

function Invoke-CheckedAdb {
    & $AdbPath @args
    if ($LASTEXITCODE -ne 0) {
        throw "ADB command failed (exit $LASTEXITCODE): adb $args"
    }
}

Write-Host "[1/6] 检查 ADB 设备连接..." -ForegroundColor Cyan
$devices = Invoke-CheckedAdb devices
if (-not ($devices -match "\tdevice$")) {
    Write-Error "未检测到已授权的 ADB 设备，请确认数据线已连接、已开启 USB 调试并在手机端点击允许。"
    exit 1
}

Write-Host "[2/6] 检查 Automate 是否已安装..." -ForegroundColor Cyan
$installed = Invoke-CheckedAdb shell pm list packages $pkg
if (-not ($installed -match $pkg)) {
    Write-Error "手机上未安装 Automate ($pkg)，请先安装后再运行本脚本。"
    exit 1
}

Write-Host "[3/6] 授予 WRITE_SECURE_SETTINGS / 悬浮窗 / 精确闹钟 / 后台运行权限..." -ForegroundColor Cyan
Invoke-CheckedAdb shell pm grant $pkg android.permission.WRITE_SECURE_SETTINGS
Invoke-CheckedAdb shell appops set $pkg SYSTEM_ALERT_WINDOW allow
Invoke-CheckedAdb shell appops set $pkg SCHEDULE_EXACT_ALARM allow
Invoke-CheckedAdb shell appops set $pkg RUN_ANY_IN_BACKGROUND allow
Invoke-CheckedAdb shell appops set $pkg WAKE_LOCK allow
Invoke-CheckedAdb shell appops set $pkg AUTO_REVOKE_PERMISSIONS_IF_UNUSED ignore

Write-Host "[4/6] 加入系统电池优化白名单（免 Doze 休眠）..." -ForegroundColor Cyan
Invoke-CheckedAdb shell dumpsys deviceidle whitelist +$pkg

Write-Host "[5/6] 启用 Automate 通知使用权监听服务（用于 00:00 后台静默断硬件电）..." -ForegroundColor Cyan
Invoke-CheckedAdb shell cmd notification allow_listener "$pkg/$pkg.AutomateNotificationListenerService"
Invoke-CheckedAdb shell cmd notification allow_listener "$pkg/$pkg.AutomateNotificationListenerServiceKitKat"
Invoke-CheckedAdb shell cmd notification allow_dnd $pkg

Write-Host "[6/6] 安全追加 Automate 无障碍服务（保留已有无障碍如 GKD 不被覆盖）..." -ForegroundColor Cyan
$accSvc = "$pkg/$pkg.AutomateAccessibilityService"
$currentAcc = (Invoke-CheckedAdb shell settings get secure enabled_accessibility_services).Trim()
if ([string]::IsNullOrWhiteSpace($currentAcc) -or $currentAcc -eq "null") {
    $newAcc = $accSvc
} elseif (($currentAcc -split ":") -notcontains $accSvc) {
    $newAcc = "$currentAcc`:$accSvc"
} else {
    $newAcc = $currentAcc
}
Invoke-CheckedAdb shell settings put secure enabled_accessibility_services $newAcc
Invoke-CheckedAdb shell settings put secure accessibility_enabled 1

Write-Host "`n✅ ADB 权限全部授予完成！" -ForegroundColor Green
Write-Host "请务必在手机上额外确认 3 项 OriginOS 防杀设置：" -ForegroundColor Yellow
Write-Host "  1. 权限管理：给 Automate 开启【自启动】【悬浮窗】【锁屏显示】【后台弹出界面】"
Write-Host "  2. 应用信息 → Automate → 电量 → 后台耗电管理：设为【允许后台高耗电】"
Write-Host "  3. 多任务界面（后台卡片）：给 Automate 加锁（🔒），防一键清理误杀"
