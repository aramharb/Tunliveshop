package tn.souklive.souk_live.facemask

import java.nio.ByteBuffer
import kotlin.math.max
import kotlin.math.min

/**
 * One camera picture in I420 (BT.601, limited range), read and changed as if
 * it were already turned upright: cameras deliver it lying on its side, with
 * [rotation] degrees clockwise still to apply.
 */
class VideoPicture(
    val y: ByteBuffer, val strideY: Int,
    val u: ByteBuffer, val strideU: Int,
    val v: ByteBuffer, val strideV: Int,
    val storedWidth: Int, val storedHeight: Int,
    val rotation: Int,
) {
    val width: Int get() = if (rotation % 180 == 0) storedWidth else storedHeight
    val height: Int get() = if (rotation % 180 == 0) storedHeight else storedWidth

    private fun storedX(x: Int, y: Int) = when (rotation) {
        90 -> y
        180 -> storedWidth - 1 - x
        270 -> storedWidth - 1 - y
        else -> x
    }

    private fun storedY(x: Int, y: Int) = when (rotation) {
        90 -> storedHeight - 1 - x
        180 -> storedHeight - 1 - y
        270 -> x
        else -> y
    }

    /**
     * An upright RGB copy of the square of side [side] pixels at ([left],
     * [top]), shrunk or grown to [size] x [size]. Outside the picture is black.
     */
    fun square(left: Float, top: Float, side: Float, size: Int, out: ByteArray) {
        val step = side / size
        // Average a few samples when shrinking, so small faces stay readable.
        val taps = min(3, max(1, (step / 1.5f).toInt() + 1))
        val w = width
        val h = height
        var o = 0
        for (row in 0 until size) for (col in 0 until size) {
            var sumY = 0
            var count = 0
            for (ty in 0 until taps) for (tx in 0 until taps) {
                val px = (left + (col + (tx + 0.5f) / taps) * step).toIntFloor()
                val py = (top + (row + (ty + 0.5f) / taps) * step).toIntFloor()
                if (px in 0 until w && py in 0 until h) {
                    sumY += y.at(storedY(px, py) * strideY + storedX(px, py))
                    count++
                }
            }
            val px = (left + (col + 0.5f) * step).toIntFloor()
            val py = (top + (row + 0.5f) * step).toIntFloor()
            if (count == 0 || px !in 0 until w || py !in 0 until h) {
                out[o++] = 0
                out[o++] = 0
                out[o++] = 0
                continue
            }
            val cx = storedX(px, py) shr 1
            val cy = storedY(px, py) shr 1
            val l = 1.164f * (sumY / count - 16)
            val cb = u.at(cy * strideU + cx) - 128
            val cr = v.at(cy * strideV + cx) - 128
            out[o++] = clampByte(l + 1.596f * cr)
            out[o++] = clampByte(l - 0.392f * cb - 0.813f * cr)
            out[o++] = clampByte(l + 2.017f * cb)
        }
    }

    /** Average RGB (0..1) of the square of side [side] centred at a point. */
    fun averageColour(cx: Float, cy: Float, side: Float): FloatArray? {
        val size = 6
        val bytes = ByteArray(size * size * 3)
        if (cx < side || cy < side || cx > width - side || cy > height - side) return null
        square(cx - side / 2, cy - side / 2, side, size, bytes)
        val sum = FloatArray(3)
        for (i in bytes.indices) sum[i % 3] += (bytes[i].toInt() and 255) / 255f / (size * size)
        return sum
    }

    /**
     * Paints [image] (premultiplied RGBA floats packed as 0..255 ints per
     * pixel, `AARRGGBB`) with its top-left corner at upright ([left], [top]).
     */
    fun paint(image: IntArray, imageWidth: Int, imageHeight: Int, left: Int, top: Int) {
        val x0 = max(0, left)
        val y0 = max(0, top)
        val x1 = min(width, left + imageWidth)
        val y1 = min(height, top + imageHeight)
        for (py in y0 until y1) for (px in x0 until x1) {
            val argb = image[(py - top) * imageWidth + px - left]
            val a = argb ushr 24
            if (a == 0) continue
            val r = argb shr 16 and 255
            val g = argb shr 8 and 255
            val b = argb and 255
            val sx = storedX(px, py)
            val sy = storedY(px, py)
            val at = sy * strideY + sx
            // Premultiplied, so the 16 offset is weighted by alpha as well.
            val l = (66 * r + 129 * g + 25 * b + 16 * 256 * a / 255) shr 8
            y.put(at, (l + y.at(at) * (255 - a) / 255).toByte())
            if (sx and 1 == 0 && sy and 1 == 0) {
                val uAt = (sy shr 1) * strideU + (sx shr 1)
                val vAt = (sy shr 1) * strideV + (sx shr 1)
                val base = 128 * 256 * a / 255
                val cb = (-38 * r - 74 * g + 112 * b + base) shr 8
                val cr = (112 * r - 94 * g - 18 * b + base) shr 8
                u.put(uAt, (cb + u.at(uAt) * (255 - a) / 255).coerceIn(0, 255).toByte())
                v.put(vAt, (cr + v.at(vAt) * (255 - a) / 255).coerceIn(0, 255).toByte())
            }
        }
    }

    /** Blurs everything so much that nobody can be recognised. */
    fun blurAll() {
        blurPlane(y, strideY, storedWidth, storedHeight)
        blurPlane(u, strideU, (storedWidth + 1) / 2, (storedHeight + 1) / 2)
        blurPlane(v, strideV, (storedWidth + 1) / 2, (storedHeight + 1) / 2)
    }

    fun paintBlack() {
        fill(y, strideY, storedWidth, storedHeight, 16)
        fill(u, strideU, (storedWidth + 1) / 2, (storedHeight + 1) / 2, 128)
        fill(v, strideV, (storedWidth + 1) / 2, (storedHeight + 1) / 2, 128)
    }

    private fun fill(plane: ByteBuffer, stride: Int, w: Int, h: Int, value: Int) {
        val row = ByteArray(w) { value.toByte() }
        for (r in 0 until h) {
            plane.position(r * stride)
            plane.put(row)
        }
        plane.position(0)
    }

    /** Averages about [BLUR_CELLS] cells across the short side, then smooths. */
    private fun blurPlane(plane: ByteBuffer, stride: Int, w: Int, h: Int) {
        val cell = max(1, min(w, h) / BLUR_CELLS)
        val cols = (w + cell - 1) / cell
        val rows = (h + cell - 1) / cell
        val sums = IntArray(cols * rows)
        val counts = IntArray(cols * rows)
        val line = ByteArray(w)
        for (r in 0 until h step 2) {
            plane.position(r * stride)
            plane.get(line)
            for (c in 0 until w step 2) {
                val i = r / cell * cols + c / cell
                sums[i] += line[c].toInt() and 255
                counts[i]++
            }
        }
        val means = FloatArray(cols * rows) { sums[it].toFloat() / max(1, counts[it]) }
        val blended = FloatArray(cols)
        for (r in 0 until h) {
            val fy = ((r + 0.5f) / cell - 0.5f).coerceIn(0f, rows - 1f)
            val r0 = fy.toInt()
            val r1 = min(rows - 1, r0 + 1)
            for (c in 0 until cols) {
                val top = means[r0 * cols + c]
                blended[c] = top + (means[r1 * cols + c] - top) * (fy - r0)
            }
            for (c in 0 until w) {
                val fx = ((c + 0.5f) / cell - 0.5f).coerceIn(0f, cols - 1f)
                val c0 = fx.toInt()
                val a = blended[c0]
                line[c] = (a + (blended[min(cols - 1, c0 + 1)] - a) * (fx - c0)).toInt().toByte()
            }
            plane.position(r * stride)
            plane.put(line)
        }
        plane.position(0)
    }

    private companion object {
        const val BLUR_CELLS = 10

        fun ByteBuffer.at(i: Int) = get(i).toInt() and 255

        fun Float.toIntFloor(): Int {
            val i = toInt()
            return if (this < i) i - 1 else i
        }

        fun clampByte(v: Float) = v.toInt().coerceIn(0, 255).toByte()
    }
}
