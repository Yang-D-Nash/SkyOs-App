package com.nash.skyos.catalog

import com.nash.skyos.model.MembershipFlowPolicy
import com.nash.skyos.model.MembershipOperationGate
import com.nash.skyos.model.MembershipPurchaseIntent
import com.nash.skyos.model.catalog.CatalogCreateReceipt
import java.io.File
import kotlinx.serialization.json.Json
import kotlinx.serialization.json.boolean
import kotlinx.serialization.json.double
import kotlinx.serialization.json.jsonArray
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class MembershipFlowsTest {
    @Test fun onlyExactFreshServerAdmissionCanLaunch() {
        val intent = MembershipPurchaseIntent("A", "nonce", "play_store", "studio", "yearly", "studio.year")
        val response = intent.payload + ("launchAllowed" to true)
        assertTrue(intent.accepts(response))
        intent.payload.keys.forEach { key ->
            assertFalse(intent.accepts(response + (key to "other")))
            assertFalse(intent.accepts(response - key))
        }
        assertFalse(intent.accepts(response + ("launchAllowed" to false)))
        assertFalse(intent.accepts(response - "launchAllowed"))
        assertFalse(intent.accepts(response + ("launchAllowed" to 1)))
        assertFalse(intent.accepts(response + ("launchAllowed" to "true")))
        val unicode = intent.copy(accountID = "é")
        assertFalse(unicode.accepts(unicode.payload + mapOf("accountID" to "e\u0301", "launchAllowed" to true)))
    }
    @Test fun sharedStatusAndMappingVectors() {
        val fixture = sequenceOf(File("scripts/tests/fixtures/membership-flow-policy.json"), File("../scripts/tests/fixtures/membership-flow-policy.json")).first(File::exists)
        val root = Json.parseToJsonElement(fixture.readText()).jsonObject
        root.getValue("statuses").jsonArray.forEach { value ->
            val row = value.jsonObject; val status = row.getValue("value").jsonPrimitive.content
            val active = row.getValue("active").jsonPrimitive.boolean
            assertEquals(active, MembershipFlowPolicy.isActive(status))
            if (!active) assertFalse(MembershipFlowPolicy.purchaseMessage(status, "studio").contains("wurde serverseitig bestätigt"))
        }
        root.getValue("mapping").jsonArray.forEach { value ->
            val row = value.jsonObject
            assertEquals(row.getValue("sell").jsonPrimitive.boolean, MembershipFlowPolicy.canSell(row.getValue("enabled").jsonPrimitive.boolean,
                row.getValue("ids").jsonArray.map { it.jsonPrimitive.content }))
        }
        assertTrue(MembershipFlowPolicy.hasMapping(listOf("creator", "studio")))
        for (role in listOf("user", "subadmin", "admin", "owner", "unknown", null)) assertEquals(role in listOf("user", "subadmin"), MembershipFlowPolicy.mayPurchase(role))
    }
    @Test fun onlyAnExactUnambiguousRecurringPeriodCanBeChosen() {
        val monthly = MembershipFlowPolicy.Offer("monthly", "P1M", "9,99 €")
        val yearly = MembershipFlowPolicy.Offer("yearly", "P1Y", "99,99 €")
        assertEquals(monthly, MembershipFlowPolicy.offer(listOf(monthly, yearly), false))
        assertEquals(yearly, MembershipFlowPolicy.offer(listOf(monthly, yearly), true))
        assertNull(MembershipFlowPolicy.offer(listOf(monthly), true))
        assertNull(MembershipFlowPolicy.offer(listOf(yearly), false))
        assertNull(MembershipFlowPolicy.offer(listOf(monthly, monthly.copy(token = "other")), false))
        assertNull(MembershipFlowPolicy.offer(listOf(monthly.copy(displayPrice = "")), false))
    }
    @Test fun receiptCannotFallBackToAnotherProductOrAnAmbiguousToken() {
        val receipt = MembershipFlowPolicy.Receipt("creator", "token", "order")
        assertEquals(receipt, MembershipFlowPolicy.matchingReceipt("creator", listOf(receipt)))
        assertNull(MembershipFlowPolicy.matchingReceipt("studio", listOf(receipt)))
        assertNull(MembershipFlowPolicy.matchingReceipt(null, listOf(receipt)))
        assertNull(MembershipFlowPolicy.matchingReceipt("creator", listOf(receipt, receipt.copy(purchaseToken = "other"))))
        assertNull(MembershipFlowPolicy.matchingReceipt("creator", listOf(receipt.copy(purchaseToken = ""))))
        assertTrue(MembershipFlowPolicy.matchingReceipt("creator", listOf(receipt.copy(pending = true)))!!.pending)
        assertEquals(receipt.copy(accountID = "account-a"), MembershipFlowPolicy.matchingReceipt("creator", listOf(receipt.copy(accountID = "account-a")), "account-a"))
        assertNull(MembershipFlowPolicy.matchingReceipt("creator", listOf(receipt.copy(accountID = "account-a")), "account-b"))
        assertNull(MembershipFlowPolicy.matchingReceipt("creator", listOf(receipt), "account-b"))
        assertEquals(64, MembershipFlowPolicy.accountID("account-a").length)
        assertNotEquals(MembershipFlowPolicy.accountID("account-a"), MembershipFlowPolicy.accountID("account-b"))
    }
    @Test fun synchronousAdmissionAndLateCompletionAreContextBound() {
        val gate = MembershipOperationGate(); val old = gate.begin("A:1:config1", "old")!!
        assertNull(gate.begin("A:1:config1", "double"))
        for (context in listOf("B:2:config1", "A:3:config1", "A:1:config2")) assertFalse(gate.accepts(old, context))
        gate.invalidate(); val next = gate.begin("A:3:config1", "new")!!
        assertFalse(gate.end(old)); assertEquals(next, gate.active); assertTrue(gate.end(next))
        val unicode = gate.begin("é:1", "unicode")!!; assertFalse(gate.accepts(unicode, "e\u0301:1"))
    }
    @Test fun restoreAndPurchaseMessagesNeverInventAnActivation() {
        assertTrue(MembershipFlowPolicy.restoreMessage(emptyList()).contains("Keine passenden"))
        assertTrue(MembershipFlowPolicy.restoreMessage(listOf(" pending ")).contains("wartet"))
        assertTrue(MembershipFlowPolicy.purchaseMessage("active", "studio").startsWith("Studio"))
        assertFalse(MembershipFlowPolicy.purchaseMessage("active", null).contains("Creator"))
    }
    @Test fun newPieceClosesOnlyForAnExplicitMatchingReceipt() {
        assertTrue(CatalogCreateReceipt.mayClose("draft-a", "draft-a", true))
        assertFalse(CatalogCreateReceipt.mayClose("draft-a", "draft-a", false))
        assertFalse(CatalogCreateReceipt.mayClose("draft-a", "draft-b", true))
        assertFalse(CatalogCreateReceipt.mayClose("", "", true))
    }
}
