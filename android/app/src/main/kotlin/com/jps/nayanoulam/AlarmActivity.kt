package com.jps.nayanoulam

import android.app.KeyguardManager
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * The alarm on the whole screen. It is apart from [MainActivity], so only the
 * alarm shows over the lock screen and never the rest of the app. It is drawn
 * by alarmMain in lib/main.dart.
 */
class AlarmActivity : FlutterActivity() {
    private val handler = Handler(Looper.getMainLooper())

    /** Closes this when the alarm was stopped in another place. */
    private val watch = object : Runnable {
        override fun run() {
            if (MealAlarms.isRinging(this@AlarmActivity)) {
                handler.postDelayed(this, 1000)
            } else {
                finishAndRemoveTask()
            }
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O_MR1) {
            // Newer phones read this from the manifest.
            @Suppress("DEPRECATION")
            window.addFlags(
                WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED or
                    WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON,
            )
        }
        handler.postDelayed(watch, 2000)
    }

    override fun onDestroy() {
        handler.removeCallbacks(watch)
        super.onDestroy()
    }

    /** The next meal's alarm rings while this one is still open. */
    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        val isSame = intent.getStringExtra(MealAlarms.TITLE) == getIntent().getStringExtra(MealAlarms.TITLE)
        setIntent(intent)
        if (!isSame) recreate()
    }

    override fun getDartEntrypointFunctionName() = "alarmMain"

    /** Tells alarmMain what to show. */
    override fun getInitialRoute(): String {
        val look = MealAlarms.look(this)
        return Uri.Builder()
            .path("/")
            .appendQueryParameter(MealAlarms.TITLE, intent.getStringExtra(MealAlarms.TITLE).orEmpty())
            .appendQueryParameter(MealAlarms.BODY, intent.getStringExtra(MealAlarms.BODY).orEmpty())
            .appendQueryParameter("english", look.english.toString())
            .appendQueryParameter("dark", look.dark?.toString().orEmpty())
            .build()
            .toString()
    }

    /** This screen needs no plugins, so it opens faster without them. */
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "nay_ano_ulam/alarm_screen")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "stop" -> {
                        MealAlarms.stop(this)
                        result.success(null)
                        finishAndRemoveTask()
                    }
                    "openApp" -> {
                        MealAlarms.stop(this)
                        result.success(null)
                        openApp()
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun openApp() {
        handler.removeCallbacks(watch)
        val keyguard = getSystemService(KeyguardManager::class.java)
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O || !keyguard.isKeyguardLocked) {
            showApp()
            return
        }
        // A locked phone asks for the PIN first.
        keyguard.requestDismissKeyguard(
            this,
            object : KeyguardManager.KeyguardDismissCallback() {
                override fun onDismissSucceeded() = showApp()

                override fun onDismissCancelled() = finishAndRemoveTask()

                override fun onDismissError() = finishAndRemoveTask()
            },
        )
    }

    private fun showApp() {
        startActivity(
            Intent(this, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
        )
        finishAndRemoveTask()
    }
}
