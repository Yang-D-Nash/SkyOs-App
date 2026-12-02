package com.nash.skyos.data

import com.android.billingclient.api.ProductDetails
import com.nash.skyos.model.MembershipFlowPolicy

/** Use only one unambiguous regular base-plan offer for the explicitly chosen period. */
fun ProductDetails.membershipOffer(annual: Boolean): MembershipFlowPolicy.Offer? {
    val offers = subscriptionOfferDetails.orEmpty().filter { it.offerId == null }.mapNotNull { offer ->
        val phase = offer.pricingPhases.pricingPhaseList.singleOrNull() ?: return@mapNotNull null
        if (phase.recurrenceMode != ProductDetails.RecurrenceMode.INFINITE_RECURRING) return@mapNotNull null
        MembershipFlowPolicy.Offer(offer.offerToken, phase.billingPeriod, phase.formattedPrice)
    }
    return MembershipFlowPolicy.offer(offers, annual)
}
