package com.jps.nayanoulam

import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.graphics.drawable.Icon
import android.media.AudioAttributes
import android.os.Build
import android.provider.Settings
import org.json.JSONArray
import org.json.JSONObject

/** Words and colors the family chose. [dark] is null when it follows the phone. */
data class AlarmLook(
    val english: Boolean,
    val dark: Boolean?,
    val channel: String,
    val stop: String,
)

data class MealAlarm(val id: Int, val time: Long, val title: String, val body: String?)

/** Sets the alarms before each meal, and rings them. */
object MealAlarms {
    const val RING = "com.jps.nayanoulam.RING"
    const val STOP = "com.jps.nayanoulam.STOP"
    const val TITLE = "title"
    const val BODY = "body"

    // lib/data/phone.dart leaves this channel alone while it rings. A phone
    // never changes the sound of a channel it already knows.
    private const val CHANNEL = "alarm"
    private const val NOTIFICATION = 9000

    // Nobody may be home to stop it.
    private const val RINGS_FOR = 5 * 60 * 1000L

    private const val FLAGS = PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE

    /** Forgets the alarms from before and sets these. */
    fun replace(context: Context, alarms: List<MealAlarm>, look: AlarmLook) {
        val manager = context.getSystemService(AlarmManager::class.java)
        for (old in read(context)) manager.cancel(ringIntent(context, old))
        save(context, alarms, look)
        schedule(context)
    }

    /** Sets the saved alarms, also after the phone restarts. */
    fun schedule(context: Context) {
        val manager = context.getSystemService(AlarmManager::class.java)
        val onTime = Build.VERSION.SDK_INT < Build.VERSION_CODES.S || manager.canScheduleExactAlarms()
        for (alarm in read(context)) {
            if (alarm.time <= System.currentTimeMillis()) continue
            val intent = ringIntent(context, alarm)
            if (onTime) {
                manager.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, alarm.time, intent)
            } else {
                manager.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, alarm.time, intent)
            }
        }
    }

    /**
     * Shows the alarm. The phone repeats its sound until it is gone. When the
     * phone is locked it opens [AlarmActivity]. When someone is using the phone
     * it stays on top of the screen as a message.
     */
    fun ring(context: Context, title: String, body: String?) {
        val manager = context.getSystemService(NotificationManager::class.java)
        val look = look(context)
        val sound = Settings.System.DEFAULT_ALARM_ALERT_URI
        val asAlarm = AudioAttributes.Builder()
            .setUsage(AudioAttributes.USAGE_ALARM)
            .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
            .build()
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            manager.createNotificationChannel(
                NotificationChannel(CHANNEL, look.channel, NotificationManager.IMPORTANCE_HIGH)
                    .apply {
                        setSound(sound, asAlarm)
                        enableVibration(true)
                        lockscreenVisibility = Notification.VISIBILITY_PUBLIC
                    },
            )
            Notification.Builder(context, CHANNEL).setTimeoutAfter(RINGS_FOR)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(context)
                .setSound(sound, asAlarm)
                .setPriority(Notification.PRIORITY_MAX)
        }
        val screen = PendingIntent.getActivity(
            context,
            0,
            Intent(context, AlarmActivity::class.java)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                .putExtra(TITLE, title)
                .putExtra(BODY, body),
            FLAGS,
        )
        val stop = PendingIntent.getBroadcast(
            context,
            0,
            Intent(context, AlarmReceiver::class.java).setAction(STOP),
            FLAGS,
        )
        val notification = builder
            .setSmallIcon(R.drawable.ic_notification)
            .setContentTitle(title)
            .setContentText(body)
            .setCategory(Notification.CATEGORY_ALARM)
            .setVisibility(Notification.VISIBILITY_PUBLIC)
            .setContentIntent(screen)
            .setFullScreenIntent(screen, true)
            .addAction(
                Notification.Action.Builder(
                    Icon.createWithResource(context, R.drawable.ic_notification),
                    look.stop,
                    stop,
                ).build(),
            )
            .build()
        notification.flags = notification.flags or Notification.FLAG_INSISTENT
        manager.notify(NOTIFICATION, notification)
    }

    fun stop(context: Context) =
        context.getSystemService(NotificationManager::class.java).cancel(NOTIFICATION)

    fun isRinging(context: Context) =
        context.getSystemService(NotificationManager::class.java)
            .activeNotifications.any { it.id == NOTIFICATION }

    fun canFillScreen(context: Context) =
        Build.VERSION.SDK_INT < Build.VERSION_CODES.UPSIDE_DOWN_CAKE ||
            context.getSystemService(NotificationManager::class.java).canUseFullScreenIntent()

    private fun ringIntent(context: Context, alarm: MealAlarm) = PendingIntent.getBroadcast(
        context,
        alarm.id,
        Intent(context, AlarmReceiver::class.java)
            .setAction(RING)
            .putExtra(TITLE, alarm.title)
            .putExtra(BODY, alarm.body),
        FLAGS,
    )

    private fun saved(context: Context) =
        context.getSharedPreferences("meal_alarms", Context.MODE_PRIVATE)

    private fun save(context: Context, alarms: List<MealAlarm>, look: AlarmLook) {
        val list = JSONArray()
        for (alarm in alarms) {
            list.put(
                JSONObject()
                    .put("id", alarm.id)
                    .put("time", alarm.time)
                    .put(TITLE, alarm.title)
                    .putOpt(BODY, alarm.body),
            )
        }
        saved(context).edit()
            .putString("alarms", list.toString())
            .putBoolean("english", look.english)
            .putString("dark", look.dark?.toString())
            .putString("channel", look.channel)
            .putString("stop", look.stop)
            .apply()
    }

    fun look(context: Context) = with(saved(context)) {
        AlarmLook(
            english = getBoolean("english", false),
            dark = getString("dark", null)?.toBoolean(),
            channel = getString("channel", null) ?: "Alarm bago kumain",
            stop = getString("stop", null) ?: "Itigil",
        )
    }

    private fun read(context: Context): List<MealAlarm> {
        val list = JSONArray(saved(context).getString("alarms", null) ?: "[]")
        return List(list.length()) {
            val alarm = list.getJSONObject(it)
            MealAlarm(
                id = alarm.getInt("id"),
                time = alarm.getLong("time"),
                title = alarm.getString(TITLE),
                body = if (alarm.has(BODY)) alarm.getString(BODY) else null,
            )
        }
    }
}
