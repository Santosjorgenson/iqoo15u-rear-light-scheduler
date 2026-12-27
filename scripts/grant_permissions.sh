#!/usr/bin/env bash
set -euo pipefail

ADB="${ADB:-adb}"
PKG="com.llamalab.automate"
ACC_SVC="$PKG/$PKG.AutomateAccessibilityService"

echo "[1/6] Checking ADB device..."
if ! "$ADB" devices | grep -qE '[[:space:]]device$'; then
  echo "Error: No authorized ADB device found. Enable USB Debugging and authorize this computer." >&2
  exit 1
fi

echo "[2/6] Checking Automate installation..."
if ! "$ADB" shell pm list packages "$PKG" | grep -q "$PKG"; then
  echo "Error: Automate ($PKG) is not installed on the device." >&2
  exit 1
fi

echo "[3/6] Granting WRITE_SECURE_SETTINGS and AppOps permissions..."
"$ADB" shell pm grant "$PKG" android.permission.WRITE_SECURE_SETTINGS
"$ADB" shell appops set "$PKG" SYSTEM_ALERT_WINDOW allow
"$ADB" shell appops set "$PKG" SCHEDULE_EXACT_ALARM allow
"$ADB" shell appops set "$PKG" RUN_ANY_IN_BACKGROUND allow
"$ADB" shell appops set "$PKG" WAKE_LOCK allow
"$ADB" shell appops set "$PKG" AUTO_REVOKE_PERMISSIONS_IF_UNUSED ignore

echo "[4/6] Whitelisting Automate from Doze battery optimization..."
"$ADB" shell dumpsys deviceidle whitelist "+$PKG"

echo "[5/6] Enabling Automate notification listener..."
"$ADB" shell cmd notification allow_listener "$PKG/$PKG.AutomateNotificationListenerService"
"$ADB" shell cmd notification allow_listener "$PKG/$PKG.AutomateNotificationListenerServiceKitKat"
"$ADB" shell cmd notification allow_dnd "$PKG"

echo "[6/6] Appending Automate accessibility service (preserving existing services)..."
CURRENT_ACC="$("$ADB" shell settings get secure enabled_accessibility_services | tr -d '\r\n')"
if [[ -z "$CURRENT_ACC" || "$CURRENT_ACC" == "null" ]]; then
  NEW_ACC="$ACC_SVC"
elif [[ "$CURRENT_ACC" != *"$ACC_SVC"* ]]; then
  NEW_ACC="${CURRENT_ACC}:${ACC_SVC}"
else
  NEW_ACC="$CURRENT_ACC"
fi
"$ADB" shell settings put secure enabled_accessibility_services "$NEW_ACC"
"$ADB" shell settings put secure accessibility_enabled 1

echo ""
echo "Done! Remember to also configure OriginOS protection on your phone:"
echo "  1. Permission Manager: enable Autostart, Floating window, Lock screen display, Background pop-up for Automate"
echo "  2. App Info -> Battery -> Background power management: Allow high background power usage"
echo "  3. Recents: Lock Automate card so one-tap cleaner does not kill it"
