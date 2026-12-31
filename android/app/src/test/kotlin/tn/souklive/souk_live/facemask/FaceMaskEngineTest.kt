package tn.souklive.souk_live.facemask

import java.io.File
import java.nio.ByteBuffer
import kotlin.math.cos
import kotlin.math.sin
import org.junit.Assert.assertArrayEquals
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

private const val W = 360
private const val H = 640

/** Finds the bodies it is told about; never a face, unless [face] is set. */
private class FakeFinder : FaceFinder {
    var bodies = emptyList<FloatArray>()
    var face: FloatArray? = null
    var broken = false

    override fun heads(rgb: ByteArray, size: Int, timeMs: Long): List<FloatArray> {
        check(!broken) { "broken" }
        return bodies
    }

    override fun face(rgb: ByteArray, size: Int) = face
}

/** An upright test picture stored the way a camera with [rotation] would. */
private class TestPicture(rotation: Int = 0) {
    private val storedW = if (rotation % 180 == 0) W else H
    private val storedH = if (rotation % 180 == 0) H else W
    val y = ByteArray(storedW * storedH)
    val u = ByteArray(storedW * storedH / 4)
    val v = ByteArray(storedW * storedH / 4)
    val picture = VideoPicture(
        ByteBuffer.wrap(y), storedW, ByteBuffer.wrap(u), storedW / 2, ByteBuffer.wrap(v), storedW / 2,
        storedW, storedH, rotation,
    )

    init {
        // A fine pattern, so an untouched or blurred area is easy to tell.
        for (i in y.indices) y[i] = (if ((i % storedW / 2 + i / storedW / 2) % 2 == 0) 40 else 200).toByte()
        u.fill(90)
        v.fill(90)
    }

    fun rgb(x: Int, yy: Int): IntArray {
        val out = ByteArray(3)
        picture.square(x.toFloat(), yy.toFloat(), 1f, 1, out)
        return IntArray(3) { out[it].toInt() and 255 }
    }
}

class FaceMaskEngineTest {
    private val mesh = File("src/main/assets/facemask/face_mesh.obj").useLines { FaceMesh.parse(it) }
    private val finder = FakeFinder()
    private val engine = FaceMaskEngine(mesh, finder)

    /** Pose points of a head at a picture place, as fractions of the square. */
    private fun body(x: Float, y: Float, scale: Float): FloatArray {
        val vertices = intArrayOf(1, 362, 386, 263, 133, 159, 33, 454, 234, 291, 61)
        val left = (W - H) / 2f
        return FloatArray(33) {
            val p = mesh.positions[vertices[it / 3] * 3 + it % 3] * scale
            when (it % 3) {
                0 -> (x + p - left) / H
                1 -> (y - p) / H
                else -> p / H
            }
        }
    }

    private fun changed(a: TestPicture, b: TestPicture, x: Int, y: Int) = !a.rgb(x, y).contentEquals(b.rgb(x, y))

    @Test
    fun `reads the whole mesh`() {
        assertEquals(468, mesh.vertexCount)
        assertEquals(898 * 3, mesh.triangles.size)
    }

    @Test
    fun `finds back the place, size and turn of a head`() {
        val a = 0.5f
        val turn = floatArrayOf(cos(a), 0f, sin(a), 0f, -1f, 0f, -sin(a), 0f, cos(a))
        val seen = FloatArray(mesh.positions.size)
        for (i in 0 until mesh.vertexCount) for (r in 0..2) {
            var sum = 0f
            for (c in 0..2) sum += turn[r * 3 + c] * mesh.positions[i * 3 + c]
            seen[i * 3 + r] = 7f * sum + floatArrayOf(120f, 300f, 0f)[r]
        }
        val pose = HeadPose.fit(mesh.positions, seen)!!
        assertEquals(7f, pose.scale, 0.01f)
        assertEquals(120f, pose.x, 0.1f)
        assertEquals(300f, pose.y, 0.1f)
        assertArrayEquals(turn, pose.rotation, 0.001f)
    }

    @Test
    fun `no head comes out of points in one place`() {
        assertNull(HeadPose.fit(mesh.positions, FloatArray(mesh.positions.size)))
    }

    @Test
    fun `covers the face and leaves the rest alone, whatever way the camera lies`() {
        finder.bodies = listOf(body(180f, 200f, 5f))
        for (rotation in listOf(0, 90, 180, 270)) {
            engine.reset()
            val before = TestPicture(rotation)
            val after = TestPicture(rotation)
            assertEquals(MaskState.MASKED, engine.process(after.picture, 1000L + rotation))
            for ((x, y) in listOf(180 to 200, 165 to 187, 195 to 187, 180 to 222, 155 to 200, 205 to 200)) {
                assertTrue("rotation $rotation at $x,$y", changed(before, after, x, y))
            }
            for ((x, y) in listOf(180 to 100, 180 to 300, 80 to 200, 280 to 200, 20 to 620)) {
                assertTrue("rotation $rotation at $x,$y", !changed(before, after, x, y))
            }
        }
    }

    @Test
    fun `nothing of the real face shows through`() {
        finder.bodies = listOf(body(180f, 200f, 5f))
        val bright = TestPicture().also { it.y.fill(-21) }
        val dark = TestPicture().also { it.y.fill(16) }
        engine.process(bright.picture, 1000)
        engine.reset()
        engine.process(dark.picture, 1001)
        for (y in 175..235 step 4) for (x in 160..200 step 4) {
            assertArrayEquals("$x,$y", bright.rgb(x, y), dark.rgb(x, y))
        }
    }

    @Test
    fun `two people get two masks`() {
        finder.bodies = listOf(body(90f, 200f, 4f), body(270f, 220f, 4f))
        val before = TestPicture()
        val after = TestPicture()
        assertEquals(MaskState.MASKED, engine.process(after.picture, 1000))
        assertTrue(changed(before, after, 90, 200))
        assertTrue(changed(before, after, 270, 220))
        assertTrue(!changed(before, after, 180, 210))
    }

    @Test
    fun `a face lost for a moment keeps a larger mask, then the picture shows as it is`() {
        finder.bodies = listOf(body(180f, 200f, 5f))
        val seen = TestPicture()
        engine.process(seen.picture, 1000)
        finder.bodies = emptyList()
        val untouched = TestPicture()
        val held = TestPicture()
        assertEquals(MaskState.MASKED, engine.process(held.picture, 3500))
        assertTrue(changed(untouched, held, 180, 200))
        // Beside the first mask, under the larger one.
        assertTrue(!changed(untouched, seen, 180, 256))
        assertTrue(changed(untouched, held, 180, 256))
        // The rest of the picture stays real.
        assertTrue(!changed(untouched, held, 20, 620))
        val lost = TestPicture()
        assertEquals(MaskState.NO_FACE, engine.process(lost.picture, 4000))
        assertArrayEquals(untouched.y, lost.y)
    }

    @Test
    fun `the picture shows as it is when nobody is found`() {
        val picture = TestPicture()
        assertEquals(MaskState.NO_FACE, engine.process(picture.picture, 1000))
        assertArrayEquals(TestPicture().y, picture.y)
        assertArrayEquals(TestPicture().u, picture.u)
    }

    @Test
    fun `a face that comes back is masked at once`() {
        assertEquals(MaskState.NO_FACE, engine.process(TestPicture().picture, 1000))
        finder.bodies = listOf(body(180f, 200f, 5f))
        val back = TestPicture()
        assertEquals(MaskState.MASKED, engine.process(back.picture, 1066))
        assertTrue(changed(TestPicture(), back, 180, 200))
    }

    @Test
    fun `one failed picture is skipped, a lasting failure stops the mask`() {
        val gate = FailureGate(giveUpMs = 2000)
        assertTrue(!gate.failed(1000))
        assertTrue(!gate.failed(2500))
        gate.ok()
        // A new failure counts from its own start.
        assertTrue(!gate.failed(2600))
        assertTrue(!gate.failed(4500))
        assertTrue(gate.failed(4600))
        assertTrue(gate.stopped)
        gate.reset()
        assertTrue(!gate.stopped)
        // A mask that cannot start stops at once.
        assertTrue(gate.failed(5000, forGood = true))
    }

    @Test(expected = IllegalStateException::class)
    fun `a broken finder is reported, so the caller can stand in for the picture`() {
        finder.broken = true
        engine.process(TestPicture().picture, 1000)
    }

    @Test
    fun `black is black`() {
        val picture = TestPicture()
        picture.picture.paintBlack()
        assertArrayEquals(intArrayOf(0, 0, 0), picture.rgb(100, 100))
    }

    @Test
    fun `eyes and mouth follow the seller`() {
        val points = FloatArray(478 * 3)
        fun put(i: Int, x: Float, y: Float) {
            points[i * 3] = x
            points[i * 3 + 1] = y
        }
        put(33, 0f, 0f); put(133, 1f, 0f); put(159, 0.5f, -0.15f); put(145, 0.5f, 0.15f); put(468, 0.5f, 0f)
        put(362, 2f, 0f); put(263, 3f, 0f); put(386, 2.5f, 0f); put(374, 2.5f, 0f); put(473, 2.5f, 0f)
        put(61, 1f, 2f); put(291, 2f, 2f); put(13, 1.5f, 1.9f); put(14, 1.5f, 1.9f)
        val e = FaceMaskEngine.expressionOf(points)
        assertEquals(1f, e.rightEye, 0.01f)
        assertEquals(0f, e.leftEye, 0.01f)
        assertEquals(0f, e.mouth, 0.01f)
        assertEquals(0f, e.gazeX, 0.01f)
    }
}
