package tn.souklive.souk_live.facemask

import android.content.Context
import android.os.Build
import android.os.Handler
import android.os.Looper
import com.cloudwebrtc.webrtc.FlutterWebRTCPlugin
import com.cloudwebrtc.webrtc.video.LocalVideoTrack
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * The face mask for Dart, channel `souk_live/face_mask` (the other side is
 * `lib/features/live/data/face_mask_processor.dart`; change both together).
 *
 * Calls: `isSupported`, `attach {id, trackId, on}`, `setOn {id, on}`,
 * `confirmNoFace {id}`, `detach {id}`. Back to Dart: `state {id, state}`.
 */
class FaceMaskPlugin : FlutterPlugin, MethodChannel.MethodCallHandler {
    private class Attached(val processor: FaceMaskProcessor, var track: LocalVideoTrack?)

    private lateinit var channel: MethodChannel
    private lateinit var context: Context
    private val main = Handler(Looper.getMainLooper())
    private val attached = HashMap<String, Attached>()

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        channel = MethodChannel(binding.binaryMessenger, "souk_live/face_mask")
        channel.setMethodCallHandler(this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
        attached.keys.toList().forEach(::detach)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        val id = call.argument<String>("id")
        when (call.method) {
            // The library's native code targets Android 9 and newer.
            "isSupported" -> result.success(Build.VERSION.SDK_INT >= Build.VERSION_CODES.P)
            "attach" -> {
                val trackId = call.argument<String>("trackId")
                val on = call.argument<Boolean>("on")
                if (id == null || trackId == null || on == null) return result.error("bad-args", null, null)
                val track = FlutterWebRTCPlugin.sharedSingleton?.getLocalTrack(trackId) as? LocalVideoTrack
                    ?: return result.error("no-track", "No local video track $trackId", null)
                attach(id, track, on)
                result.success(null)
            }
            "setOn" -> {
                val on = call.argument<Boolean>("on")
                val entry = attached[id]
                if (entry == null || on == null) return result.error("not-attached", null, null)
                entry.processor.setOn(on)
                result.success(null)
            }
            "confirmNoFace" -> {
                attached[id]?.processor?.confirmNoFace()
                result.success(null)
            }
            "detach" -> {
                if (id != null) detach(id)
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    private fun attach(id: String, track: LocalVideoTrack, on: Boolean) {
        val entry = attached.getOrPut(id) {
            Attached(
                FaceMaskProcessor(context, on) { state ->
                    main.post { channel.invokeMethod("state", mapOf("id" to id, "state" to state.wire)) }
                },
                null,
            )
        }
        entry.track?.removeProcessor(entry.processor)
        entry.processor.setOn(on)
        entry.processor.newCamera()
        entry.track = track
        track.addProcessor(entry.processor)
    }

    private fun detach(id: String) {
        val entry = attached.remove(id) ?: return
        // Waits for the picture being masked, so closing is safe after it.
        entry.track?.removeProcessor(entry.processor)
        entry.processor.close()
    }
}
