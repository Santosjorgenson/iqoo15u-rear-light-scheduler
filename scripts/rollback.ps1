<#
.SYNOPSIS
    一键撤销通过 grant_permissions.ps1 给 Automate 授予的 ADB 权限与白名单（不误伤其他无障碍服务）。
#>

param(
    [string]$AdbPath = "adb"
)

$ErrorActionPreference = "Stop"
$pkg = "com.llamalab.automate"
$accSvc = "$pkg/$pkg.AutomateAccessibilityService"

function Invoke-CheckedAdb {
    & $AdbPath @args
    if ($LASTEXITCODE -ne 0) {
        throw "ADB command failed (exit $LASTEXITCODE): adb $args"
    }
}

Write-Host "正在撤销 Automate 权限与白名单..." -ForegroundColor Cyan
Invoke-CheckedAdb shell pm revoke $pkg android.permission.WRITE_SECURE_SETTINGS
Invoke-CheckedAdb shell dumpsys deviceidle whitelist -$pkg

foreach ($op in @("SYSTEM_ALERT_WINDOW", "SCHEDULE_EXACT_ALARM", "RUN_ANY_IN_BACKGROUND", "WAKE_LOCK", "AUTO_REVOKE_PERMISSIONS_IF_UNUSED")) {
    Invoke-CheckedAdb shell appops set $pkg $op default
}
Invoke-CheckedAdb shell cmd notification disallow_dnd $pkg
Invoke-CheckedAdb shell cmd notification disallow_listener "$pkg/$pkg.AutomateNotificationListenerService"
Invoke-CheckedAdb shell cmd notification disallow_listener "$pkg/$pkg.AutomateNotificationListenerServiceKitKat"

$currentAcc = (Invoke-CheckedAdb shell settings get secure enabled_accessibility_services).Trim()
if (($currentAcc -split ":") -contains $accSvc) {
    $kept = ($currentAcc -split ":") | Where-Object { $_ -and ($_ -ne $accSvc) }
    $newAcc = ($kept -join ":")
    Invoke-CheckedAdb shell settings put secure enabled_accessibility_services $newAcc
}

Write-Host "✅ 已撤销 Automate 权限（其他无障碍服务已完整保留）。" -ForegroundColor Green
