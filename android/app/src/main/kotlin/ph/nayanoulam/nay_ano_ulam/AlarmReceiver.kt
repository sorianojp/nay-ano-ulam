package ph.nayanoulam.nay_ano_ulam

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/** Wakes up when it is time to ring, also while the app is closed. */
class AlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            MealAlarms.RING -> MealAlarms.ring(
                context,
                intent.getStringExtra(MealAlarms.TITLE).orEmpty(),
                intent.getStringExtra(MealAlarms.BODY),
            )
            MealAlarms.STOP -> MealAlarms.stop(context)
            // The phone restarted, the app was updated, or the family allowed
            // alarms. The phone forgets them each time.
            else -> MealAlarms.schedule(context)
        }
    }
}
