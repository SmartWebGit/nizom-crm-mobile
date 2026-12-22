package tj.nizom.nizom_crm_mobile

import android.content.Context
import android.media.AudioAttributes
import android.media.SoundPool
import android.util.Log
import io.flutter.FlutterInjector
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.IOException

/**
 * Plays the interface sounds; `lib/core/sound/sound_engine.dart` calls it. SoundPool keeps the files
 * decoded in memory, so a sound starts together with the touch.
 *
 * They play as the system's own interface sounds do: silent when the phone is silent, over music
 * without stopping it, at the "system" volume.
 */
class SoundEngine(private val context: Context, messenger: BinaryMessenger) : MethodChannel.MethodCallHandler {
    private val channel = MethodChannel(messenger, "nizom/sounds")
    private val pool = SoundPool.Builder()
        .setMaxStreams(MAX_STREAMS)
        .setAudioAttributes(
            AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_ASSISTANCE_SONIFICATION)
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .build(),
        )
        .build()

    /** The id SoundPool gave to each asset. */
    private val ids = mutableMapOf<String, Int>()

    init {
        channel.setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "load" -> {
                call.arguments<List<String>>()?.forEach { load(it) }
                result.success(null)
            }
            "play" -> {
                play(
                    asset = call.argument<String>("asset")!!,
                    volume = call.argument<Double>("volume")!!.toFloat(),
                    important = call.argument<Boolean>("important")!!,
                )
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    fun release() {
        channel.setMethodCallHandler(null)
        pool.release()
    }

    /** SoundPool reads the file in its own thread. A hot restart asks for the same files again. */
    private fun load(asset: String) {
        if (asset in ids) return
        val key = FlutterInjector.instance().flutterLoader().getLookupKeyForAsset(asset)
        try {
            context.assets.openFd(key).use { ids[asset] = pool.load(it, 1) }
        } catch (error: IOException) {
            Log.w("SoundEngine", "$asset is not loaded", error)
        }
    }

    /** When every stream is busy, SoundPool drops a touch rather than cut a result. */
    private fun play(asset: String, volume: Float, important: Boolean) {
        val id = ids[asset] ?: return
        pool.play(id, volume, volume, if (important) 1 else 0, 0, 1f)
    }

    private companion object {
        /** A long result and the touches over its tail. */
        const val MAX_STREAMS = 4
    }
}
