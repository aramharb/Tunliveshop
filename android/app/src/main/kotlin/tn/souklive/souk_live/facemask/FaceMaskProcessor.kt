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
 * While the mask is on, a picture that cannot be masked is replaced by black:
 * the camera picture itself is never returned.
 */
class FaceMaskProcessor(
    private val context: Context,
    @Volatile private var on: Boolean,
    private val onState: (MaskState) -> Unit,
) : LocalVideoTrack.ExternalVideoFrameProcessing {
    private var finder: MediaPipeFaceFinder? = null
    private var engine: FaceMaskEngine? = null
    private var failed = false
    private var lastTimeMs = 0L
    private var frames = 0
    private var workMs = 0L

    @Volatile private var restart = false

    @Volatile private var noFace = false
    private var state: MaskState? = null

    /** Ready before it is needed, in case memory runs out. */
    private val black = blackBuffer(16, 16)

    fun setOn(value: Boolean) {
        restart = true
        on = value
    }

    /** The seller tapped "my face is not in the picture". */
    fun confirmNoFace() {
        noFace = true
    }

    /** A new camera: forget where faces were, and try again after a failure. */
    fun newCamera() {
        restart = true
    }

    override fun onFrame(frame: VideoFrame): VideoFrame {
        if (!on) {
            report(MaskState.OFF)
            return frame
        }
        if (restart) {
            restart = false
            noFace = false
            failed = false
            engine?.reset()
        }
        if (!failed) {
            try {
                return masked(frame)
            } catch (error: Throwable) {
                Log.e(TAG, "Face mask failed, the picture goes black", error)
                failed = true
            }
        }
        report(MaskState.FAILED)
        return try {
            VideoFrame(blackBuffer(frame.buffer.width, frame.buffer.height), frame.rotation, frame.timestampNs)
        } catch (error: Throwable) {
            Log.e(TAG, "No memory for a black picture", error)
            black.retain()
            VideoFrame(black, frame.rotation, frame.timestampNs)
        }
    }

    private fun masked(frame: VideoFrame): VideoFrame {
        val began = SystemClock.elapsedRealtime()
        val engine = engine ?: createEngine()
        if (noFace) {
            noFace = false
            engine.confirmNoFace()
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
        onState(now)
    }

    /** Call once no track uses this processor any more. */
    fun close() {
        engine = null
        finder?.close()
        finder = null
        black.release()
    }

    private companion object {
        const val TAG = "FaceMask"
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
