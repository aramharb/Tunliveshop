package tn.souklive.souk_live.facemask

import android.content.Context
import com.google.mediapipe.framework.image.ByteBufferImageBuilder
import com.google.mediapipe.framework.image.MPImage
import com.google.mediapipe.tasks.components.containers.NormalizedLandmark
import com.google.mediapipe.tasks.core.BaseOptions
import com.google.mediapipe.tasks.vision.core.RunningMode
import com.google.mediapipe.tasks.vision.facelandmarker.FaceLandmarker
import com.google.mediapipe.tasks.vision.poselandmarker.PoseLandmarker
import java.nio.ByteBuffer

/** [FaceFinder] on the phone, with the models shipped in the app. */
class MediaPipeFaceFinder(context: Context) : FaceFinder, AutoCloseable {
    private val pose = PoseLandmarker.createFromOptions(
        context,
        PoseLandmarker.PoseLandmarkerOptions.builder()
            .setBaseOptions(BaseOptions.builder().setModelAssetPath("facemask/pose_landmarker_lite.task").build())
            .setRunningMode(RunningMode.VIDEO)
            .setNumPoses(MAX_PEOPLE)
            .build(),
    )

    private val face = try {
        FaceLandmarker.createFromOptions(
            context,
            FaceLandmarker.FaceLandmarkerOptions.builder()
                .setBaseOptions(BaseOptions.builder().setModelAssetPath("facemask/face_landmarker.task").build())
                .setRunningMode(RunningMode.IMAGE)
                .setNumFaces(1)
                .setMinFaceDetectionConfidence(0.4f)
                .setMinFacePresenceConfidence(0.4f)
                .build(),
        )
    } catch (error: Throwable) {
        pose.close()
        throw error
    }

    private var pixels = ByteBuffer.allocateDirect(0)

    override fun heads(rgb: ByteArray, size: Int, timeMs: Long): List<FloatArray> =
        image(rgb, size).use { image ->
            pose.detectForVideo(image, timeMs).landmarks().map { points(it.take(HEAD_POINTS)) }
        }

    override fun face(rgb: ByteArray, size: Int): FloatArray? =
        image(rgb, size).use { image ->
            face.detect(image).faceLandmarks().firstOrNull()?.let(::points)
        }

    private fun image(rgb: ByteArray, size: Int): MPImage {
        if (pixels.capacity() != rgb.size) pixels = ByteBuffer.allocateDirect(rgb.size)
        pixels.rewind()
        pixels.put(rgb)
        pixels.rewind()
        return ByteBufferImageBuilder(pixels, size, size, MPImage.IMAGE_FORMAT_RGB).build()
    }

    /** MediaPipe's z grows away from the camera; ours grows towards it. */
    private fun points(from: List<NormalizedLandmark>): FloatArray {
        val out = FloatArray(from.size * 3)
        for ((i, p) in from.withIndex()) {
            out[i * 3] = p.x()
            out[i * 3 + 1] = p.y()
            out[i * 3 + 2] = -p.z()
        }
        return out
    }

    override fun close() {
        pose.close()
        face.close()
    }

    private companion object {
        const val MAX_PEOPLE = 2
        const val HEAD_POINTS = 11
    }
}
