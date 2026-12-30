package dev.airremote.app

import android.app.Activity
import android.content.Context
import android.os.Build
import android.os.VibrationAttributes
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import android.view.HapticFeedbackConstants
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.systemchannels.PlatformChannel
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Short, crisp haptics from the vibrator's own primitives (a 20 ms tick or
 * click) instead of the longer buzz Android plays for a plain
 * performHapticFeedback on many phones.
 *
 * It takes over Flutter's `HapticFeedback.vibrate`, so una's switches,
 * sliders and tabs feel the same as the app's own keys, and it offers the
 * richer feels on `airremote/haptics`. Phones without primitives fall back
 * to the system's feedback constants.
 */
class CrispHaptics(private val activity: Activity) : MethodChannel.MethodCallHandler {

    /** The feels the app uses, lightest first. */
    enum class Feel { TICK, CLICK, PRESS, HEAVY, DOUBLE, CONFIRM, REJECT, LONG }

    private val vibrator: Vibrator? =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            (activity.getSystemService(Context.VIBRATOR_MANAGER_SERVICE) as VibratorManager?)
                ?.defaultVibrator
        } else {
            @Suppress("DEPRECATION")
            activity.getSystemService(Context.VIBRATOR_SERVICE) as Vibrator?
        }

    private val primitives: Boolean =
        Build.VERSION.SDK_INT >= Build.VERSION_CODES.R &&
            vibrator?.hasVibrator() == true &&
            vibrator.areAllPrimitivesSupported(
                VibrationEffect.Composition.PRIMITIVE_TICK,
                VibrationEffect.Composition.PRIMITIVE_CLICK,
                VibrationEffect.Composition.PRIMITIVE_LOW_TICK,
            )

    fun attach(engine: FlutterEngine, messenger: BinaryMessenger) {
        MethodChannel(messenger, "airremote/haptics").setMethodCallHandler(this)
        takeOverFlutterHaptics(engine.platformChannel)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method != "play") return result.notImplemented()
        val feel = Feel.entries.firstOrNull { it.name == call.arguments as String? }
            ?: return result.error("feel", "Unknown feel ${call.arguments}", null)
        play(feel)
        result.success(null)
    }

    /**
     * Answers Flutter's haptic calls here and hands every other platform
     * call to Flutter's own handler. The handler is package-private, so it
     * is read by reflection; if that ever fails, Flutter keeps its own.
     */
    private fun takeOverFlutterHaptics(platform: PlatformChannel) {
        val original = try {
            PlatformChannel::class.java.getDeclaredField("parsingMethodCallHandler")
                .apply { isAccessible = true }
                .get(platform) as MethodChannel.MethodCallHandler
        } catch (_: ReflectiveOperationException) {
            return
        }
        platform.channel.setMethodCallHandler { call, result ->
            if (call.method == "HapticFeedback.vibrate") {
                play(fromFlutter(call.arguments as String?))
                result.success(null)
            } else {
                original.onMethodCall(call, result)
            }
        }
    }

    private fun fromFlutter(type: String?): Feel = when (type) {
        "HapticFeedbackType.selectionClick" -> Feel.TICK
        "HapticFeedbackType.lightImpact" -> Feel.CLICK
        "HapticFeedbackType.mediumImpact" -> Feel.PRESS
        "HapticFeedbackType.heavyImpact" -> Feel.HEAVY
        "HapticFeedbackType.successNotification" -> Feel.CONFIRM
        "HapticFeedbackType.warningNotification" -> Feel.DOUBLE
        "HapticFeedbackType.errorNotification" -> Feel.REJECT
        else -> Feel.LONG
    }

    fun play(feel: Feel) {
        val vibrator = vibrator
        if (!primitives || vibrator == null || Build.VERSION.SDK_INT < Build.VERSION_CODES.R) {
            fallback(feel)
            return
        }
        val click = VibrationEffect.Composition.PRIMITIVE_CLICK
        val low = VibrationEffect.Composition.PRIMITIVE_LOW_TICK
        val effect = VibrationEffect.startComposition().apply {
            when (feel) {
                // The A55's motor barely moves for a soft TICK; a light CLICK
                // is still 20 ms but can be felt.
                Feel.TICK -> addPrimitive(click, 0.6f)
                Feel.CLICK -> addPrimitive(click, 0.8f)
                Feel.PRESS -> addPrimitive(click, 1f)
                Feel.HEAVY -> {
                    addPrimitive(click, 1f)
                    addPrimitive(low, 0.6f, 25)
                }
                Feel.DOUBLE -> {
                    addPrimitive(click, 0.7f)
                    addPrimitive(click, 0.7f, 60)
                }
                Feel.CONFIRM -> {
                    addPrimitive(click, 0.8f)
                    addPrimitive(click, 0.6f, 90)
                }
                Feel.REJECT -> {
                    addPrimitive(low, 1f)
                    addPrimitive(low, 1f, 70)
                }
                Feel.LONG -> addPrimitive(click, 1f)
            }
        }.compose()
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                vibrator.vibrate(
                    effect,
                    VibrationAttributes.createForUsage(VibrationAttributes.USAGE_TOUCH),
                )
            } else {
                vibrator.vibrate(effect)
            }
        } catch (_: SecurityException) {
            // Without the vibrate permission the system feedback still works.
            fallback(feel)
        }
    }

    private fun fallback(feel: Feel) {
        val constant = when (feel) {
            Feel.TICK, Feel.DOUBLE -> HapticFeedbackConstants.CLOCK_TICK
            Feel.CLICK, Feel.PRESS -> HapticFeedbackConstants.KEYBOARD_TAP
            Feel.HEAVY, Feel.LONG -> HapticFeedbackConstants.LONG_PRESS
            Feel.CONFIRM ->
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                    HapticFeedbackConstants.CONFIRM
                } else {
                    HapticFeedbackConstants.KEYBOARD_TAP
                }
            Feel.REJECT ->
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                    HapticFeedbackConstants.REJECT
                } else {
                    HapticFeedbackConstants.LONG_PRESS
                }
        }
        activity.window.decorView.performHapticFeedback(constant)
    }
}
