package com.nash.skyos.ui.model

data class ProductionClientSegmentOption(
    val id: String,
    val title: String,
    val subtitle: String,
    val detail: String,
    val dayRateEur: Int,
)

data class ProductionProjectOption(
    val id: String,
    val segmentId: String,
    val title: String,
    val subtitle: String,
    val basePrice: Int,
)

data class ProductionExtraOption(
    val id: String,
    val title: String,
    val subtitle: String,
    val price: Int,
)

data class ProductionQuoteLineItem(
    val id: String,
    val title: String,
    val detail: String,
    val amount: Int,
)

enum class ProductionCalculatorStep(val position: Int) {
    CLIENT(0),
    PROJECT(1),
    SHOOT_DAYS(2),
    EXTRAS(3),
    RESULT(4);

    fun next(): ProductionCalculatorStep? = all.getOrNull(position + 1)

    fun previous(): ProductionCalculatorStep? = all.getOrNull(position - 1)

    companion object {
        val all: List<ProductionCalculatorStep> = values().toList()
    }
}

data class ProductionCalculatorUiState(
    val step: ProductionCalculatorStep = ProductionCalculatorStep.CLIENT,
    val selectedSegmentId: String? = null,
    val selectedProjectId: String? = null,
    val shootDays: Int = 1,
    val selectedExtraIds: Set<String> = emptySet(),
    val contactName: String = "",
    val contactEmail: String = "",
    val contactCompany: String = "",
    val contactPhone: String = "",
    val contactMessage: String = "",
    val acceptsContact: Boolean = false,
    val isSubmitting: Boolean = false,
    val submittedRequestId: String? = null,
    val feedbackMessage: String? = null,
    val feedbackIsError: Boolean = false,
)

object ProductionCalculatorCatalog {
    const val dayRateEur: Int = 850
    const val privateDayRateEur: Int = 490
    const val minShootDays: Int = 1
    const val maxShootDays: Int = 10

    val clientSegmentOptions: List<ProductionClientSegmentOption> = listOf(
        ProductionClientSegmentOption(
            id = "business",
            title = "Business / Marke",
            subtitle = "Recruiting, Imagefilm, Ads oder Eventkommunikation.",
            detail = "Für Ziele, Plattformen, Nutzungsrechte und eine professionelle Budgetbasis.",
            dayRateEur = dayRateEur,
        ),
        ProductionClientSegmentOption(
            id = "private",
            title = "Privat / Moment",
            subtitle = "Hochzeit, Feier, Family Story oder persönliches Content-Paket.",
            detail = "Für Anlass, Ablauf, Location und eine transparente private Budgetspanne.",
            dayRateEur = privateDayRateEur,
        ),
    )

    val projectOptions: List<ProductionProjectOption> = listOf(
        ProductionProjectOption(
            id = "recruiting_video",
            segmentId = "business",
            title = "Recruiting Video",
            subtitle = "Employer Branding, Teamstories und klare Bewerber-Aktivierung.",
            basePrice = 1450,
        ),
        ProductionProjectOption(
            id = "imagefilm",
            segmentId = "business",
            title = "Imagefilm",
            subtitle = "Markenfilm mit Konzept, hochwertigem Look und sauberer Dramaturgie.",
            basePrice = 2400,
        ),
        ProductionProjectOption(
            id = "social_media_ads",
            segmentId = "business",
            title = "Social Media Ads",
            subtitle = "Performance-orientierte Kurzformate für Reels, Shorts und Kampagnen.",
            basePrice = 950,
        ),
        ProductionProjectOption(
            id = "eventfilm",
            segmentId = "business",
            title = "Eventfilm",
            subtitle = "Aftermovie, Recap oder Highlight-Schnitt für Events und Launches.",
            basePrice = 1650,
        ),
        ProductionProjectOption(
            id = "wedding_film",
            segmentId = "private",
            title = "Hochzeitsfilm",
            subtitle = "Cinematic Highlightfilm für Trauung, Feier und die wichtigsten Stimmen.",
            basePrice = 1450,
        ),
        ProductionProjectOption(
            id = "private_event_film",
            segmentId = "private",
            title = "Private Feier",
            subtitle = "Premium Recap für Geburtstag, Taufe, Jubiläum oder private Veranstaltung.",
            basePrice = 890,
        ),
        ProductionProjectOption(
            id = "family_story",
            segmentId = "private",
            title = "Family Story",
            subtitle = "Persönlicher Mini-Film für Familie, Zuhause, Reise oder Erinnerungen.",
            basePrice = 590,
        ),
        ProductionProjectOption(
            id = "creator_package",
            segmentId = "private",
            title = "Creator Paket",
            subtitle = "Kompaktes Shooting für Reels, Portrait-Clips und Social Content.",
            basePrice = 390,
        ),
    )

    fun projectOptionsForSegment(segmentId: String): List<ProductionProjectOption> =
        projectOptions.filter { it.segmentId == segmentId }

    val extraOptions: List<ProductionExtraOption> = listOf(
        ProductionExtraOption(
            id = "drone",
            title = "Drohnenaufnahmen",
            subtitle = "Aerial Establishing Shots und dynamische Location-Perspektiven.",
            price = 290,
        ),
        ProductionExtraOption(
            id = "voiceover",
            title = "Sprecher/Voiceover",
            subtitle = "Professionelle Stimme für Story, Hook oder Erklärung.",
            price = 190,
        ),
        ProductionExtraOption(
            id = "photography",
            title = "Fotografie",
            subtitle = "Begleitende Stills für Website, Social und Presse.",
            price = 260,
        ),
        ProductionExtraOption(
            id = "subtitles",
            title = "Untertitel",
            subtitle = "Saubere Captions für mobile Wiedergabe ohne Ton.",
            price = 90,
        ),
        ProductionExtraOption(
            id = "social_cuts",
            title = "Social Media Cuts",
            subtitle = "Zusätzliche Vertical Cuts für bezahlte und organische Kanäle.",
            price = 350,
        ),
    )
}

fun ProductionCalculatorUiState.selectedClientSegmentOption(): ProductionClientSegmentOption? =
    ProductionCalculatorCatalog.clientSegmentOptions.firstOrNull { it.id == selectedSegmentId }

fun ProductionCalculatorUiState.selectedProjectOption(): ProductionProjectOption? =
    ProductionCalculatorCatalog.projectOptions.firstOrNull { it.id == selectedProjectId }

fun ProductionCalculatorUiState.selectedExtras(): List<ProductionExtraOption> =
    ProductionCalculatorCatalog.extraOptions.filter { it.id in selectedExtraIds }

fun ProductionCalculatorUiState.selectedDayRateEur(): Int =
    selectedClientSegmentOption()?.dayRateEur ?: ProductionCalculatorCatalog.dayRateEur

fun ProductionCalculatorUiState.totalPrice(): Int {
    val basePrice = selectedProjectOption()?.basePrice ?: 0
    val shootDaysPrice = shootDays * selectedDayRateEur()
    val extrasPrice = selectedExtras().sumOf { it.price }
    return basePrice + shootDaysPrice + extrasPrice
}

fun ProductionCalculatorUiState.quoteLineItems(): List<ProductionQuoteLineItem> {
    val project = selectedProjectOption() ?: return emptyList()
    return buildList {
        add(
            ProductionQuoteLineItem(
                id = "base",
                title = project.title,
                detail = "Basisproduktion",
                amount = project.basePrice,
            ),
        )
        add(
            ProductionQuoteLineItem(
                id = "shoot_days",
                title = if (shootDays == 1) "1 Drehtag" else "$shootDays Drehtage",
                detail = "${selectedDayRateEur()} EUR pro Drehtag",
                amount = shootDays * selectedDayRateEur(),
            ),
        )
        selectedExtras().forEach { extra ->
            add(
                ProductionQuoteLineItem(
                    id = "extra_${extra.id}",
                    title = extra.title,
                    detail = "Zusatzleistung",
                    amount = extra.price,
                ),
            )
        }
    }
}

fun ProductionCalculatorUiState.canAdvanceFromCurrentStep(): Boolean =
    when (step) {
        ProductionCalculatorStep.CLIENT -> selectedSegmentId != null
        ProductionCalculatorStep.PROJECT -> selectedProjectId != null
        ProductionCalculatorStep.SHOOT_DAYS,
        ProductionCalculatorStep.EXTRAS,
        ProductionCalculatorStep.RESULT,
        -> true
    }
