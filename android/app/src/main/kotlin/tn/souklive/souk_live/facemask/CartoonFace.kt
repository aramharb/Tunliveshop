package tn.souklive.souk_live.facemask

import kotlin.math.abs
import kotlin.math.ceil
import kotlin.math.exp
import kotlin.math.floor
import kotlin.math.max
import kotlin.math.min
import kotlin.math.sqrt

/** What the cartoon does: 0 is closed, 1 is wide open. Gaze is -1..1. */
data class Expression(
    val leftEye: Float = 1f,
    val rightEye: Float = 1f,
    val mouth: Float = 0f,
    val gazeX: Float = 0f,
    val gazeY: Float = 0f,
)

/**
 * Draws the cartoon face: an original design painted on the generic
 * [FaceMesh], with a small software renderer so that it behaves the same on
 * every phone. It is opaque; nothing of the real face shows through.
 */
class CartoonFace(private val mesh: FaceMesh) {
    /** The last drawing, as premultiplied `AARRGGBB`. */
    var image = IntArray(0)
        private set
    var imageWidth = 0
        private set
    var imageHeight = 0
        private set
    var left = 0
        private set
    var top = 0
        private set

    private val shape = cartoonShape(mesh)
    private val normals = normalsOf(shape, mesh.triangles)
    private val px = FloatArray(mesh.vertexCount)
    private val py = FloatArray(mesh.vertexCount)
    private val pz = FloatArray(mesh.vertexCount)
    private val light = FloatArray(mesh.vertexCount)
    private var colour = FloatArray(0)
    private var depth = FloatArray(0)
    private var cover = FloatArray(0)
    private val rgb = FloatArray(3)

    /** The parts of the design that do not move, painted once per skin tone. */
    private val still = FloatArray(STILL_SIZE * STILL_SIZE * 3)
    private var stillSkin: FloatArray? = null
    private var drawsSinceStill = 0
    private var eyeShade = FloatArray(3)
    private var cornerShade = FloatArray(3)

    /**
     * Draws the face at [pose]. [skin] is the RGB (0..1) of the cartoon's
     * skin and [outline] the seller's face outline in picture pixels (x, y
     * pairs), which is filled first so a face that sticks out of the generic
     * mesh is covered too.
     */
    fun draw(
        pose: HeadPose,
        expression: Expression,
        skin: FloatArray,
        outline: FloatArray?,
        pictureWidth: Int,
        pictureHeight: Int,
    ) {
        val r = pose.rotation
        val s = pose.scale
        var x0 = Float.MAX_VALUE
        var y0 = Float.MAX_VALUE
        var x1 = -Float.MAX_VALUE
        var y1 = -Float.MAX_VALUE
        for (i in 0 until mesh.vertexCount) {
            val a = shape[i * 3]
            val b = shape[i * 3 + 1]
            val c = shape[i * 3 + 2]
            px[i] = s * (r[0] * a + r[1] * b + r[2] * c) + pose.x
            py[i] = s * (r[3] * a + r[4] * b + r[5] * c) + pose.y
            pz[i] = s * (r[6] * a + r[7] * b + r[8] * c)
            val nx = normals[i * 3]
            val ny = normals[i * 3 + 1]
            val nz = normals[i * 3 + 2]
            val vx = r[0] * nx + r[1] * ny + r[2] * nz
            val vy = r[3] * nx + r[4] * ny + r[5] * nz
            val vz = r[6] * nx + r[7] * ny + r[8] * nz
            // Soft light from above, a little darker towards the edges.
            light[i] = 0.60f + 0.40f * max(0f, vz) - 0.17f * vy - 0.07f * vx
            x0 = min(x0, px[i])
            y0 = min(y0, py[i])
            x1 = max(x1, px[i])
            y1 = max(y1, py[i])
        }
        if (outline != null) {
            for (i in outline.indices step 2) {
                x0 = min(x0, outline[i])
                x1 = max(x1, outline[i])
                y0 = min(y0, outline[i + 1])
                y1 = max(y1, outline[i + 1])
            }
        }
        left = max(0, floor(x0).toInt() - 1)
        top = max(0, floor(y0).toInt() - 1)
        imageWidth = max(0, min(pictureWidth, ceil(x1).toInt() + 1) - left)
        imageHeight = max(0, min(pictureHeight, ceil(y1).toInt() + 1) - top)
        if (imageWidth == 0 || imageHeight == 0) return

        // Small faces are drawn at twice the size for clean edges.
        val fine = if (max(imageWidth, imageHeight) <= FINE_LIMIT) 2 else 1
        val w = imageWidth * fine
        val h = imageHeight * fine
        if (depth.size < w * h) {
            depth = FloatArray(w * h)
            colour = FloatArray(w * h * 3)
            cover = FloatArray(w * h)
        }
        depth.fill(NOTHING, 0, w * h)
        paintStill(skin)
        if (outline != null) fillOutline(outline, skin, fine, w, h)
        val t = mesh.triangles
        for (i in t.indices step 3) triangle(t[i], t[i + 1], t[i + 2], expression, skin, fine, w, h)
        shrink(fine, w)
    }

    private fun triangle(a: Int, b: Int, c: Int, e: Expression, skin: FloatArray, fine: Int, w: Int, h: Int) {
        val ax = (px[a] - left) * fine
        val ay = (py[a] - top) * fine
        val bx = (px[b] - left) * fine
        val by = (py[b] - top) * fine
        val cx = (px[c] - left) * fine
        val cy = (py[c] - top) * fine
        val area = (bx - ax) * (cy - ay) - (by - ay) * (cx - ax)
        if (abs(area) < 1e-4f) return
        val minX = max(0, floor(min(ax, min(bx, cx))).toInt())
        val maxX = min(w - 1, ceil(max(ax, max(bx, cx))).toInt())
        val minY = max(0, floor(min(ay, min(by, cy))).toInt())
        val maxY = min(h - 1, ceil(max(ay, max(by, cy))).toInt())
        for (y in minY..maxY) for (x in minX..maxX) {
            val qx = x + 0.5f
            val qy = y + 0.5f
            val wb = ((qx - ax) * (cy - ay) - (qy - ay) * (cx - ax)) / area
            val wc = ((bx - ax) * (qy - ay) - (by - ay) * (qx - ax)) / area
            val wa = 1 - wb - wc
            if (wa < -EDGE || wb < -EDGE || wc < -EDGE) continue
            val z = wa * pz[a] + wb * pz[b] + wc * pz[c]
            val at = y * w + x
            if (z <= depth[at]) continue
            depth[at] = z
            val p = mesh.positions
            val u = wa * p[a * 3] + wb * p[b * 3] + wc * p[c * 3]
            val v = wa * p[a * 3 + 1] + wb * p[b * 3 + 1] + wc * p[c * 3 + 1]
            design(u, v, e)
            val l = wa * light[a] + wb * light[b] + wc * light[c]
            colour[at * 3] = rgb[0] * l
            colour[at * 3 + 1] = rgb[1] * l
            colour[at * 3 + 2] = rgb[2] * l
            // The forehead fades into the hair instead of cutting it.
            cover[at] = smooth((HAIR_TO - v) / (HAIR_TO - HAIR_FROM))
        }
    }

    /** Repaints [still] when the skin tone has changed enough to be seen. */
    private fun paintStill(skin: FloatArray) {
        drawsSinceStill++
        val old = stillSkin
        if (old != null) {
            val change = max(abs(old[0] - skin[0]), max(abs(old[1] - skin[1]), abs(old[2] - skin[2])))
            if (change < 0.008f || drawsSinceStill < STILL_EVERY) return
        }
        drawsSinceStill = 0
        stillSkin = skin.copyOf()
        eyeShade = shade(skin, 0.86f)
        cornerShade = shade(skin, 0.6f)
        for (row in 0 until STILL_SIZE) for (col in 0 until STILL_SIZE) {
            stillDesign((col + 0.5f) / STILL_SCALE - STILL_HALF, (row + 0.5f) / STILL_SCALE - STILL_HALF, skin)
            rgb.copyInto(still, (row * STILL_SIZE + col) * 3)
        }
    }

    /** The colour of the design at front-view point ([x], [y]), into [rgb]. */
    private fun design(x: Float, y: Float, e: Expression) {
        val fx = ((x + STILL_HALF) * STILL_SCALE - 0.5f).coerceIn(0f, STILL_SIZE - 1.01f)
        val fy = ((y + STILL_HALF) * STILL_SCALE - 0.5f).coerceIn(0f, STILL_SIZE - 1.01f)
        val col = fx.toInt()
        val row = fy.toInt()
        val at = (row * STILL_SIZE + col) * 3
        val below = at + STILL_SIZE * 3
        for (k in 0..2) {
            val a = still[at + k] + (still[at + 3 + k] - still[at + k]) * (fx - col)
            val b = still[below + k] + (still[below + 3 + k] - still[below + k]) * (fx - col)
            rgb[k] = a + (b - a) * (fy - row)
        }
        eye(x, abs(x), y, if (x > 0) e.leftEye else e.rightEye, e)
        mouth(x, y, e.mouth)
    }

    private fun stillDesign(x: Float, y: Float, skin: FloatArray) {
        rgb[0] = skin[0]
        rgb[1] = skin[1]
        rgb[2] = skin[2]
        val ax = abs(x)
        // Rosy cheeks and nose.
        mix(BLUSH, 0.30f * glow(ax - 4.5f, y + 0.9f, 1.7f))
        mix(BLUSH, 0.16f * glow(ax, y + 0.6f, 1.2f))
        // Light on the nose, forehead and cheekbones; shade beside the nose.
        mix(shade(skin, 0.74f), 0.55f * glow(ax - 1.25f, (y + 0.7f) * 0.6f, 0.62f))
        mix(WHITE, 0.38f * glow(x + 0.1f, y + 0.55f, 0.5f) + 0.12f * glow(x, (y - 1.6f) * 0.4f, 0.4f))
        mix(WHITE, 0.13f * glow(x * 0.6f, y - 6.2f, 1.5f) + 0.12f * glow(ax - 4.9f, y - 0.1f, 0.9f))
        mix(shade(skin, 0.78f), 0.45f * glow(x * 0.6f, y + 6.3f, 0.55f))
        // Nostrils and the shadow under the nose.
        mix(shade(skin, 0.55f), 0.75f * ellipse(ax - 0.62f, y + 1.95f, 0.34f, 0.17f))
        mix(shade(skin, 0.8f), 0.6f * glow(x, y + 2.35f, 0.6f))
        // Thick rounded eyebrows.
        val arch = 5.5f - 0.16f * (ax - 2.9f) * (ax - 2.9f)
        val thick = 0.42f * (1 - 0.28f * abs(ax - 2.6f) / 2f)
        if (ax in 1.0f..5.0f) {
            val ends = min(smooth((ax - 1.0f) / 0.3f), smooth((5.0f - ax) / 0.6f))
            mix(BROW, ends * soft(thick - abs(y - arch), 0.08f))
        }
    }

    private fun eye(x: Float, ax: Float, y: Float, open: Float, e: Expression) {
        val ex = ax - EYE_X
        val ey = y - EYE_Y
        if (abs(ex) > 2.3f || abs(ey) > 2f) return
        val inside = ellipse(ex, ey, EYE_RX, EYE_RY)
        // The lids meet a little under the middle.
        val curve = sqrt(max(0f, 1 - (ex / EYE_RX) * (ex / EYE_RX)))
        val upper = -0.35f + (EYE_RY * curve + 0.35f) * open
        mix(eyeShade, 0.7f * ellipse(ex, ey, EYE_RX + 0.28f, EYE_RY + 0.26f))
        val ball = inside * soft(upper - ey, 0.07f)
        if (ball > 0) {
            mix(EYE_WHITE, ball)
            val ix = x - (if (x > 0) EYE_X else -EYE_X) - 0.4f * e.gazeX
            val iy = ey + 0.05f + 0.3f * e.gazeY
            mix(IRIS_EDGE, ball * ellipse(ix, iy, 1.0f, 1.04f))
            mix(IRIS, ball * ellipse(ix, iy + 0.08f, 0.84f, 0.86f))
            mix(PUPIL, ball * ellipse(ix, iy, 0.5f, 0.52f))
            mix(WHITE, ball * ellipse(ix + 0.32f, iy - 0.36f, 0.24f, 0.24f))
            mix(WHITE, 0.8f * ball * ellipse(ix - 0.3f, iy + 0.36f, 0.11f, 0.11f))
        }
        // The lash line follows the upper lid.
        if (abs(ex) < EYE_RX + 0.15f) {
            mix(BROW, soft(0.15f - abs(ey - upper), 0.07f) * smooth((EYE_RX + 0.15f - abs(ex)) / 0.3f))
        }
    }

    private fun mouth(x: Float, y: Float, open: Float) {
        val my = y - MOUTH_Y
        val half = 2.0f - 0.25f * open
        val ax = abs(x) / half
        if (ax > 1.25f || my > 1.6f || my < -3.2f) return
        // A gentle smile: the corners sit higher than the middle.
        val smile = 0.55f * ax * ax - 0.2f
        val round = sqrt(max(0f, 1 - ax * ax))
        val upper = smile + 0.12f * round
        val lower = smile - (0.12f + 1.7f * open) * round
        val lips = soft(upper + 0.38f * round - my, 0.08f) * soft(my - lower + 0.5f * round, 0.08f)
        if (ax < 1) mix(LIPS, lips)
        val gap = soft(upper - my, 0.06f) * soft(my - lower, 0.06f)
        if (ax < 1) {
            mix(MOUTH, gap)
            if (open > 0.12f) {
                mix(TONGUE, gap * ellipse(x, my - lower - 0.1f, 1.1f, 0.65f * open + 0.1f))
                mix(EYE_WHITE, gap * soft(my - (upper - 0.42f), 0.06f) * smooth((0.88f - ax) / 0.12f))
            }
        }
        mix(cornerShade, 0.8f * ellipse(abs(x) - half, my - 0.35f, 0.16f, 0.16f))
    }

    private fun mix(c: FloatArray, amount: Float) {
        if (amount <= 0f) return
        val a = min(1f, amount)
        for (k in 0..2) rgb[k] += (c[k] - rgb[k]) * a
    }

    /** Fills the convex [outline] with plain skin, behind the mesh. */
    private fun fillOutline(outline: FloatArray, skin: FloatArray, fine: Int, w: Int, h: Int) {
        val n = outline.size / 2
        for (y in 0 until h) {
            val py = top + (y + 0.5f) / fine
            var from = Float.MAX_VALUE
            var to = -Float.MAX_VALUE
            for (i in 0 until n) {
                val j = (i + 1) % n
                val ay = outline[i * 2 + 1]
                val by = outline[j * 2 + 1]
                if ((ay <= py) == (by <= py)) continue
                val x = outline[i * 2] + (py - ay) / (by - ay) * (outline[j * 2] - outline[i * 2])
                from = min(from, x)
                to = max(to, x)
            }
            if (from > to) continue
            val x0 = max(0, ((from - left) * fine).toInt())
            val x1 = min(w - 1, ((to - left) * fine).toInt())
            for (x in x0..x1) {
                val at = y * w + x
                depth[at] = BEHIND
                cover[at] = 1f
                for (k in 0..2) colour[at * 3 + k] = skin[k] * 0.72f
            }
        }
    }

    private fun shrink(fine: Int, w: Int) {
        if (image.size < imageWidth * imageHeight) image = IntArray(imageWidth * imageHeight)
        val samples = fine * fine
        for (y in 0 until imageHeight) for (x in 0 until imageWidth) {
            var hit = 0f
            var r = 0f
            var g = 0f
            var b = 0f
            for (sy in 0 until fine) for (sx in 0 until fine) {
                val at = (y * fine + sy) * w + x * fine + sx
                if (depth[at] == NOTHING) continue
                val c = cover[at]
                hit += c
                r += c * min(1f, colour[at * 3])
                g += c * min(1f, colour[at * 3 + 1])
                b += c * min(1f, colour[at * 3 + 2])
            }
            val k = 255f / samples
            image[y * imageWidth + x] = if (hit <= 0f) {
                0
            } else {
                ((hit * k).toInt() shl 24) or ((r * k).toInt() shl 16) or ((g * k).toInt() shl 8) or (b * k).toInt()
            }
        }
    }

    private companion object {
        const val FINE_LIMIT = 280
        const val NOTHING = -Float.MAX_VALUE
        const val BEHIND = -1e30f
        const val EDGE = 0.002f

        const val STILL_SIZE = 288
        const val STILL_HALF = 10f
        const val STILL_SCALE = STILL_SIZE / (2 * STILL_HALF)
        const val STILL_EVERY = 30

        /** Height on the mesh where the forehead starts and ends its fade. */
        const val HAIR_FROM = 7.1f
        const val HAIR_TO = 8.3f

        const val EYE_X = 3.05f
        const val EYE_Y = 2.35f
        const val EYE_RX = 1.85f
        const val EYE_RY = 1.6f
        const val MOUTH_Y = -4.5f

        val BLUSH = floatArrayOf(0.95f, 0.45f, 0.42f)
        val BROW = floatArrayOf(0.17f, 0.10f, 0.08f)
        val EYE_WHITE = floatArrayOf(1f, 0.99f, 0.97f)
        val IRIS_EDGE = floatArrayOf(0.24f, 0.13f, 0.07f)
        val IRIS = floatArrayOf(0.52f, 0.31f, 0.15f)
        val PUPIL = floatArrayOf(0.05f, 0.03f, 0.03f)
        val WHITE = floatArrayOf(1.1f, 1.1f, 1.1f)
        val LIPS = floatArrayOf(0.82f, 0.38f, 0.36f)
        val MOUTH = floatArrayOf(0.36f, 0.09f, 0.10f)
        val TONGUE = floatArrayOf(0.88f, 0.42f, 0.42f)

        fun shade(c: FloatArray, k: Float) = floatArrayOf(c[0] * k, c[1] * k * 0.96f, c[2] * k * 0.94f)

        fun smooth(t: Float): Float {
            val c = t.coerceIn(0f, 1f)
            return c * c * (3 - 2 * c)
        }

        /** 1 inside ([d] > 0), 0 outside, with an edge [width] wide. */
        fun soft(d: Float, width: Float) = smooth(d / width + 0.5f)

        fun ellipse(x: Float, y: Float, rx: Float, ry: Float): Float {
            val d = sqrt((x / rx) * (x / rx) + (y / ry) * (y / ry))
            return soft((1 - d) * min(rx, ry), 0.08f)
        }

        fun glow(x: Float, y: Float, size: Float) = exp(-(x * x + y * y) / (size * size))

        /**
         * The mesh made rounder and a little larger than a real face, with a
         * smaller nose, so it covers the seller and looks like a cartoon.
         */
        fun cartoonShape(mesh: FaceMesh): FloatArray {
            val out = mesh.positions.copyOf()
            for (i in 0 until mesh.vertexCount) {
                val x = out[i * 3]
                val y = out[i * 3 + 1]
                val z = out[i * 3 + 2]
                val nose = glow(x, y + 0.6f, 1.9f)
                out[i * 3] = x * (1.12f + 0.05f * glow(0f, y + 3f, 4f))
                out[i * 3 + 1] = (y + 0.6f) * 1.10f - 0.6f
                out[i * 3 + 2] = z - 0.6f * nose * max(0f, z - 5.4f) + 0.25f
            }
            return out
        }

        fun normalsOf(p: FloatArray, triangles: IntArray): FloatArray {
            val n = FloatArray(p.size)
            for (i in triangles.indices step 3) {
                val a = triangles[i] * 3
                val b = triangles[i + 1] * 3
                val c = triangles[i + 2] * 3
                val ux = p[b] - p[a]
                val uy = p[b + 1] - p[a + 1]
                val uz = p[b + 2] - p[a + 2]
                val vx = p[c] - p[a]
                val vy = p[c + 1] - p[a + 1]
                val vz = p[c + 2] - p[a + 2]
                val x = uy * vz - uz * vy
                val y = uz * vx - ux * vz
                val z = ux * vy - uy * vx
                for (v in intArrayOf(a, b, c)) {
                    n[v] += x
                    n[v + 1] += y
                    n[v + 2] += z
                }
            }
            for (i in n.indices step 3) {
                val l = sqrt(n[i] * n[i] + n[i + 1] * n[i + 1] + n[i + 2] * n[i + 2]).coerceAtLeast(1e-6f)
                n[i] /= l
                n[i + 1] /= l
                n[i + 2] /= l
            }
            return n
        }
    }
}
