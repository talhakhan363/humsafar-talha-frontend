package com.example.humsafar_talha_frontend

import android.app.NotificationManager
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// Bug fix (SEC-15, Sarim's 22 Nov security review): backs
// lib/core/platform/secure_screen.dart's MethodChannel. FLAG_SECURE is a
// window-level flag (there's no per-widget equivalent), so Dart can only
// ask the native Activity to set/clear it for the whole app window; see
// secure_screen.dart's own doc comment for why it's reference-counted on
// the Dart side rather than called as a plain toggle.
class MainActivity : FlutterActivity() {
    private val secureScreenChannel = "humsafar.app/secure_screen"

    // Bug fix (F-13, Sarim's 26 Nov retest): backs
    // lib/core/platform/full_screen_intent_access.dart. Declaring
    // USE_FULL_SCREEN_INTENT in AndroidManifest.xml (already done, see
    // that file's own comment) is necessary but not sufficient on
    // Android 14 (API 34)+ — Google Play auto-revokes it at install for
    // any app it doesn't recognize as a calling/alarm app, and there's no
    // way to tell from Dart alone whether that happened on a given
    // device. `NotificationManager.canUseFullScreenIntent()` (confirmed
    // from source.android.com/docs/core/permissions/fsi-limits, API 34+
    // only — NOT on NotificationManagerCompat, which doesn't expose this)
    // is the only way to actually know, and
    // `Settings.ACTION_MANAGE_APP_USE_FULL_SCREEN_INTENT` is the one
    // Settings screen that lets the person grant it back. Below 34 this
    // channel's "canUse" always reports true (there's nothing to check or
    // grant pre-34 — the manifest declaration alone is enough), matching
    // every other per-SDK-level permission gate already in this app
    // (POST_NOTIFICATIONS in push_service.dart, the BLUETOOTH_SCAN/CONNECT
    // split in AndroidManifest.xml).
    //
    // Compile-time dependency, named so this isn't a mystery if it fails:
    // `NotificationManager.canUseFullScreenIntent()` only resolves at all
    // if `compileSdk` (build.gradle.kts: `flutter.compileSdkVersion`,
    // i.e. whatever Flutter 3.32.1's bundled Android Gradle plugin
    // defaults to) is 34+. Every other API-33/34-level permission in
    // this app (POST_NOTIFICATIONS, BLUETOOTH_SCAN/CONNECT) already
    // compiles fine, which is why this wasn't independently re-verified
    // here — if `flutter build apk` disagrees, that default is the first
    // thing to check.
    private val fullScreenIntentChannel = "humsafar.app/full_screen_intent"

    // Bug fix (F-13/F-29, see lib/core/platform/lock_screen_display.dart's
    // own doc comment for the full root-cause writeup): backs
    // LockScreenDisplayMixin, applied only to AlarmScreen and
    // IncomingCallScreen. `setShowWhenLocked`/`setTurnScreenOn` (API 27+)
    // are the modern, non-deprecated way to ask this single Activity to
    // draw over the keyguard; `FLAG_SHOW_WHEN_LOCKED`/`FLAG_TURN_SCREEN_ON`
    // are the legacy equivalents still needed on API 24-26 (this app's
    // minSdk is 24 — see build.gradle.kts), where the newer methods don't
    // exist at all. Deliberately a SEPARATE channel from secureScreenChannel
    // above, not a shared one: these two native behaviors protect opposite
    // things (one hides content from everyone including a locked phone's
    // owner; the other deliberately shows content to a locked phone's
    // owner) and must never be controlled by the same Dart-side toggle.
    private val lockScreenDisplayChannel = "humsafar.app/lock_screen_display"

    // Bug fix (F-29/F-13, Sarim's reports 9 Nov/7 Nov, failing on every
    // build through 1.9.8 — "Ammi never sees a ringing screen" /
    // "screen stays black, only the sound plays"): the real root cause,
    // found reading this class fresh rather than re-guessing phone
    // settings. setShowWhenLocked/setTurnScreenOn above were ONLY ever
    // set via lockScreenDisplayChannel's "enable" — which only fires once
    // AlarmScreen/IncomingCallScreen's own initState runs, in Dart, which
    // can't happen until the Flutter engine exists and has routed there.
    // But push_service.dart's fullScreenIntent notification launches this
    // Activity BEFORE any of that — so on a locked phone, Android starts
    // this Activity behind the still-showing keyguard, with no
    // permission yet to draw over it, and nothing ever told it to. The
    // notification's own sound still plays (that's channel-level, not
    // Activity-level) — exactly Sarim's "screen stays black, only the
    // sound plays."
    //
    // Fixed by setting the same flags here instead, unconditionally,
    // before Flutter exists at all — safe to do for every launch, not
    // just a confirmed alarm/call one, because the only thing capable of
    // rendering before Flutter's first frame is the native launch theme/
    // splash (see AndroidManifest.xml's LaunchTheme) — never a PHI
    // screen, so this can't cause the SEC-15 regression
    // lock_screen_display.dart's own doc comment warns against.
    // main.dart's push-init (see its own matching comment) turns this
    // back off again, immediately, for every launch that ISN'T actually
    // alarm/call — well before Flutter would ever show anything past its
    // splash screen. lockScreenDisplayChannel's reference-counted
    // enable/disable above is unaffected: AlarmScreen/IncomingCallScreen
    // still call "enable" themselves when they mount (a no-op if this is
    // already true) and "disable" when they leave, same as before this
    // fix — this only closes the gap before Dart ever gets a say.
    override fun onCreate(savedInstanceState: Bundle?) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) { // 27
            setShowWhenLocked(true)
            setTurnScreenOn(true)
        } else {
            window.addFlags(
                WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED or
                    WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON
            )
        }
        super.onCreate(savedInstanceState)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, secureScreenChannel)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "enable" -> {
                        window.setFlags(
                            WindowManager.LayoutParams.FLAG_SECURE,
                            WindowManager.LayoutParams.FLAG_SECURE
                        )
                        result.success(null)
                    }
                    "disable" -> {
                        window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, lockScreenDisplayChannel)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "enable" -> {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) { // 27
                            setShowWhenLocked(true)
                            setTurnScreenOn(true)
                        } else {
                            window.addFlags(
                                WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED or
                                    WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON
                            )
                        }
                        result.success(null)
                    }
                    "disable" -> {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
                            setShowWhenLocked(false)
                            setTurnScreenOn(false)
                        } else {
                            window.clearFlags(
                                WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED or
                                    WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON
                            )
                        }
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, fullScreenIntentChannel)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "canUseFullScreenIntent" -> {
                        // 34 = Android 14. Using the raw int rather than
                        // Build.VERSION_CODES.UPSIDE_DOWN_CAKE on purpose —
                        // couldn't independently confirm that exact constant
                        // name against Android's own reference docs before
                        // this needed to ship (fetch returned only a nav
                        // index, not the field list), and a wrong constant
                        // name is a compile error Talha would hit blind,
                        // whereas the numeric SDK level is unambiguous and
                        // already how this same comparison is written
                        // elsewhere if this project ever needs it again.
                        if (Build.VERSION.SDK_INT >= 34) {
                            val manager = getSystemService(NotificationManager::class.java)
                            result.success(manager?.canUseFullScreenIntent() ?: true)
                        } else {
                            // Pre-34: the manifest declaration alone is enough,
                            // nothing to check or grant — see the field doc
                            // comment above.
                            result.success(true)
                        }
                    }
                    "openFullScreenIntentSettings" -> {
                        try {
                            if (Build.VERSION.SDK_INT >= 34) { // Android 14, see the "canUseFullScreenIntent" branch above
                                startActivity(
                                    Intent(Settings.ACTION_MANAGE_APP_USE_FULL_SCREEN_INTENT)
                                        .setData(Uri.parse("package:$packageName"))
                                )
                            }
                            result.success(null)
                        } catch (e: Exception) {
                            // Best-effort fallback: some OEM builds don't ship
                            // this exact settings screen even on 34+ — the
                            // plain app-details page at least gets the person
                            // one tap away from the right place, same
                            // defensive spirit as every other best-effort
                            // platform call in this app (see
                            // alarm_screen.dart's _startAlarmSound).
                            try {
                                startActivity(
                                    Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS)
                                        .setData(Uri.parse("package:$packageName"))
                                )
                            } catch (e2: Exception) {
                                // Nothing more this method can do.
                            }
                            result.success(null)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
