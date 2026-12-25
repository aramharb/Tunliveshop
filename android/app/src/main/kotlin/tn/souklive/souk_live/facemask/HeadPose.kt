package tn.souklive.souk_live.facemask

import kotlin.math.abs
import kotlin.math.sqrt

/**
 * Where a head is in the upright picture, in pixels: the mesh point `v` is
 * drawn at `scale * rotation * v + (x, y)`. [rotation] is row-major and maps
 * to picture axes: x right, y down, z towards the camera.
 */
class HeadPose(val rotation: FloatArray, val scale: Float, val x: Float, val y: Float) {
    /** Half the height of the face in pixels, whatever way it is turned. */
    val radius: Float get() = scale * FACE_RADIUS

    /** 1 when the head faces the camera, 0 in profile, negative from behind. */
    val facing: Float get() = rotation[8]

    /** The same head drawn [factor] times bigger around the same centre. */
    fun enlarged(factor: Float) = HeadPose(rotation, scale * factor, x, y)

    /** Moves from this pose to [next]; [amount] 1 is [next] itself. */
    fun towards(next: HeadPose, amount: Float): HeadPose {
        if (amount >= 1f) return next
        val m = FloatArray(9) { rotation[it] + (next.rotation[it] - rotation[it]) * amount }
        return HeadPose(
            orthonormal(m),
            scale + (next.scale - scale) * amount,
            x + (next.x - x) * amount,
            y + (next.y - y) * amount,
        )
    }

    companion object {
        /** Half the height of [FaceMesh], in its own units. */
        const val FACE_RADIUS = 9f

        /**
         * The head whose [model] points land closest to the [picture] points
         * (both x, y, z; picture z towards the camera), by Horn's method.
         * Null when the points say nothing, such as all in one place.
         */
        fun fit(model: FloatArray, picture: FloatArray): HeadPose? {
            val n = model.size / 3
            if (n < 3 || picture.size != model.size) return null
            val cm = DoubleArray(3)
            val cp = DoubleArray(3)
            for (i in 0 until n) for (k in 0..2) {
                // The model's y goes up, the picture's goes down.
                cm[k] += flip(k) * model[i * 3 + k].toDouble() / n
                cp[k] += picture[i * 3 + k].toDouble() / n
            }
            val s = Array(3) { DoubleArray(3) }
            var modelSize = 0.0
            var pictureSize = 0.0
            for (i in 0 until n) for (a in 0..2) {
                val m = flip(a) * model[i * 3 + a] - cm[a]
                modelSize += m * m
                val own = picture[i * 3 + a] - cp[a]
                pictureSize += own * own
                for (b in 0..2) s[a][b] += m * (picture[i * 3 + b] - cp[b])
            }
            if (!(modelSize > 1e-9) || !(pictureSize > 1e-6) || !pictureSize.isFinite()) return null
            val q = largestEigenvector(
                arrayOf(
                    doubleArrayOf(s[0][0] + s[1][1] + s[2][2], s[1][2] - s[2][1], s[2][0] - s[0][2], s[0][1] - s[1][0]),
                    doubleArrayOf(s[1][2] - s[2][1], s[0][0] - s[1][1] - s[2][2], s[0][1] + s[1][0], s[2][0] + s[0][2]),
                    doubleArrayOf(s[2][0] - s[0][2], s[0][1] + s[1][0], s[1][1] - s[0][0] - s[2][2], s[1][2] + s[2][1]),
                    doubleArrayOf(s[0][1] - s[1][0], s[2][0] + s[0][2], s[1][2] + s[2][1], s[2][2] - s[0][0] - s[1][1]),
                ),
            )
            val (w, x, y, z) = q
            val r = doubleArrayOf(
                1 - 2 * (y * y + z * z), 2 * (x * y - w * z), 2 * (x * z + w * y),
                2 * (x * y + w * z), 1 - 2 * (x * x + z * z), 2 * (y * z - w * x),
                2 * (x * z - w * y), 2 * (y * z + w * x), 1 - 2 * (x * x + y * y),
            )
            var along = 0.0
            for (a in 0..2) for (b in 0..2) along += r[b * 3 + a] * s[a][b]
            val scale = along / modelSize
            if (!(scale > 0)) return null
            val tx = cp[0] - scale * (r[0] * cm[0] + r[1] * cm[1] + r[2] * cm[2])
            val ty = cp[1] - scale * (r[3] * cm[0] + r[4] * cm[1] + r[5] * cm[2])
            // Fold the flip of the model's y into the matrix.
            return HeadPose(
                FloatArray(9) { (r[it] * flip(it % 3)).toFloat() },
                scale.toFloat(), tx.toFloat(), ty.toFloat(),
            )
        }

        private fun flip(axis: Int) = if (axis == 1) -1.0 else 1.0

        /** Jacobi rotations on a symmetric 4x4 matrix. */
        private fun largestEigenvector(a: Array<DoubleArray>): DoubleArray {
            val v = Array(4) { i -> DoubleArray(4) { j -> if (i == j) 1.0 else 0.0 } }
            repeat(12) {
                for (p in 0..2) for (q in p + 1..3) {
                    if (abs(a[p][q]) < 1e-12) continue
                    val theta = (a[q][q] - a[p][p]) / (2 * a[p][q])
                    val t = (if (theta >= 0) 1.0 else -1.0) / (abs(theta) + sqrt(theta * theta + 1))
                    val c = 1 / sqrt(t * t + 1)
                    val s = t * c
                    for (k in 0..3) {
                        val kp = a[k][p]
                        val kq = a[k][q]
                        a[k][p] = c * kp - s * kq
                        a[k][q] = s * kp + c * kq
                    }
                    for (k in 0..3) {
                        val pk = a[p][k]
                        val qk = a[q][k]
                        a[p][k] = c * pk - s * qk
                        a[q][k] = s * pk + c * qk
                        val vp = v[k][p]
                        val vq = v[k][q]
                        v[k][p] = c * vp - s * vq
                        v[k][q] = s * vp + c * vq
                    }
                }
            }
            val best = (0..3).maxByOrNull { a[it][it] }!!
            return DoubleArray(4) { v[it][best] }
        }

        /** Makes a blended rotation a rotation again (rows; keeps the flip). */
        private fun orthonormal(m: FloatArray): FloatArray {
            fun unit(a: FloatArray): FloatArray {
                val l = sqrt(a[0] * a[0] + a[1] * a[1] + a[2] * a[2]).coerceAtLeast(1e-6f)
                return floatArrayOf(a[0] / l, a[1] / l, a[2] / l)
            }
            val r0 = unit(floatArrayOf(m[0], m[1], m[2]))
            val d = r0[0] * m[3] + r0[1] * m[4] + r0[2] * m[5]
            val r1 = unit(floatArrayOf(m[3] - d * r0[0], m[4] - d * r0[1], m[5] - d * r0[2]))
            // Determinant -1: the picture's y is the model's y turned over.
            val r2 = floatArrayOf(
                -(r0[1] * r1[2] - r0[2] * r1[1]),
                -(r0[2] * r1[0] - r0[0] * r1[2]),
                -(r0[0] * r1[1] - r0[1] * r1[0]),
            )
            return r0 + r1 + r2
        }
    }
}
