package com.nash.skyos.ui.model

import java.util.concurrent.CountDownLatch
import java.util.concurrent.atomic.AtomicInteger
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Assert.assertEquals
import org.junit.Test

class WebViewRetirementTest {
    @Test fun repeatedReleaseCanOnlyCleanTheExactViewOnce() {
        val retirement = WebViewRetirement(); val old = Any(); val replacement = Any()
        assertFalse(retirement.isRetired(old)); assertTrue(retirement.retire(old))
        assertTrue(retirement.isRetired(old)); assertFalse(retirement.retire(old))
        assertFalse(retirement.isRetired(replacement)); assertTrue(retirement.retire(replacement))
    }
    @Test fun equalObjectsCannotRetireOneAnother() {
        data class ViewToken(val value: Int)
        val first = ViewToken(1); val second = ViewToken(1); val retirement = WebViewRetirement()
        assertTrue(retirement.retire(first)); assertFalse(retirement.isRetired(second)); assertTrue(retirement.retire(second))
    }
    @Test fun concurrentDuplicateRetirementsAdmitOnlyOneCleanup() {
        val retirement = WebViewRetirement(); val view = Any(); val start = CountDownLatch(1); val count = AtomicInteger()
        val threads = List(8) { Thread { start.await(); if (retirement.retire(view)) count.incrementAndGet() }.apply { start() } }
        start.countDown(); threads.forEach { it.join(5000); assertFalse(it.isAlive) }
        assertEquals(1, count.get())
    }
}
