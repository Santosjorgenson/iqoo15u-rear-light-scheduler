<#
.SYNOPSIS
    一键撤销通过 grant_permissions.ps1 给 Automate 授予的 ADB 权限与白名单（不误伤其他无障碍服务）。
#>

param(
    [string]$AdbPath = "adb"
)

$ErrorActionPreference = "Continue"
$pkg = "com.llamalab.automate"
$accSvc = "$pkg/$pkg.AutomateAccessibilityService"

Write-Host "正在撤销 Automate 权限与白名单..." -ForegroundColor Cyan
& $AdbPath shell pm revoke $pkg android.permission.WRITE_SECURE_SETTINGS 2>$null
& $AdbPath shell dumpsys deviceidle whitelist -$pkg
& $AdbPath shell cmd notification disallow_listener "$pkg/$pkg.AutomateNotificationListenerService"
& $AdbPath shell cmd notification disallow_listener "$pkg/$pkg.AutomateNotificationListenerServiceKitKat"

$currentAcc = (& $AdbPath shell settings get secure enabled_accessibility_services).Trim()
if ($currentAcc -and $currentAcc -ne "null") {
    $kept = ($currentAcc -split ":") | Where-Object { $_ -and ($_ -ne $accSvc) }
    $newAcc = ($kept -join ":")
    & $AdbPath shell settings put secure enabled_accessibility_services $newAcc
}

Write-Host "✅ 已撤销 Automate 权限（其他无障碍服务已完整保留）。" -ForegroundColor Green
