package com.nash.skyos.ui.model

import com.nash.skyos.model.catalog.MerchCartAccess
import com.nash.skyos.model.catalog.MerchCartBlocker
import com.nash.skyos.model.catalog.MerchCartSelectionFailure
import com.nash.skyos.model.catalog.MerchCartSelectionPolicy
import com.skydown.shared.model.CartItem
import com.skydown.shared.model.MerchandiseItem
import com.skydown.shared.model.MerchandiseVariant
import java.io.File
import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonNull
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.boolean
import kotlinx.serialization.json.double
import kotlinx.serialization.json.int
import kotlinx.serialization.json.jsonArray
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

/** Actual DTOs and policies; URL parsing is local, never image loading, accounts or payments. */
class MerchProductOptionsFixtureTest {
    @Test fun sharedOptionsRetainOnlyExactChoicesAndOwnColorImages() {
        val fixture = fixture()
        assertEquals(1, fixture.getValue("schemaVersion").jsonPrimitive.int)
        assertEquals(13, fixture.getValue("optionCases").jsonArray.size)
        for (raw in fixture.getValue("optionCases").jsonArray) {
            val test = raw.jsonObject
            val id = test.text("id")
            val item = test.getValue("item").jsonObject.actualItem()
            val size = test.text("size")
            val color = test.text("color")
            val expected = test.getValue("expected").jsonObject
            val colors = MerchProductOptions.colors(item)
            val sizes = MerchProductOptions.sizes(item, color)
            val preview = MerchProductOptions.preview(item, size, color)
            assertEquals("$id/colors", expected.strings("colors"), colors)
            assertEquals("$id/sizes", expected.strings("sizes"), sizes)
            assertEquals("$id/retained-color", expected.text("retainedColor"), MerchProductOptions.retained(color, colors))
            assertEquals("$id/retained-size", expected.text("retainedSize"), MerchProductOptions.retained(size, sizes))
            assertEquals("$id/exact-preview-id", expected.optionalText("previewID"), preview?.id)
            assertEquals("$id/exact-preview-price", expected.optionalDouble("previewPrice"), preview?.price)
            assertEquals("$id/preview-currency", expected.optionalText("previewCurrency"), preview?.currency)
            assertEquals("$id/preview-availability", expected["previewAvailable"]?.takeUnless { it == JsonNull }?.jsonPrimitive?.boolean,
                preview?.availableForSale)
            assertEquals("$id/same-color-images", expected.strings("colorImages"), MerchProductOptions.colorImages(item, size, color))
            assertEquals("$id/generic-images", expected.strings("genericImages"), MerchProductOptions.genericImages(item))
        }
    }

    @Test fun sharedPurchaseSourceAllowsOnlyNonpurchaseMetadataRefreshes() {
        val cases = fixture().getValue("purchaseCases").jsonArray
        assertEquals(17, cases.size)
        for (raw in cases) {
            val test = raw.jsonObject
            assertEquals(test.text("id"), test.getValue("expected").jsonPrimitive.boolean,
                MerchProductOptions.samePurchaseSource(test.getValue("shown").jsonObject.actualItem(),
                    test.getValue("current").jsonObject.actualItem()))
        }
    }

    @Test fun sharedCartPriceCurrencyAndOverflowChangesNeverMutateTheOriginalCart() {
        val cases = fixture().getValue("cartCases").jsonArray
        assertEquals(9, cases.size)
        val access = MerchCartAccess(isStoreOpen = true, isLoggedIn = true)
        for (raw in cases) {
            val test = raw.jsonObject
            val id = test.text("id")
            val old = test.getValue("oldItem").jsonObject.actualItem()
            val current = test.getValue("currentItem").jsonObject.actualItem()
            val quantity = test.getValue("quantity").jsonPrimitive.int
            val addQuantity = test.getValue("addQuantity").jsonPrimitive.int
            val line = CartItem(old, test.text("size"), test.text("color"), quantity,
                unitPrice = test.optionalDouble("oldUnitPrice"), catalogVariantId = old.variants.firstOrNull()?.id)
            val initiallyEmpty = test["initiallyEmpty"]?.jsonPrimitive?.boolean == true
            val original = if (initiallyEmpty) emptyList() else listOf(line)
            val result = MerchCartSelectionPolicy.addSelection(original, current, test.text("size"), test.text("color"), addQuantity, access)
            when (test.text("expected")) {
                "priceChanged" -> assertEquals("$id/typed-blocker", MerchCartBlocker.PRICE_CHANGED,
                    (result.exceptionOrNull() as MerchCartSelectionFailure).blocker)
                "blocked" -> assertTrue("$id/nonfinite-total-blocked", result.isFailure)
                "added" -> {
                    val added = result.getOrThrow().single()
                    assertEquals("$id/finite-single-quantity", addQuantity, added.quantity)
                    assertEquals("$id/no-silent-price-scaling", current.variants.first().price, added.unitPrice)
                }
                "merged" -> {
                    val merged = result.getOrThrow().single()
                    assertEquals("$id/merged-quantity", quantity + addQuantity, merged.quantity)
                    assertEquals("$id/no-silent-reprice", line.unitPrice, merged.unitPrice)
                    assertEquals("$id/original-variant", line.catalogVariantId, merged.catalogVariantId)
                }
                else -> error("Unknown shared cart expectation")
            }
            if (initiallyEmpty) assertTrue("$id/empty-input-unchanged", original.isEmpty()) else {
                assertEquals("$id/input-quantity", quantity, original.single().quantity)
                assertEquals("$id/input-price", test.optionalDouble("oldUnitPrice"), original.single().unitPrice)
                assertEquals("$id/input-product", old, original.single().item)
            }
        }
    }

    private fun fixture(): JsonObject {
        val path = "scripts/tests/fixtures/merch-product-options.json"
        val file = listOf(File(path), File("../$path")).firstOrNull(File::isFile) ?: error("Shared fixture missing")
        return Json.parseToJsonElement(file.readText()).jsonObject
    }
}

private fun JsonObject.actualItem(): MerchandiseItem = MerchandiseItem(
    id = optionalText("id"), name = text("name"), price = getValue("price").jsonPrimitive.double,
    description = text("description"), imageUrls = strings("imageURLs"), available = getValue("available").jsonPrimitive.boolean,
    currency = text("currency"), availableForSale = getValue("availableForSale").jsonPrimitive.boolean,
    isArchived = getValue("isArchived").jsonPrimitive.boolean, isVisibleInApp = getValue("isVisibleInApp").jsonPrimitive.boolean,
    customImageOverride = text("customImageOverride"), customBadge = optionalText("customBadge").orEmpty(),
    categoryId = optionalText("categoryId").orEmpty(), featured = this["featured"]?.jsonPrimitive?.boolean ?: false,
    sortOrder = this["sortOrder"]?.jsonPrimitive?.int ?: 0,
    variants = getValue("variants").jsonArray.map { raw -> raw.jsonObject.let { variant ->
        MerchandiseVariant(id = variant.text("id"), size = variant.optionalText("size"), color = variant.optionalText("color"),
            price = variant.getValue("price").jsonPrimitive.double, currency = variant.text("currency"),
            availableForSale = variant.getValue("availableForSale").jsonPrimitive.boolean, imageURLs = variant.strings("imageURLs"))
    } },
)
private fun JsonObject.text(key: String): String = getValue(key).jsonPrimitive.content
private fun JsonObject.optionalText(key: String): String? = this[key]?.takeUnless { it == JsonNull }?.jsonPrimitive?.content
private fun JsonObject.optionalDouble(key: String): Double? = this[key]?.takeUnless { it == JsonNull }?.jsonPrimitive?.double
private fun JsonObject.strings(key: String): List<String> = getValue(key).jsonArray.map { it.jsonPrimitive.content }
