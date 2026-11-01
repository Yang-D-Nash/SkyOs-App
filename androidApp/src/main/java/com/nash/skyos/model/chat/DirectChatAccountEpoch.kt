package com.nash.skyos.model.chat

/** Returning to the same UID does not revive an operation from an older auth lifecycle. */
class DirectChatAccountEpoch(initialUid: String?) {
    private var uid = initialUid
    private var epoch = 0L
    @Synchronized fun observe(nextUid: String?) {
        if (uid != nextUid) { uid = nextUid; epoch += 1 }
    }
    @Synchronized fun capture(expectedUid: String): Long? = if (uid == expectedUid) epoch else null
    @Synchronized fun accepts(expectedUid: String, captured: Long): Boolean = uid == expectedUid && epoch == captured
}
