package win.bakko.app

import android.media.AudioAttributes
import android.media.AudioFormat
import android.media.AudioTrack
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var track: AudioTrack? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        // Voir lib/core/security/screen_guard.dart
        MethodChannel(messenger, "win.bakko.app/screen")
            .setMethodCallHandler { call, result ->
                if (call.method != "setSecure") return@setMethodCallHandler result.notImplemented()
                if (call.arguments == true) {
                    window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
                } else {
                    window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                }
                result.success(null)
            }
        // Voir lib/core/ui/feedback.dart
        MethodChannel(messenger, "win.bakko.app/sound")
            .setMethodCallHandler { call, result ->
                val pcm = call.arguments as? ByteArray
                if (call.method != "play" || pcm == null) return@setMethodCallHandler result.notImplemented()
                try {
                    play(pcm)
                } catch (_: RuntimeException) {
                    // Sortie audio occupée : un son de moins, rien de grave.
                }
                result.success(null)
            }
    }

    private fun play(pcm: ByteArray) {
        track?.release()
        track = null
        val next = AudioTrack.Builder()
            .setAudioAttributes(
                AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_ASSISTANCE_SONIFICATION)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                    .build(),
            )
            .setAudioFormat(
                AudioFormat.Builder()
                    .setEncoding(AudioFormat.ENCODING_PCM_16BIT)
                    .setSampleRate(22050)
                    .setChannelMask(AudioFormat.CHANNEL_OUT_MONO)
                    .build(),
            )
            .setTransferMode(AudioTrack.MODE_STATIC)
            .setBufferSizeInBytes(pcm.size)
            .build()
        track = next
        next.write(pcm, 0, pcm.size)
        next.play()
    }

    override fun onDestroy() {
        track?.release()
        track = null
        super.onDestroy()
    }
}
