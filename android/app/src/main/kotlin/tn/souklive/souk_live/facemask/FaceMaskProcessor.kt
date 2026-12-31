package tn.souklive.souk_live.facemask

import android.content.Context
import android.os.SystemClock
import android.util.Log
import com.cloudwebrtc.webrtc.video.LocalVideoTrack
import org.webrtc.JavaI420Buffer
import org.webrtc.VideoFrame

/**
 * Sits between the camera and everything that uses its picture (the seller's
 * own view and the live), so nobody gets a picture it has not passed.
 *
 * While the mask is on, the camera picture itself is never returned when it
 * could not be masked: a picture that fails is replaced by the last masked
 * one (black if there is none yet), and the mask carries on with the next.
 * Only a failure that lasts ([FailureGate]) stops it, on the last masked
 * picture, and tells the app why.
 */
class FaceMaskProcessor(
    private val context: Context,
    @Volatile private var on: Boolean,
    private val onState: (MaskState, String?) -> Unit,
) : LocalVideoTrack.ExternalVideoFrameProcessing {
    private var finder: MediaPipeFaceFinder? = null
    private var engine: FaceMaskEngine? = null
    private val gate = FailureGate()
    private var failure: String? = null
    private var lastTimeMs = 0L
    private var frames = 0
    private var workMs = 0L

    /** The last masked picture, kept to stand in for one that fails. */
    private var lastGood: JavaI420Buffer? = null
    private var lastGoodRotation = 0

    @Volatile private var restart = false

    private var state: MaskState? = null

    /** Ready before it is needed, in case memory runs out. */
    private val black = blackBuffer(16, 16)

    fun setOn(value: Boolean) {
        restart = true
        on = value
    }

    /** A new camera: forget where faces were, and try again after a failure. */
    fun newCamera() {
        restart = true
    }

    override fun onFrame(frame: VideoFrame): VideoFrame {
        if (!on) {
            forgetLastGood()
            report(MaskState.OFF)
            return frame
        }
        if (restart) {
            restart = false
            gate.reset()
            failure = null
            // Say the state again after a retry, even if it is the same.
            state = null
            forgetLastGood()
            engine?.reset()
        }
        if (!gate.stopped) {
            try {
                val out = masked(frame)
                gate.ok()
                keep(out, frame.rotation)
                return out
            } catch (error: Throwable) {
                val cannotStart = error is StartFailure
                if (!gate.failed(SystemClock.elapsedRealtime(), forGood = cannotStart)) {
                    Log.w(TAG, "Face mask: one picture failed, the last masked one is shown", error)
                    return standIn(frame)
                }
                Log.e(TAG, "Face mask stopped, the picture stays on the last masked one", error)
                failure = describe(error)
            }
        }
        report(MaskState.FAILED)
        return standIn(frame)
    }

    /** The last masked picture again, or black: never the camera picture. */
    private fun standIn(frame: VideoFrame): VideoFrame {
        val last = lastGood
        if (last != null && last.width == frame.buffer.width && last.height == frame.buffer.height) {
            last.retain()
            return VideoFrame(last, lastGoodRotation, frame.timestampNs)
        }
        return try {
            VideoFrame(blackBuffer(frame.buffer.width, frame.buffer.height), frame.rotation, frame.timestampNs)
        } catch (error: Throwable) {
            Log.e(TAG, "No memory for a black picture", error)
            black.retain()
            VideoFrame(black, frame.rotation, frame.timestampNs)
        }
    }

    /** The track releases [out] once delivered, so it is retained once more here. */
    private fun keep(out: VideoFrame, rotation: Int) {
        val buffer = out.buffer as? JavaI420Buffer ?: return
        buffer.retain()
        lastGood?.release()
        lastGood = buffer
        lastGoodRotation = rotation
    }

    private fun forgetLastGood() {
        lastGood?.release()
        lastGood = null
    }

    private fun masked(frame: VideoFrame): VideoFrame {
        val began = SystemClock.elapsedRealtime()
        val engine = engine ?: try {
            createEngine()
        } catch (error: Throwable) {
            throw StartFailure(error)
        }
        val out = copyOf(frame.buffer)
        try {
            lastTimeMs = maxOf(lastTimeMs + 1, began)
            val picture = VideoPicture(
                out.dataY, out.strideY, out.dataU, out.strideU, out.dataV, out.strideV,
                out.width, out.height, frame.rotation,
            )
            report(engine.process(picture, lastTimeMs))
        } catch (error: Throwable) {
            out.release()
            throw error
        }
        workMs += SystemClock.elapsedRealtime() - began
        if (++frames == LOG_EVERY) {
            Log.i(TAG, "Face mask: ${workMs / frames} ms per picture at ${out.width}x${out.height}")
            frames = 0
            workMs = 0
        }
        return VideoFrame(out, frame.rotation, frame.timestampNs)
    }

    private fun createEngine(): FaceMaskEngine {
        finder?.close()
        finder = null
        val mesh = context.assets.open("facemask/face_mesh.obj").bufferedReader()
            .useLines { FaceMesh.parse(it) }
        val created = MediaPipeFaceFinder(context)
        finder = created
        return FaceMaskEngine(mesh, created).also { engine = it }
    }

    /** A copy that is ours to paint on; the camera keeps its own. */
    private fun copyOf(buffer: VideoFrame.Buffer): JavaI420Buffer {
        val from = checkNotNull(buffer.toI420()) { "The camera picture could not be read" }
        try {
            val to = JavaI420Buffer.allocate(from.width, from.height)
            val halfWidth = (from.width + 1) / 2
            val halfHeight = (from.height + 1) / 2
            copyPlane(from.dataY, from.strideY, to.dataY, to.strideY, from.width, from.height)
            copyPlane(from.dataU, from.strideU, to.dataU, to.strideU, halfWidth, halfHeight)
            copyPlane(from.dataV, from.strideV, to.dataV, to.strideV, halfWidth, halfHeight)
            return to
        } finally {
            from.release()
        }
    }

    private fun report(now: MaskState) {
        if (now == state) return
        state = now
        onState(now, if (now == MaskState.FAILED) failure else null)
    }

    /** Call once no track uses this processor any more. */
    fun close() {
        engine = null
        finder?.close()
        finder = null
        forgetLastGood()
        black.release()
    }

    /** The models or the face finder could not be set up: trying again per picture won't help. */
    private class StartFailure(cause: Throwable) : RuntimeException(cause)

    private companion object {
        const val TAG = "FaceMask"

        /** A short reason for the seller's screen, so a phone test says what broke. */
        fun describe(error: Throwable): String {
            val start = error is StartFailure
            val cause = if (start) error.cause ?: error else error
            val message = cause.message?.lineSequence()?.firstOrNull()?.take(MAX_REASON).orEmpty()
            val what = cause.javaClass.simpleName + if (message.isEmpty()) "" else ": $message"
            return if (start) "start, $what" else what
        }

        const val MAX_REASON = 120
        const val LOG_EVERY = 150

        fun copyPlane(
            from: java.nio.ByteBuffer, fromStride: Int,
            to: java.nio.ByteBuffer, toStride: Int,
            width: Int, height: Int,
        ) = org.webrtc.YuvHelper.copyPlane(from, fromStride, to, toStride, width, height)

        fun blackBuffer(width: Int, height: Int): JavaI420Buffer {
            val buffer = JavaI420Buffer.allocate(width, height)
            VideoPicture(
                buffer.dataY, buffer.strideY, buffer.dataU, buffer.strideU, buffer.dataV, buffer.strideV,
                width, height, 0,
            ).paintBlack()
            return buffer
        }
    }
}
