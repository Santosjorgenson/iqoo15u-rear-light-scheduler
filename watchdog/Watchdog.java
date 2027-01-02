package local.rearlight.watchdog;

import android.accessibilityservice.AccessibilityServiceInfo;
import android.app.Activity;
import android.app.AlarmManager;
import android.app.PendingIntent;
import android.content.BroadcastReceiver;
import android.content.ComponentName;
import android.content.Context;
import android.content.Intent;
import android.net.Uri;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;

import android.provider.Settings;
import android.util.Log;
import android.view.accessibility.AccessibilityManager;
import android.widget.TextView;
import java.util.ArrayList;
import java.util.Calendar;
import java.util.List;

public final class Watchdog extends Activity {
    private static final String TAG = "RearLightWatchdog";
    private static final String AUTOMATE = "com.llamalab.automate";
    private static final String ACCESS_KEY = Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES;
    private static final ComponentName ACCESS = new ComponentName(
            AUTOMATE, AUTOMATE + ".AutomateAccessibilityService");
    private static final String RECOVER = "local.rearlight.watchdog.RECOVER";
    private static final String TEST = "local.rearlight.watchdog.TEST";
    private static final String PENDING_REBIND = "pending-rebind";

    @Override public void onResume() {
        super.onResume();
        AlarmManager alarms = getSystemService(AlarmManager.class);
        TextView view = new TextView(this);
        view.setPadding(36, 60, 36, 36);
        view.setTextSize(20);
        if (!alarms.canScheduleExactAlarms()) {
            view.setText("点此允许闹钟和提醒，以便在开关灯前恢复 Automate。");
            view.setOnClickListener(v -> startActivity(new Intent(
                    Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM,
                    Uri.parse("package:" + getPackageName()))));
        } else {
            schedule(this);
            view.setText("恢复闹钟已设置\n每天 23:58 和 07:58 检查 Automate。\n停用时卸载本应用即可。");
            if (getIntent().getComponent() != null
                    && (getPackageName() + ".Test").equals(getIntent().getComponent().getClassName())) {
                setClock(this,
                        System.currentTimeMillis() + 25000, TEST);
                Log.i(TAG, "Test alarm armed for 25 seconds");
                finish();
            }
        }
        setContentView(view);
    }

    private static PendingIntent alarm(Context context, String action) {
        return PendingIntent.getBroadcast(context, 0,
                new Intent(context, Alarm.class).setAction(action),
                PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE);
    }

    private static void setClock(Context context, long time, String action) {
        PendingIntent show = PendingIntent.getActivity(context, 0,
                new Intent(context, Watchdog.class),
                PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE);
        context.getSystemService(AlarmManager.class).setAlarmClock(
                new AlarmManager.AlarmClockInfo(time, show), alarm(context, action));
    }

    private static void schedule(Context context) {
        AlarmManager alarms = context.getSystemService(AlarmManager.class);
        if (!alarms.canScheduleExactAlarms()) return;
        Calendar next = Calendar.getInstance();
        int minute = next.get(Calendar.HOUR_OF_DAY) * 60 + next.get(Calendar.MINUTE);
        int hour = minute < 7 * 60 + 58 ? 7 : 23;
        next.set(Calendar.HOUR_OF_DAY, hour);
        next.set(Calendar.MINUTE, 58);
        next.set(Calendar.SECOND, 0);
        next.set(Calendar.MILLISECOND, 0);
        if (minute >= 23 * 60 + 58) {
            next.add(Calendar.DAY_OF_MONTH, 1);
            next.set(Calendar.HOUR_OF_DAY, 7);
        }
        setClock(context,
                next.getTimeInMillis(), RECOVER);
        Log.i(TAG, "Next recovery: " + next.getTime());
    }

    private static boolean accessBound(Context context) {
        AccessibilityManager manager = context.getSystemService(AccessibilityManager.class);
        for (AccessibilityServiceInfo service :
                manager.getEnabledAccessibilityServiceList(AccessibilityServiceInfo.FEEDBACK_ALL_MASK)) {
            var info = service.getResolveInfo().serviceInfo;
            if (ACCESS.equals(new ComponentName(info.packageName, info.name))) return true;
        }
        return false;
    }

    private static List<String> enabledServices(Context context) {
        String value = Settings.Secure.getString(context.getContentResolver(), ACCESS_KEY);
        return value == null || value.isEmpty()
                ? new ArrayList<>() : new ArrayList<>(List.of(value.split(":")));
    }

    private static boolean isAutomateAccess(String value) {
        return ACCESS.equals(ComponentName.unflattenFromString(value));
    }

    private static void finishRebind(Context context) {
        var state = context.getSharedPreferences("recovery", MODE_PRIVATE);
        if (!state.getBoolean(PENDING_REBIND, false)) return;
        List<String> services = enabledServices(context);
        if (services.stream().noneMatch(Watchdog::isAutomateAccess)) {
            services.add(ACCESS.flattenToShortString());
            if (!Settings.Secure.putString(context.getContentResolver(),
                    ACCESS_KEY, String.join(":", services))) return;
        }
        state.edit().remove(PENDING_REBIND).apply();
        Log.i(TAG, "Restored Automate accessibility registration");
    }

    private static void resumeAutomate(Context context) {
        try {
            context.sendBroadcast(new Intent(AUTOMATE + ".intent.action.START_FLOW")
                    .setClassName(AUTOMATE, AUTOMATE + ".StartServiceReceiver"));
            Log.i(TAG, "Requested background resume");
        } catch (RuntimeException failure) {
            Log.w(TAG, "Background resume failed", failure);
        }
    }

    private static void recover(Context context, BroadcastReceiver.PendingResult result) {
        Handler handler = new Handler(Looper.getMainLooper());
        handler.postDelayed(() -> {
            try {
                var state = context.getSharedPreferences("recovery", MODE_PRIVATE);
                if (state.getBoolean(PENDING_REBIND, false)) {
                    finishRebind(context);
                } else if (!accessBound(context)) {
                    List<String> services = enabledServices(context);
                    if (services.removeIf(Watchdog::isAutomateAccess)) {
                        if (!state.edit().putBoolean(PENDING_REBIND, true).commit()) {
                            result.finish();
                            return;
                        }
                        Settings.Secure.putString(context.getContentResolver(),
                                ACCESS_KEY, String.join(":", services));
                        handler.postDelayed(() -> {
                            try {
                                finishRebind(context);
                            } catch (RuntimeException failure) {
                                Log.w(TAG, "Accessibility restore failed", failure);
                            } finally {
                                handler.postDelayed(() -> {
                                    resumeAutomate(context);
                                    result.finish();
                                }, 900);
                            }
                        }, 800);
                        return;
                    }
                }
            } catch (RuntimeException failure) {
                Log.w(TAG, "Accessibility check failed", failure);
            }
            resumeAutomate(context);
            result.finish();
        }, 1000);
    }

    public static final class Alarm extends BroadcastReceiver {
        @Override public void onReceive(Context context, Intent intent) {
            String action = intent.getAction();
            schedule(context);
            if (RECOVER.equals(action) || TEST.equals(action)) {
                Log.i(TAG, "Recovery alarm fired: " + action);
                recover(context, goAsync());
            }
        }
    }
}
