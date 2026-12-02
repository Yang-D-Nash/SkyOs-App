package com.nash.skyos.data

import android.app.Activity
import android.content.Context
import com.android.billingclient.api.BillingClient
import com.android.billingclient.api.BillingClientStateListener
import com.android.billingclient.api.BillingFlowParams
import com.android.billingclient.api.BillingResult
import com.android.billingclient.api.PendingPurchasesParams
import com.android.billingclient.api.ProductDetails
import com.android.billingclient.api.Purchase
import com.android.billingclient.api.PurchasesResponseListener
import com.android.billingclient.api.QueryProductDetailsParams
import com.android.billingclient.api.QueryPurchasesParams
import com.nash.skyos.R
import kotlinx.coroutines.CancellableContinuation
import kotlinx.coroutines.suspendCancellableCoroutine
import kotlinx.coroutines.withTimeout
import kotlinx.coroutines.flow.MutableSharedFlow
import kotlinx.coroutines.flow.asSharedFlow
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import kotlin.coroutines.resume
import kotlin.coroutines.resumeWithException

typealias NativeSubscriptionPurchase = com.nash.skyos.model.MembershipFlowPolicy.Receipt

class AiNativeBillingManager(
    context: Context,
) {
    val packageName: String = context.packageName
    val hasOpenPurchaseFlow: Boolean get() = pendingPurchaseContinuation?.isActive == true
    private val connectionMutex = Mutex()
    private val changes = MutableSharedFlow<Unit>(extraBufferCapacity = 1)
    val purchaseChanges = changes.asSharedFlow()
    private var pendingPurchaseContinuation: CancellableContinuation<NativeSubscriptionPurchase?>? = null
    private var pendingPurchaseProductId: String? = null
    private var pendingPurchaseAccountId: String? = null
    private val billingClient: BillingClient = BillingClient.newBuilder(context)
        .enablePendingPurchases(
            PendingPurchasesParams.newBuilder()
                .enableOneTimeProducts()
                .build(),
        )
        .setListener { result, purchases ->
            handlePurchaseUpdate(result, purchases.orEmpty())
        }
        .build()

    suspend fun queryMembershipProducts(config: AiMembershipRuntimeConfig): List<MembershipProduct> {
        if (!config.canSell) return emptyList()
        ensureConnected()
        val proMonthly = config.androidProMonthlySku
        val proYearly = config.androidProYearlySku
        val creatorMonthly = config.androidCreatorMonthlySku
        val creatorYearly = config.androidCreatorYearlySku
        val products = queryProducts(listOf(proMonthly, proYearly, creatorMonthly, creatorYearly))
        return listOf(
            MembershipProduct(
                planLabel = "Creator",
                monthly = products.firstOrNull { it.productId == proMonthly },
                yearly = products.firstOrNull { it.productId == proYearly },
            ),
            MembershipProduct(
                planLabel = "Studio",
                monthly = products.firstOrNull { it.productId == creatorMonthly },
                yearly = products.firstOrNull { it.productId == creatorYearly },
            ),
        )
    }

    suspend fun launchSubscriptionPurchase(activity: Activity, product: ProductDetails, annual: Boolean, accountID: String): NativeSubscriptionPurchase? {
        require(accountID.matches(Regex("[0-9a-f]{64}"))) { "Kontozuordnung fehlt." }
        ensureConnected()
        val offerToken = product.membershipOffer(annual)?.token
            ?: error("Die gewählte Laufzeit ist nicht eindeutig verfügbar. Preise erneut laden.")
        val billingParams = BillingFlowParams.newBuilder()
            .setObfuscatedAccountId(accountID)
            .setProductDetailsParamsList(
                listOf(
                    BillingFlowParams.ProductDetailsParams.newBuilder()
                        .setProductDetails(product)
                        .setOfferToken(offerToken)
                        .build(),
                ),
            )
            .build()
        return withTimeout(120_000L) {
            suspendCancellableCoroutine { continuation ->
                if (pendingPurchaseContinuation != null) {
                    continuation.resumeWithException(
                        IllegalStateException(AppTextResolver.string(R.string.billing_error_flow_already_running)),
                    )
                    return@suspendCancellableCoroutine
                }

                pendingPurchaseContinuation = continuation
                pendingPurchaseProductId = product.productId
                pendingPurchaseAccountId = accountID
                continuation.invokeOnCancellation {
                    if (pendingPurchaseContinuation === continuation) {
                        pendingPurchaseContinuation = null
                        pendingPurchaseProductId = null
                        pendingPurchaseAccountId = null
                    }
                }

                val result = billingClient.launchBillingFlow(activity, billingParams)
                if (result.responseCode != BillingClient.BillingResponseCode.OK) {
                    pendingPurchaseContinuation = null
                    pendingPurchaseProductId = null
                    pendingPurchaseAccountId = null
                    when (result.responseCode) {
                        BillingClient.BillingResponseCode.USER_CANCELED -> continuation.resume(null)
                        else -> continuation.resumeWithException(
                            IllegalStateException(result.debugMessage.ifBlank { "Billing Flow konnte nicht gestartet werden." }),
                        )
                    }
                }
            }
        }
    }

    suspend fun queryOwnedSubscriptions(): List<NativeSubscriptionPurchase> {
        ensureConnected()
        val purchases = suspendCancellableCoroutine<List<Purchase>> { continuation ->
            billingClient.queryPurchasesAsync(
                QueryPurchasesParams.newBuilder().setProductType(BillingClient.ProductType.SUBS).build(),
                PurchasesResponseListener { result: BillingResult, list: MutableList<Purchase> ->
                    if (!continuation.isActive) return@PurchasesResponseListener
                    if (result.responseCode != BillingClient.BillingResponseCode.OK) {
                        continuation.resumeWithException(
                            IllegalStateException(result.debugMessage.ifBlank { "Kaeufe konnten nicht geladen werden." }),
                        )
                        return@PurchasesResponseListener
                    }
                    continuation.resume(list.toList())
                },
            )
        }
        return purchases.flatMap { purchase ->
            purchase.products.map { productId ->
                NativeSubscriptionPurchase(
                    productId = productId,
                    purchaseToken = if (purchase.purchaseState in listOf(Purchase.PurchaseState.PURCHASED, Purchase.PurchaseState.PENDING)) purchase.purchaseToken else "",
                    orderId = purchase.orderId,
                    pending = purchase.purchaseState == Purchase.PurchaseState.PENDING,
                    accountID = purchase.accountIdentifiers?.obfuscatedAccountId,
                )
            }
        }
    }

    private suspend fun queryProducts(productIds: List<String>): List<ProductDetails> {
        val configuredProductIds = productIds
            .map { it.trim() }
            .filter { it.isNotEmpty() }
            .distinct()
        if (configuredProductIds.isEmpty()) return emptyList()
        return suspendCancellableCoroutine { continuation ->
            val queryProducts = configuredProductIds.map { id ->
                QueryProductDetailsParams.Product.newBuilder()
                    .setProductId(id)
                    .setProductType(BillingClient.ProductType.SUBS)
                    .build()
            }
            billingClient.queryProductDetailsAsync(
                QueryProductDetailsParams.newBuilder().setProductList(queryProducts).build(),
            ) { result, details ->
                if (!continuation.isActive) return@queryProductDetailsAsync
                if (result.responseCode != BillingClient.BillingResponseCode.OK) {
                    continuation.resumeWithException(
                        IllegalStateException(result.debugMessage.ifBlank { "Produktdetails konnten nicht geladen werden." }),
                    )
                    return@queryProductDetailsAsync
                }
                continuation.resume(details.productDetailsList)
            }
        }
    }

    private suspend fun ensureConnected() {
        connectionMutex.withLock {
        if (billingClient.isReady) return@withLock
        withTimeout(15_000L) { suspendCancellableCoroutine<Unit> { continuation ->
            billingClient.startConnection(object : BillingClientStateListener {
                override fun onBillingSetupFinished(result: BillingResult) {
                    if (!continuation.isActive) return
                    if (result.responseCode == BillingClient.BillingResponseCode.OK) {
                        continuation.resume(Unit)
                    } else {
                        continuation.resumeWithException(
                            IllegalStateException(result.debugMessage.ifBlank { "Billing Verbindung fehlgeschlagen." }),
                        )
                    }
                }

                override fun onBillingServiceDisconnected() {
                    if (continuation.isActive) {
                        continuation.resumeWithException(
                            IllegalStateException(AppTextResolver.string(R.string.billing_error_service_disconnected)),
                        )
                    }
                }
            })
        } }
        }
    }

    private fun handlePurchaseUpdate(result: BillingResult, purchases: List<Purchase>) {
        // Notify even when no launch continuation is waiting (pending completion after navigation/restart).
        if (result.responseCode == BillingClient.BillingResponseCode.OK) changes.tryEmit(Unit)
        val continuation = pendingPurchaseContinuation ?: return
        val productId = pendingPurchaseProductId
        val accountID = pendingPurchaseAccountId
        if (!continuation.isActive) { pendingPurchaseContinuation = null; pendingPurchaseProductId = null; pendingPurchaseAccountId = null; return }
        if (result.responseCode == BillingClient.BillingResponseCode.OK && purchases.none { productId in it.products && it.accountIdentifiers?.obfuscatedAccountId == accountID }) return
        pendingPurchaseContinuation = null; pendingPurchaseProductId = null; pendingPurchaseAccountId = null

        when (result.responseCode) {
            BillingClient.BillingResponseCode.OK -> {
                val purchase = purchases.toNativeSubscriptionPurchase(productId, accountID)
                if (purchase != null) continuation.resume(purchase)
                else continuation.resumeWithException(IllegalStateException("Storeantwort nicht eindeutig. Storestatus prüfen."))
            }
            BillingClient.BillingResponseCode.USER_CANCELED -> {
                continuation.resume(null)
            }
            else -> {
                continuation.resumeWithException(
                    IllegalStateException(result.debugMessage.ifBlank { "Kauf konnte nicht abgeschlossen werden." }),
                )
            }
        }
    }

    private fun List<Purchase>.toNativeSubscriptionPurchase(preferredProductId: String?, accountID: String?): NativeSubscriptionPurchase? {
        val matches = filter { it.purchaseState == Purchase.PurchaseState.PURCHASED || it.purchaseState == Purchase.PurchaseState.PENDING }.flatMap { purchase ->
            purchase.products.map { productId ->
                NativeSubscriptionPurchase(
                    productId = productId,
                    purchaseToken = purchase.purchaseToken,
                    orderId = purchase.orderId,
                    pending = purchase.purchaseState == Purchase.PurchaseState.PENDING,
                    accountID = purchase.accountIdentifiers?.obfuscatedAccountId,
                )
            }
        }
        return com.nash.skyos.model.MembershipFlowPolicy.matchingReceipt(preferredProductId, matches, accountID)
    }
    fun dispose() { pendingPurchaseContinuation?.cancel(); pendingPurchaseContinuation = null; pendingPurchaseProductId = null; pendingPurchaseAccountId = null; billingClient.endConnection() }
}
