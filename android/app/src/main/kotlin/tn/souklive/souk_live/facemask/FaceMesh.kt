package tn.souklive.souk_live.facemask

/**
 * The generic 3D face the cartoon is drawn on. It is the same for everyone:
 * the shape of the seller's own face is never used.
 *
 * Units are centimetres: x to the person's left, y up, z towards the camera.
 */
class FaceMesh(val positions: FloatArray, val triangles: IntArray) {
    val vertexCount: Int get() = positions.size / 3

    companion object {
        /** Reads the `v` and `f` lines of a Wavefront OBJ file. */
        fun parse(lines: Sequence<String>): FaceMesh {
            val positions = ArrayList<Float>()
            val triangles = ArrayList<Int>()
            for (line in lines) {
                val parts = line.trim().split(' ')
                when (parts[0]) {
                    "v" -> for (i in 1..3) positions.add(parts[i].toFloat())
                    "f" -> for (i in 1..3) triangles.add(parts[i].toInt() - 1)
                }
            }
            require(positions.isNotEmpty() && triangles.isNotEmpty()) { "Empty face mesh" }
            return FaceMesh(positions.toFloatArray(), triangles.toIntArray())
        }
    }
}
