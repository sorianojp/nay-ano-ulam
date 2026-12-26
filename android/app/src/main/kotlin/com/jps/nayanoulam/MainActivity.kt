package com.jps.nayanoulam

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Called by lib/data/phone.dart.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "nay_ano_ulam/alarms")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "set" -> {
                        val alarms = call.argument<List<Map<String, Any?>>>("alarms").orEmpty()
                        MealAlarms.replace(
                            this,
                            alarms.map {
                                MealAlarm(
                                    id = (it["id"] as Number).toInt(),
                                    time = (it["time"] as Number).toLong(),
                                    title = it["title"] as String,
                                    body = it["body"] as String?,
                                )
                            },
                            AlarmLook(
                                english = call.argument<Boolean>("english")!!,
                                dark = call.argument<Boolean>("dark"),
                                channel = call.argument<String>("channel")!!,
                                stop = call.argument<String>("stop")!!,
                            ),
                        )
                        result.success(null)
                    }
                    "canFillScreen" -> result.success(MealAlarms.canFillScreen(this))
                    else -> result.notImplemented()
                }
            }
    }
}
