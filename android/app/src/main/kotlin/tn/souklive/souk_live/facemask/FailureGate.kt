package tn.souklive.souk_live.facemask

/**
 * Decides when the face mask gives up. One picture that fails is skipped
 * and the mask carries on; it stops only when it keeps failing for
 * [giveUpMs], or at once when it cannot start at all.
 *
 * Not thread-safe: call it from the capture thread only.
 */
class FailureGate(private val giveUpMs: Long = GIVE_UP_MS) {
    private var failingSinceMs = -1L

    /** True once the mask has given up, until [reset]. */
    var stopped = false
        private set

    /** A picture was masked: any earlier failure is over. */
    fun ok() {
        failingSinceMs = -1L
    }

    /**
     * A picture could not be masked at [nowMs]. Returns true when this
     * failure means giving up; [forGood] gives up at once.
     */
    fun failed(nowMs: Long, forGood: Boolean = false): Boolean {
        if (failingSinceMs < 0) failingSinceMs = nowMs
        if (forGood || nowMs - failingSinceMs >= giveUpMs) stopped = true
        return stopped
    }

    /** Try again: a new camera, or the mask turned on again. */
    fun reset() {
        failingSinceMs = -1L
        stopped = false
    }

    companion object {
        const val GIVE_UP_MS = 2000L
    }
}
