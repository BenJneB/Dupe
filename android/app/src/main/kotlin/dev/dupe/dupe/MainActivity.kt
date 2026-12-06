package dev.dupe.dupe

import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    companion object {
        /** Sent by ShareActivity with the shared text and subject. */
        const val ACTION_SHARED = "dev.dupe.dupe.SHARED"
    }

    /** Last share not taken yet by Dart (`dev.dupe.dupe/share`). */
    private var pendingShare: Map<String, String?>? = null
    private var shareChannel: MethodChannel? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Recreated by the system: its intent was already handled.
        if (savedInstanceState == null) keepShare(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        if (keepShare(intent)) shareChannel?.invokeMethod("shared", null)
    }

    private fun keepShare(intent: Intent?): Boolean {
        if (intent?.action != ACTION_SHARED) return false
        val text = intent.getStringExtra(Intent.EXTRA_TEXT) ?: return false
        pendingShare = mapOf("text" to text, "subject" to intent.getStringExtra(Intent.EXTRA_SUBJECT))
        return true
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Pages shared to Dupe (reading sites): taken once by Dart.
        shareChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "dev.dupe.dupe/share")
            .apply {
                setMethodCallHandler { call, result ->
                    if (call.method != "take") return@setMethodCallHandler result.notImplemented()
                    result.success(pendingShare)
                    pendingShare = null
                }
            }
        // Store mode verdicts: real vibrations with explicit durations. The
        // system haptic constants of HapticFeedback all feel like the same
        // short tick on many phones ("heavy" is a CONTEXT_CLICK).
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "dev.dupe.dupe/vibration")
            .setMethodCallHandler { call, result ->
                if (call.method != "waveform") return@setMethodCallHandler result.notImplemented()
                val timings = call.argument<List<Int>>("timings").orEmpty()
                val amplitudes = call.argument<List<Int>>("amplitudes").orEmpty()
                vibrate(timings.map { it.toLong() }.toLongArray(), amplitudes.toIntArray())
                result.success(null)
            }
    }

    private fun vibrator(): Vibrator? =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            (getSystemService(Context.VIBRATOR_MANAGER_SERVICE) as? VibratorManager)?.defaultVibrator
        } else {
            @Suppress("DEPRECATION")
            getSystemService(Context.VIBRATOR_SERVICE) as? Vibrator
        }

    /** [timings]: off, on, off, on… in ms; [amplitudes]: 0-255, one per timing. */
    private fun vibrate(timings: LongArray, amplitudes: IntArray) {
        val vibrator = vibrator() ?: return
        if (!vibrator.hasVibrator() || timings.isEmpty()) return
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val effect = if (vibrator.hasAmplitudeControl() && amplitudes.size == timings.size) {
                VibrationEffect.createWaveform(timings, amplitudes, -1)
            } else {
                VibrationEffect.createWaveform(timings, -1)
            }
            vibrator.vibrate(effect)
        } else {
            @Suppress("DEPRECATION")
            vibrator.vibrate(timings, -1)
        }
    }
}
