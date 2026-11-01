package com.nash.skyos.catalog

import com.nash.skyos.data.MerchPriceEditorRepository
import com.nash.skyos.model.catalog.MerchCategoryInput
import com.nash.skyos.model.catalog.MerchPriceAmount
import com.nash.skyos.model.catalog.MerchPriceDocuments
import com.nash.skyos.model.catalog.MerchPriceGateway
import com.nash.skyos.model.catalog.MerchPriceWrites
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.async
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.yield
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertThrows
import org.junit.Assert.assertTrue
import org.junit.Test
import java.io.IOException

class MerchPriceEditorTest {
    private fun documents(visible: Boolean = true): MerchPriceDocuments = MerchPriceDocuments(
        mapOf("name" to "Piece", "currency" to "EUR", "price" to 39.9, "isVisibleInApp" to visible,
            "availableForSale" to visible, "available" to visible, "stockQuantity" to 8L,
            "fulfillmentProvider" to "manual", "categoryId" to "main", "futurePublic" to "keep",
            "variants" to listOf(mapOf("id" to "v1", "title" to "Black / M", "sku" to "MAIN-B-M",
                "color" to "Black", "size" to "M", "price" to 39.9, "currency" to "EUR", "availableForSale" to visible))),
        mapOf("unitCost" to 12.0, "minimumProfitAmount" to 5.0, "costCurrency" to "EUR", "variantCosts" to mapOf("v1" to 11.0),
            "pricingPlan" to mapOf("private" to "keep"), "futurePrivate" to "keep"), mapOf("isVisibleInApp" to true))

    private class Gateway(var documents: MerchPriceDocuments) : MerchPriceGateway {
        var enabled = true
        override val active get() = enabled
        val listeners = mutableListOf<() -> Unit>()
        var commits = 0
        var loseReply = false
        var waitForLoad: CompletableDeferred<Unit>? = null
        private val lock = Mutex()
        override fun observeInvalidation(onInvalidated: () -> Unit): AutoCloseable {
            listeners.add(onInvalidated)
            return AutoCloseable { listeners.remove(onInvalidated) }
        }
        fun invalidate() { enabled = false; listeners.toList().forEach { it() } }
        override suspend fun load(id: String): MerchPriceDocuments { waitForLoad?.await(); return documents }
        override suspend fun commit(id: String, categoryId: String?, transform: (MerchPriceDocuments) -> MerchPriceWrites) = lock.withLock {
            val mutation = transform(documents)
            val publicData = documents.product.orEmpty().toMutableMap().apply {
                mutation.publicDeletes.forEach { remove(it) }; putAll(mutation.publicValues); put("updatedAt", commits + 1)
            }
            val privateData = documents.costs.orEmpty().toMutableMap().apply {
                mutation.privateDeletes.forEach { remove(it) }; putAll(mutation.privateValues); put("updatedAt", commits + 1)
            }
            documents = documents.copy(product = publicData, costs = privateData)
            commits++
            if (loseReply) throw IOException("Reply lost after commit")
        }
    }
    @Test fun commaAndDotHaveExactCentSemantics() {
        assertEquals(1999L, MerchPriceAmount.minor("19,99")); assertEquals(1999L, MerchPriceAmount.minor("19.99"))
        assertEquals("19,99", MerchPriceAmount.text(19.99)); assertEquals(0L, MerchPriceAmount.minor("0"))
    }
    @Test fun blankIsUnknownNotZero() { assertNull(MerchPriceAmount.minor("", true)); assertEquals(0L, MerchPriceAmount.minor("0", true)) }
    @Test fun rejectAmbiguousNonfiniteAndSubcentAmounts() {
        listOf("1.000,50", "1,000.50", "1e2", "NaN", "Infinity", "-1", "1,001", "", "1 00").forEach {
            assertThrows(IllegalArgumentException::class.java) { MerchPriceAmount.minor(it) }
        }
    }
    @Test fun amountsAreBounded() {
        assertEquals(100_000_000L, MerchPriceAmount.minor("1000000,00"))
        assertThrows(IllegalArgumentException::class.java) { MerchPriceAmount.minor("1000000,01") }
    }
    @Test fun currencyDoesNotSilentlyAssumeTwoDecimals() {
        assertEquals("EUR", MerchPriceAmount.currency("eur"))
        assertThrows(IllegalArgumentException::class.java) { MerchPriceAmount.currency("JPY") }
    }
    @Test fun categorySlugsNormalizeAndHaveSafeFallback() {
        assertEquals("horen-main", MerchCategoryInput.slug(" Hören & Main ", "unused", "id"))
        assertEquals("main", MerchCategoryInput.slug("", "Main", "id"))
        assertEquals("id", MerchCategoryInput.slug("", "漢字", "id"))
    }
    @Test fun publicLegacyCostsAreNotAnInputFallback() = runBlocking<Unit> {
        val docs = documents().let { it.copy(product = it.product!! + ("unitCost" to 999.0)) }
        val window = MerchPriceEditorRepository(Gateway(docs)).load("piece")
        assertEquals("12,00", window.draft.unitCost)
    }
    @Test fun missingPrivateCurrencyFailsClosed() = runBlocking<Unit> {
        val docs = documents().let { it.copy(costs = it.costs!! - "costCurrency") }
        assertThrows(IllegalStateException::class.java) { runBlocking { MerchPriceEditorRepository(Gateway(docs)).load("piece") } }
    }
    @Test fun atomicSavePreservesUnrelatedDataAndSalesFlags() = runBlocking<Unit> {
        val gateway = Gateway(documents()); val repo = MerchPriceEditorRepository(gateway); val window = repo.load("piece")
        repo.save(window, window.draft.copy(gross = "44,90", unitCost = "13,20"))
        assertEquals(44.9, gateway.documents.product!!["price"]); assertEquals(13.2, gateway.documents.costs!!["unitCost"])
        listOf("available", "availableForSale", "stockQuantity", "futurePublic").forEach { assertEquals(documents().product!![it], gateway.documents.product!![it]) }
        assertEquals("keep", gateway.documents.costs!!["futurePrivate"])
        assertEquals(documents().costs!!["pricingPlan"], gateway.documents.costs!!["pricingPlan"])
        assertFalse(gateway.documents.product!!.containsKey("unitCost"))
    }
    @Test fun explicitZeroCostRemainsKnown() = runBlocking<Unit> {
        val gateway = Gateway(documents()); val repo = MerchPriceEditorRepository(gateway); val window = repo.load("piece")
        repo.save(window, window.draft.copy(unitCost = "0")); assertEquals(0.0, gateway.documents.costs!!["unitCost"])
    }
    @Test fun clearingCostsRemovesNestedVariantCostToo() = runBlocking<Unit> {
        val gateway = Gateway(documents(false)); val repo = MerchPriceEditorRepository(gateway); val window = repo.load("piece")
        repo.save(window, window.draft.copy(unitCost = "", minimumContribution = "", variants = window.draft.variants.map { it.copy(cost = "") }))
        assertFalse(gateway.documents.costs!!.containsKey("unitCost")); assertFalse(gateway.documents.costs!!.containsKey("minimumProfitAmount"))
        assertEquals(emptyMap<String, Any>(), gateway.documents.costs!!["variantCosts"])
    }
    @Test fun publishedPieceCannotLoseKnownCostOrPositiveBasePrice() = runBlocking<Unit> {
        val gateway = Gateway(documents()); val repo = MerchPriceEditorRepository(gateway); val window = repo.load("piece")
        for (draft in listOf(window.draft.copy(unitCost = ""), window.draft.copy(gross = "0"))) {
            assertThrows(IllegalArgumentException::class.java) { runBlocking { repo.save(window, draft) } }
        }
        assertEquals(0, gateway.commits)
    }
    @Test fun activeVariantCannotBecomeFree() = runBlocking<Unit> {
        val gateway = Gateway(documents()); val repo = MerchPriceEditorRepository(gateway); val window = repo.load("piece")
        assertThrows(IllegalArgumentException::class.java) { runBlocking { repo.save(window, window.draft.copy(variants = window.draft.variants.map { it.copy(gross = "0") })) } }
        assertEquals(0, gateway.commits)
    }
    @Test fun concurrentPrivateChangeRejectsEntireSave() = runBlocking<Unit> {
        val gateway = Gateway(documents()); val repo = MerchPriceEditorRepository(gateway); val window = repo.load("piece")
        gateway.documents = gateway.documents.copy(costs = gateway.documents.costs!! + ("unitCost" to 99.0))
        assertThrows(IllegalStateException::class.java) { runBlocking { repo.save(window, window.draft.copy(gross = "42")) } }
        assertEquals(39.9, gateway.documents.product!!["price"]); assertEquals(0, gateway.commits)
    }
    @Test fun concurrentStockChangeAlsoRejects() = runBlocking<Unit> {
        val gateway = Gateway(documents()); val repo = MerchPriceEditorRepository(gateway); val window = repo.load("piece")
        gateway.documents = gateway.documents.copy(product = gateway.documents.product!! + ("stockQuantity" to 7L))
        assertThrows(IllegalStateException::class.java) { runBlocking { repo.save(window, window.draft.copy(gross = "42")) } }
        assertEquals(0, gateway.commits)
    }
    @Test fun missingOrHiddenCategoryRejectsPublishedPiece() = runBlocking<Unit> {
        for (category in listOf(null, mapOf("isVisibleInApp" to false))) {
            val gateway = Gateway(documents().copy(category = category)); val repo = MerchPriceEditorRepository(gateway); val window = repo.load("piece")
            assertThrows(IllegalStateException::class.java) { runBlocking { repo.save(window, window.draft.copy(gross = "42")) } }
            assertEquals(0, gateway.commits)
        }
    }
    @Test fun accountInvalidationRejectsSaveAndClearsWindow() = runBlocking<Unit> {
        val gateway = Gateway(documents()); val repo = MerchPriceEditorRepository(gateway)
        var invalidated = false; val observation = repo.observeInvalidation { invalidated = true }
        val window = repo.load("piece"); gateway.invalidate(); assertTrue(invalidated)
        assertThrows(IllegalStateException::class.java) { runBlocking { repo.save(window, window.draft.copy(gross = "42")) } }
        observation.close(); assertEquals(0, gateway.commits)
    }
    @Test fun staleLoadCannotReturnAfterAccountSwitch() = runBlocking<Unit> {
        val gateway = Gateway(documents()); gateway.waitForLoad = CompletableDeferred()
        val repo = MerchPriceEditorRepository(gateway)
        val load = async { runCatching { repo.load("piece") } }
        yield()
        gateway.invalidate(); gateway.waitForLoad!!.complete(Unit)
        assertTrue(load.await().isFailure)
    }
    @Test fun rowIdentityOrCurrencyCannotBeForged() = runBlocking<Unit> {
        val gateway = Gateway(documents()); val repo = MerchPriceEditorRepository(gateway); val window = repo.load("piece")
        for (rows in listOf(emptyList(), window.draft.variants.map { it.copy(id = "other") }, window.draft.variants.map { it.copy(currency = "USD") })) {
            assertThrows(IllegalArgumentException::class.java) { runBlocking { repo.save(window, window.draft.copy(variants = rows)) } }
        }
    }
    @Test fun confirmedWindowCannotBeReused() = runBlocking<Unit> {
        val gateway = Gateway(documents()); val repo = MerchPriceEditorRepository(gateway); val window = repo.load("piece")
        repo.save(window, window.draft.copy(gross = "42"))
        assertThrows(IllegalStateException::class.java) { runBlocking { repo.save(window, window.draft.copy(gross = "43")) } }
    }
    @Test fun twoEditorsCannotOverwriteEachOther() = runBlocking<Unit> {
        val gateway = Gateway(documents()); val first = MerchPriceEditorRepository(gateway); val second = MerchPriceEditorRepository(gateway)
        val a = first.load("piece"); val b = second.load("piece")
        val results = listOf(async { runCatching { first.save(a, a.draft.copy(gross = "42")) } }, async { runCatching { second.save(b, b.draft.copy(gross = "43")) } }).map { it.await() }
        assertEquals(1, results.count { it.isSuccess }); assertEquals(1, gateway.commits)
    }
    @Test fun lostReplyDoesNotAuthorizeBlindRepeatedWrite() = runBlocking<Unit> {
        val gateway = Gateway(documents()); val repo = MerchPriceEditorRepository(gateway); val window = repo.load("piece"); gateway.loseReply = true
        assertThrows(IOException::class.java) { runBlocking { repo.save(window, window.draft.copy(gross = "42")) } }
        gateway.loseReply = false
        assertThrows(IllegalStateException::class.java) { runBlocking { repo.save(window, window.draft.copy(gross = "42")) } }
        assertEquals(1, gateway.commits)
    }
    @Test fun legacyPrivateFieldsAreBackedUpOnlyInPrivateDocument() = runBlocking<Unit> {
        val docs = documents().let { it.copy(product = it.product!! + ("unitCost" to 100.0)) }
        val gateway = Gateway(docs); val repo = MerchPriceEditorRepository(gateway); val window = repo.load("piece")
        repo.save(window, window.draft.copy(gross = "42"))
        assertFalse(gateway.documents.product!!.containsKey("unitCost"))
        assertTrue(gateway.documents.costs!!.containsKey("legacyPublicCostBackup"))
    }
}
