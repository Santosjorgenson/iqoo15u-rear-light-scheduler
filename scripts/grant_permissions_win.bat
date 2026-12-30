@echo off
chcp 65001 >nul
title iQOO 15 Ultra 氛围灯定时 - Automate 一键授权

echo ==================================================
echo   iQOO 15 Ultra 背面氛围灯定时 - Automate 一键授权
echo ==================================================
echo.
echo 运行前请确认手机已完成：
echo   1. 设置 - 关于手机 - 版本信息 - 连点 7 次软件版本号
echo   2. 设置 - 系统管理 - 开发者选项 - 打开「USB 调试」
echo   3. 数据线连接电脑，手机弹窗点「允许 USB 调试」
echo   4. 手机上已经装好 Automate (LlamaLab)
echo.
pause

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$ErrorActionPreference = 'Stop';" ^
  "$pkg = 'com.llamalab.automate';" ^
  "$adb = $null;" ^
  "if (Get-Command adb -ErrorAction SilentlyContinue) { $adb = 'adb' }" ^
  "elseif (Test-Path (Join-Path $env:TEMP 'iqoo_adb\platform-tools\adb.exe')) { $adb = Join-Path $env:TEMP 'iqoo_adb\platform-tools\adb.exe' }" ^
  "else {" ^
  "  Write-Host '[准备] 电脑未装 ADB，正在自动下载谷歌官方 platform-tools...' -ForegroundColor Yellow;" ^
  "  $dir = Join-Path $env:TEMP 'iqoo_adb';" ^
  "  $zip = Join-Path $dir 'pt.zip';" ^
  "  New-Item -ItemType Directory -Force -Path $dir | Out-Null;" ^
  "  Invoke-WebRequest -Uri 'https://dl.google.com/android/repository/platform-tools-latest-windows.zip' -OutFile $zip -UseBasicParsing;" ^
  "  Expand-Archive -Path $zip -DestinationPath $dir -Force;" ^
  "  Remove-Item $zip -Force;" ^
  "  $adb = Join-Path $dir 'platform-tools\adb.exe';" ^
  "}" ^
  "function Invoke-CheckedAdb { & $adb @args; if ($LASTEXITCODE -ne 0) { throw ('ADB failed (exit ' + $LASTEXITCODE + '): adb ' + ($args -join ' ')) } }" ^
  "Write-Host '[1/5] 检查手机连接...' -ForegroundColor Cyan;" ^
  "Invoke-CheckedAdb start-server | Out-Null;" ^
  "$devs = Invoke-CheckedAdb devices;" ^
  "if (-not ($devs -match '\tdevice$')) { Write-Host '未检测到已授权手机！请检查数据线和手机上的「允许 USB 调试」弹窗。' -ForegroundColor Red; exit 1 }" ^
  "Write-Host '[2/5] 检查 Automate 是否已安装...' -ForegroundColor Cyan;" ^
  "if (-not ((Invoke-CheckedAdb shell pm list packages $pkg) -match $pkg)) { Write-Host '手机还没装 Automate (LlamaLab)，先装好再来跑这个脚本。' -ForegroundColor Red; exit 1 }" ^
  "Write-Host '[3/5] 授予核心权限 (WRITE_SECURE_SETTINGS / 悬浮窗 / 闹钟 / 后台)...' -ForegroundColor Cyan;" ^
  "Invoke-CheckedAdb shell pm grant $pkg android.permission.WRITE_SECURE_SETTINGS;" ^
  "Invoke-CheckedAdb shell appops set $pkg SYSTEM_ALERT_WINDOW allow;" ^
  "Invoke-CheckedAdb shell appops set $pkg SCHEDULE_EXACT_ALARM allow;" ^
  "Invoke-CheckedAdb shell appops set $pkg RUN_ANY_IN_BACKGROUND allow;" ^
  "Invoke-CheckedAdb shell appops set $pkg WAKE_LOCK allow;" ^
  "Invoke-CheckedAdb shell appops set $pkg AUTO_REVOKE_PERMISSIONS_IF_UNUSED ignore;" ^
  "Invoke-CheckedAdb shell dumpsys deviceidle whitelist +$pkg;" ^
  "Write-Host '[4/5] 开启通知监听服务...' -ForegroundColor Cyan;" ^
  "Invoke-CheckedAdb shell cmd notification allow_listener ($pkg + '/' + $pkg + '.AutomateNotificationListenerService');" ^
  "Invoke-CheckedAdb shell cmd notification allow_listener ($pkg + '/' + $pkg + '.AutomateNotificationListenerServiceKitKat');" ^
  "Invoke-CheckedAdb shell cmd notification allow_dnd $pkg;" ^
  "Write-Host '[5/5] 追加无障碍服务（保留 GKD 等已有服务）...' -ForegroundColor Cyan;" ^
  "$acc = $pkg + '/' + $pkg + '.AutomateAccessibilityService';" ^
  "$cur = (Invoke-CheckedAdb shell settings get secure enabled_accessibility_services).Trim();" ^
  "if ([string]::IsNullOrWhiteSpace($cur) -or $cur -eq 'null') { $new = $acc } elseif (($cur -split ':') -notcontains $acc) { $new = $cur + ':' + $acc } else { $new = $cur };" ^
  "Invoke-CheckedAdb shell settings put secure enabled_accessibility_services $new;" ^
  "Invoke-CheckedAdb shell settings put secure accessibility_enabled 1;" ^
  "Write-Host ''; Write-Host '搞定了！现在可以拔线并关掉 USB 调试。' -ForegroundColor Green;" ^
  "Write-Host '别忘了在手机上顺手开一下：自启动/悬浮窗/锁屏显示/后台弹出 + 允许后台高耗电 + 多任务加锁。' -ForegroundColor Yellow;"

set "ADB_SETUP_EXIT=%ERRORLEVEL%"
echo.
pause
exit /b %ADB_SETUP_EXIT%
