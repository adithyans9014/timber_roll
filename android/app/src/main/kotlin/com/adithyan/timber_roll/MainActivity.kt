package com.adithyan.timber_roll

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.hardware.Sensor
import android.hardware.SensorManager
import android.media.AudioAttributes
import android.media.AudioFormat
import android.media.AudioRecord
import android.media.AudioTrack
import android.media.MediaRecorder
import android.os.Build
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors
import java.util.concurrent.atomic.AtomicBoolean
import kotlin.math.PI
import kotlin.math.min
import kotlin.math.sin
import kotlin.math.sqrt

class MainActivity : FlutterActivity() {
    companion object {
        private const val CHANNEL = "com.adithyan.timber_roll/native"
    }

    private val audioOutExecutor = Executors.newSingleThreadExecutor()
    private val micRunning = AtomicBoolean(false)
    @Volatile
    private var latestMicLevel: Double = 0.0
    private var micThread: Thread? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "hasSensors" -> {
                        val sm = getSystemService(Context.SENSOR_SERVICE) as? SensorManager
                        val hasAccel = sm?.getDefaultSensor(Sensor.TYPE_ACCELEROMETER) != null
                        val hasGyro = sm?.getDefaultSensor(Sensor.TYPE_GYROSCOPE) != null
                        result.success(mapOf("accelerometer" to hasAccel, "gyroscope" to hasGyro))
                    }
                    "startMicMonitor" -> {
                        result.success(startMicMonitor())
                    }
                    "stopMicMonitor" -> {
                        stopMicMonitor()
                        result.success(null)
                    }
                    "getMicLevel" -> {
                        result.success(latestMicLevel)
                    }
                    "playTone" -> {
                        val freqHz = call.argument<Int>("freqHz") ?: 520
                        val durationMs = call.argument<Int>("durationMs") ?: 45
                        playToneAsync(freqHz, durationMs)
                        result.success(null)
                    }
                    "vibratePulse" -> {
                        val durationMs = (call.argument<Int>("durationMs") ?: 25).toLong()
                        val amplitude = call.argument<Int>("amplitude") ?: 140
                        triggerVibration(durationMs, amplitude)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun startMicMonitor(): Boolean {
        val granted = ContextCompat.checkSelfPermission(
            this,
            Manifest.permission.RECORD_AUDIO,
        ) == PackageManager.PERMISSION_GRANTED
        if (!granted) return false
        if (micRunning.get()) return true

        val sampleRate = 16000
        val minBuf = AudioRecord.getMinBufferSize(
            sampleRate,
            AudioFormat.CHANNEL_IN_MONO,
            AudioFormat.ENCODING_PCM_16BIT,
        )
        if (minBuf <= 0) return false

        return try {
            @Suppress("MissingPermission")
            val recorder = AudioRecord(
                MediaRecorder.AudioSource.MIC,
                sampleRate,
                AudioFormat.CHANNEL_IN_MONO,
                AudioFormat.ENCODING_PCM_16BIT,
                minBuf * 2,
            )
            if (recorder.state != AudioRecord.STATE_INITIALIZED) {
                recorder.release()
                return false
            }
            micRunning.set(true)
            recorder.startRecording()
            micThread = Thread {
                val buffer = ShortArray(1024)
                try {
                    while (micRunning.get()) {
                        val read = recorder.read(buffer, 0, buffer.size)
                        if (read > 0) {
                            var sum = 0.0
                            for (i in 0 until read) {
                                val s = buffer[i].toDouble() / 32768.0
                                sum += s * s
                            }
                            val rms = sqrt(sum / read)
                            latestMicLevel = (rms * 3.5).coerceIn(0.0, 1.0)
                        }
                    }
                } catch (_: Exception) {
                    // Stop cleanly if audio focus or mic interrupted.
                } finally {
                    try {
                        recorder.stop()
                    } catch (_: Exception) {
                    }
                    recorder.release()
                    latestMicLevel = 0.0
                }
            }.apply {
                isDaemon = true
                start()
            }
            true
        } catch (_: Exception) {
            micRunning.set(false)
            false
        }
    }

    private fun stopMicMonitor() {
        micRunning.set(false)
        latestMicLevel = 0.0
    }

    override fun onDestroy() {
        stopMicMonitor()
        audioOutExecutor.shutdownNow()
        super.onDestroy()
    }

    private fun playToneAsync(freqHz: Int, durationMs: Int) {
        audioOutExecutor.execute {
            try {
                val sampleRate = 44100
                val safeMs = durationMs.coerceIn(18, 220)
                val count = (sampleRate * safeMs) / 1000
                val samples = ShortArray(count)
                val fadeSamples = min(count / 3, 200)
                val freq = freqHz.coerceIn(140, 2200).toDouble()

                for (i in 0 until count) {
                    val env = when {
                        i < fadeSamples -> i.toDouble() / fadeSamples
                        i > count - fadeSamples -> (count - i).toDouble() / fadeSamples
                        else -> 1.0
                    }
                    val angle = 2.0 * PI * i * freq / sampleRate
                    samples[i] = (sin(angle) * env * 9500).toInt().toShort()
                }

                val track = AudioTrack.Builder()
                    .setAudioAttributes(
                        AudioAttributes.Builder()
                            .setUsage(AudioAttributes.USAGE_GAME)
                            .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                            .build()
                    )
                    .setAudioFormat(
                        AudioFormat.Builder()
                            .setEncoding(AudioFormat.ENCODING_PCM_16BIT)
                            .setSampleRate(sampleRate)
                            .setChannelMask(AudioFormat.CHANNEL_OUT_MONO)
                            .build()
                    )
                    .setBufferSizeInBytes(samples.size * 2)
                    .setTransferMode(AudioTrack.MODE_STATIC)
                    .build()

                track.write(samples, 0, samples.size)
                track.play()
                Thread.sleep(safeMs.toLong() + 12L)
                track.stop()
                track.release()
            } catch (_: Exception) {
                // Ignore audio output errors safely.
            }
        }
    }

    private fun triggerVibration(durationMs: Long, amplitude: Int) {
        try {
            val safeMs = durationMs.coerceIn(10L, 300L)
            val safeAmp = amplitude.coerceIn(1, 255)
            val vibrator: Vibrator? = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                val manager = getSystemService(Context.VIBRATOR_MANAGER_SERVICE) as? VibratorManager
                manager?.defaultVibrator
            } else {
                @Suppress("DEPRECATION")
                getSystemService(Context.VIBRATOR_SERVICE) as? Vibrator
            }
            if (vibrator == null || !vibrator.hasVibrator()) return
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                vibrator.vibrate(VibrationEffect.createOneShot(safeMs, safeAmp))
            } else {
                @Suppress("DEPRECATION")
                vibrator.vibrate(safeMs)
            }
        } catch (_: Exception) {
            // Ignore vibrator errors safely.
        }
    }
}
