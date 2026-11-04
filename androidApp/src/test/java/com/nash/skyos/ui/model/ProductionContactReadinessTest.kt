package com.nash.skyos.ui.model

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class ProductionContactReadinessTest {
    @Test fun missingInputsExplainTheNextStepInOrder() {
        assertEquals(ProductionContactReadiness.Name, ProductionContactReadiness.evaluate(" \n", "", false))
        assertEquals(ProductionContactReadiness.Email, ProductionContactReadiness.evaluate("Name", "", false))
        assertEquals(ProductionContactReadiness.Consent, ProductionContactReadiness.evaluate("Name", "a@b.c", false))
        assertEquals(ProductionContactReadiness.Ready, ProductionContactReadiness.evaluate("Name", "a@b.c", true))
    }
    @Test fun ordinaryAddressesAndOuterWhitespaceAreAccepted() {
        for (email in listOf("a@b.c", "artist+studio@example.test", " name@example.test \n", "名字@例子.测试")) {
            assertTrue(email, ProductionContactReadiness.isEmailValid(email))
        }
    }
    @Test fun malformedOrInternalWhitespaceAddressesNeverBecomeReady() {
        for (email in listOf("", "name", "@example.test", "name@", "name@@example.test", "name@example", "name@domain.",
            "name@.test", "na me@example.test", "name@exa\nmple.test", "name@exa\u00a0mple.test")) {
            assertFalse(email, ProductionContactReadiness.isEmailValid(email))
            assertEquals(ProductionContactReadiness.Email, ProductionContactReadiness.evaluate("Name", email, true))
        }
    }
    @Test fun correctingOrRemovingInputIsImmediatelyReflected() {
        assertEquals(ProductionContactReadiness.Email, ProductionContactReadiness.evaluate("Name", "a@@b.c", true))
        assertEquals(ProductionContactReadiness.Ready, ProductionContactReadiness.evaluate("Name", "a@b.c", true))
        assertEquals(ProductionContactReadiness.Name, ProductionContactReadiness.evaluate("", "a@b.c", true))
        assertEquals(ProductionContactReadiness.Consent, ProductionContactReadiness.evaluate("Name", "a@b.c", false))
    }
    @Test fun explicitWhitespaceMatchesTheServerRatherThanJavaUnicodeClasses() {
        val serverWhitespace = listOf(9, 10, 11, 12, 13, 32, 160, 5760) + (8192..8202) + listOf(8232, 8233, 8239, 8287, 12288, 65279)
        for (code in serverWhitespace) {
            val space = code.toChar()
            assertFalse("internal U+$code", ProductionContactReadiness.isEmailValid("na${space}me@example.test"))
            assertTrue("outer U+$code", ProductionContactReadiness.isEmailValid("${space}name@example.test${space}"))
        }
        assertTrue(ProductionContactReadiness.isEmailValid("na\u0085me@example.test"))
        assertTrue(ProductionContactReadiness.isEmailValid("na\u180eme@example.test"))
    }
}
