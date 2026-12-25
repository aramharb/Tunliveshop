package tn.souklive.souk_live.facemask

import kotlin.math.hypot
import kotlin.math.max
import kotlin.math.min

/** What the seller's picture looks like right now. Sent to the app by [wire]. */
enum class MaskState(val wire: String) {
    /** The mask is off: the camera picture as it is. */
    OFF("off"),

    /** Every face found is covered. */
    MASKED("masked"),

    /** No face found for a moment: the whole picture is blurred. */
    BLURRED("blurred"),

    /** The seller said there is no face in the picture, and none is found. */
    NO_FACE("noFace"),

    /** Something broke: the picture is black, never the real face. */
    FAILED("failed"),
}

/**
 * Finds people and their faces. Every picture is upright RGB, square, and
 * points come back as x, y, z in 0..1 of that square (z towards the camera).
 */
interface FaceFinder {
    /** For each person, the 11 head points of MediaPipe Pose, in its order. */
    fun heads(rgb: ByteArray, size: Int, timeMs: Long): List<FloatArray>

    /** The 478 points of MediaPipe Face Landmarker, or null. */
    fun face(rgb: ByteArray, size: Int): FloatArray?
}

/**
 * Covers every face it finds in a camera picture with [CartoonFace], and
 * decides what to show when it finds none (docs/architecture/adr/0020).
 *
 * Not thread-safe: call it from the capture thread only.
 */
class FaceMaskEngine(private val mesh: FaceMesh, private val finder: FaceFinder) {
    private class Head(var pose: HeadPose) {
        var expression = Expression()
        var outline: FloatArray? = null
        var seenAtMs = 0L

        /** True while the face itself is followed, not only the body. */
        var close = false
    }

    private val cartoon = CartoonFace(mesh)
    private val bodyRgb = ByteArray(BODY_SIZE * BODY_SIZE * 3)
    private val faceRgb = ByteArray(FACE_SIZE * FACE_SIZE * 3)
    private var heads = emptyList<Head>()
    private var skin = DEFAULT_SKIN.copyOf()
    private var framesSinceBodies = 0
    private var noFaceConfirmed = false

    private val belowForehead = (0 until mesh.vertexCount).filter { mesh.positions[it * 3 + 1] < 4.5f }

    private val bodyModel = FloatArray(33).also { out ->
        for (i in 0 until 11) {
            val at = BODY_TO_MESH[i]
            for (k in 0..2) out[i * 3 + k] = mesh.positions[at * 3 + k]
        }
        // The ears are behind the edge of the face mesh.
        for (i in 7..8) out[i * 3 + 2] -= 1.5f
    }

    /** The seller says no face is in the picture: stop blurring until one is. */
    fun confirmNoFace() {
        if (heads.isEmpty()) noFaceConfirmed = true
    }

    /** Forgets everything, for a new camera or when the mask is turned on. */
    fun reset() {
        heads = emptyList()
        noFaceConfirmed = false
        framesSinceBodies = 0
    }

    /** Masks [picture] in place. */
    fun process(picture: VideoPicture, timeMs: Long): MaskState {
        val found = find(picture, timeMs)
        if (found.isNotEmpty()) noFaceConfirmed = false
        // A head just lost keeps its mask for a moment, a little bigger.
        val held = heads.filter { old ->
            timeMs - old.seenAtMs in 0 until HOLD_MS && found.none { it === old || near(it.pose, old.pose) }
        }
        heads = found + held
        if (heads.isEmpty()) {
            if (noFaceConfirmed) return MaskState.NO_FACE
            picture.blurAll()
            return MaskState.BLURRED
        }
        for (head in heads) {
            val lost = timeMs - head.seenAtMs
            val pose = if (lost > 0) head.pose.enlarged(1.15f + 0.35f * lost / HOLD_MS) else head.pose
            cartoon.draw(
                pose, head.expression, skin,
                if (lost > 0) null else head.outline,
                picture.width, picture.height,
            )
            picture.paint(cartoon.image, cartoon.imageWidth, cartoon.imageHeight, cartoon.left, cartoon.top)
        }
        return MaskState.MASKED
    }

    private fun find(picture: VideoPicture, timeMs: Long): List<Head> {
        val result = ArrayList<Head>()
        // While every face is followed closely the body search can wait.
        val following = heads.isNotEmpty() && heads.all { it.close && it.seenAtMs != 0L }
        if (following && framesSinceBodies < BODY_EVERY) {
            framesSinceBodies++
            for (head in heads) if (follow(picture, head, head.pose, timeMs)) result.add(head)
            if (result.size == heads.size) return result
            result.clear()
        }
        framesSinceBodies = 0
        val side = max(picture.width, picture.height).toFloat()
        val left = (picture.width - side) / 2
        val top = (picture.height - side) / 2
        picture.square(left, top, side, BODY_SIZE, bodyRgb)
        for (points in finder.heads(bodyRgb, BODY_SIZE, timeMs)) {
            val pose = HeadPose.fit(bodyModel, toPicture(points, 11, left, top, side)) ?: continue
            if (pose.radius < MIN_RADIUS || result.any { near(it.pose, pose) }) continue
            val known = heads.firstOrNull { near(it.pose, pose) && it !in result }
            val head = known ?: Head(pose)
            if (!follow(picture, head, pose, timeMs)) {
                head.pose = steady(head.pose, pose)
                head.expression = LOOKING_DOWN
                head.outline = null
                head.close = false
                head.seenAtMs = timeMs
            }
            result.add(head)
        }
        // A face still followed closely counts even when the body is not found.
        for (head in heads) {
            if (head.close && result.none { it === head || near(it.pose, head.pose) } &&
                follow(picture, head, head.pose, timeMs)
            ) {
                result.add(head)
            }
        }
        return result
    }

    /** Looks for the face itself around [around]; false when it is not seen. */
    private fun follow(picture: VideoPicture, head: Head, around: HeadPose, timeMs: Long): Boolean {
        val side = around.radius * 3.6f
        val left = around.x - side / 2
        val top = around.y - side / 2
        picture.square(left, top, side, FACE_SIZE, faceRgb)
        val points = finder.face(faceRgb, FACE_SIZE) ?: return false
        val pixels = toPicture(points, mesh.vertexCount, left, top, side)
        val pose = HeadPose.fit(mesh.positions, pixels) ?: return false
        // Hair and patterns are sometimes taken for a face.
        val size = pose.radius / around.radius
        if (size !in 0.55f..1.8f || distance(pose, around) > around.radius * 0.9f) return false
        head.pose = steady(head.pose, pose)
        head.expression = expressionOf(points)
        head.outline = outlineOf(pixels, pose, belowForehead)
        head.close = true
        head.seenAtMs = timeMs
        // With both eyes open towards the camera the cheeks are really cheeks,
        // not hair, a shadow or the clothes.
        val eyes = min(head.expression.leftEye, head.expression.rightEye)
        if (pose.facing > 0.75f && eyes > 0.6f) learnSkin(picture, pixels)
        return true
    }

    /** Small shakes are smoothed; a real move is followed at once. */
    private fun steady(old: HeadPose, new: HeadPose): HeadPose {
        val moved = distance(old, new) / new.radius
        return old.towards(new, (0.45f + moved * 6f).coerceAtMost(1f))
    }

    /** The cartoon takes the light and skin tone of the cheeks, slowly. */
    private fun learnSkin(picture: VideoPicture, pixels: FloatArray) {
        val cheeks = CHEEKS.map { picture.averageColour(pixels[it * 3], pixels[it * 3 + 1], 8f) ?: return }
        // Hair, a shadow or a cloth over a cheek is not a skin tone.
        if (cheeks.any { it[0] < 0.32f || it[0] < it[1] * 1.08f || it[1] < it[2] * 0.98f }) return
        for (seen in cheeks) {
            for (k in 0..2) {
                val wanted = min(1f, seen[k] * 1.15f) * 0.6f + DEFAULT_SKIN[k] * 0.4f
                skin[k] += (max(wanted, DEFAULT_SKIN[k] * 0.7f) - skin[k]) * 0.06f
            }
        }
    }

    private fun toPicture(points: FloatArray, count: Int, left: Float, top: Float, side: Float) =
        FloatArray(count * 3) {
            when (it % 3) {
                0 -> left + points[it] * side
                1 -> top + points[it] * side
                else -> points[it] * side
            }
        }

    companion object {
        const val BODY_SIZE = 256
        const val FACE_SIZE = 256

        /** How long a lost face keeps its mask before everything is blurred. */
        const val HOLD_MS = 1000L

        /** A body search at least every this many pictures, for new people. */
        private const val BODY_EVERY = 5

        /** Faces smaller than this, in pixels, cannot be recognised. */
        private const val MIN_RADIUS = 6f

        private val DEFAULT_SKIN = floatArrayOf(0.96f, 0.74f, 0.60f)
        private val LOOKING_DOWN = Expression(leftEye = 0.45f, rightEye = 0.45f)

        /** Nose, left eye (3), right eye (3), ears, mouth corners. */
        private val BODY_TO_MESH = intArrayOf(1, 362, 386, 263, 133, 159, 33, 454, 234, 291, 61)
        private val CHEEKS = intArrayOf(50, 280)

        private fun distance(a: HeadPose, b: HeadPose) = hypot(a.x - b.x, a.y - b.y)

        private fun near(a: HeadPose, b: HeadPose) = distance(a, b) < max(a.radius, b.radius) * 1.3f

        private fun gap(p: FloatArray, a: Int, b: Int) =
            hypot(hypot(p[a * 3] - p[b * 3], p[a * 3 + 1] - p[b * 3 + 1]), p[a * 3 + 2] - p[b * 3 + 2])

        /** Eyes, mouth and gaze from the 478 face points. */
        fun expressionOf(p: FloatArray): Expression {
            fun eye(top: Int, bottom: Int, a: Int, b: Int) =
                ((gap(p, top, bottom) / max(1e-6f, gap(p, a, b)) - 0.1f) / 0.16f).coerceIn(0f, 1f)
            val mouth = ((gap(p, 13, 14) / max(1e-6f, gap(p, 61, 291)) - 0.04f) / 0.55f).coerceIn(0f, 1f)
            var gx = 0f
            var gy = 0f
            if (p.size >= 478 * 3) {
                for ((iris, a, b) in listOf(Triple(468, 33, 133), Triple(473, 362, 263))) {
                    val wide = max(1e-6f, gap(p, a, b))
                    gx += (p[iris * 3] - (p[a * 3] + p[b * 3]) / 2) / wide * 2.5f
                    gy += (p[iris * 3 + 1] - (p[a * 3 + 1] + p[b * 3 + 1]) / 2) / wide * 2.5f
                }
            }
            return Expression(
                leftEye = eye(386, 374, 362, 263), rightEye = eye(159, 145, 33, 133), mouth = mouth,
                gazeX = gx.coerceIn(-1f, 1f), gazeY = gy.coerceIn(-1f, 1f),
            )
        }

        /** The convex outline of [points], pushed a little outwards. */
        fun outlineOf(pixels: FloatArray, pose: HeadPose, points: List<Int>): FloatArray {
            val order = points.sortedWith(compareBy({ pixels[it * 3] }, { pixels[it * 3 + 1] }))
            fun turn(a: Int, b: Int, c: Int) =
                (pixels[b * 3] - pixels[a * 3]) * (pixels[c * 3 + 1] - pixels[a * 3 + 1]) -
                    (pixels[b * 3 + 1] - pixels[a * 3 + 1]) * (pixels[c * 3] - pixels[a * 3])
            fun half(points: List<Int>): List<Int> {
                val chain = ArrayList<Int>()
                for (i in points) {
                    while (chain.size >= 2 && turn(chain[chain.size - 2], chain.last(), i) <= 0) chain.removeAt(chain.size - 1)
                    chain.add(i)
                }
                return chain.dropLast(1)
            }
            val hull = half(order) + half(order.reversed())
            val cx = hull.sumOf { pixels[it * 3].toDouble() }.toFloat() / hull.size
            val cy = hull.sumOf { pixels[it * 3 + 1].toDouble() }.toFloat() / hull.size
            val out = FloatArray(hull.size * 2)
            for ((i, at) in hull.withIndex()) {
                val dx = pixels[at * 3] - cx
                val dy = pixels[at * 3 + 1] - cy
                val grow = 1 + 0.05f * pose.radius / max(1f, hypot(dx, dy))
                out[i * 2] = cx + dx * grow
                out[i * 2 + 1] = cy + dy * grow
            }
            return out
        }
    }
}
