package com.nash.skyos.ui.model

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

class YouTubeExternalLinkPolicyTest {
    @Test fun userHttpsLinksIncludingProviderAndAdDestinationsRemainAvailableInBrowser() {
        listOf("https://www.youtube.com/watch?v=AAAAAAAAAAA", "https://ads.example.org/click?ad=1",
            "https://example.org:443/page#section").forEach {
            assertEquals(it, YouTubeExternalLinkPolicy.destination(it, true))
        }
    }
    @Test fun unsolicitedSubframeCredentialAndNonHttpsDestinationsNeverEscape() {
        assertNull(YouTubeExternalLinkPolicy.destination("https://example.org", false))
        assertNull(YouTubeExternalLinkPolicy.destination("https://example.org", true, mainFrame = false))
        listOf(null, "", "https://user:pass@example.org", "https://example.org:444/path", "//example.org",
            "https:///missing-host", "http://example.org", "file:///tmp/file", "javascript:alert(1)",
            "intent://example.org", "https://example.org/\nforged").forEach {
            assertNull(it, YouTubeExternalLinkPolicy.destination(it, true))
        }
    }
}
