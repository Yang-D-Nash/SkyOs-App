package com.nash.skyos.ui.model

data class ProductionProjectOption(
    val id: String,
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
    PROJECT(0),
    SHOOT_DAYS(1),
    EXTRAS(2),
    RESULT(3);

    fun next(): ProductionCalculatorStep? = all.getOrNull(position + 1)

    fun previous(): ProductionCalculatorStep? = all.getOrNull(position - 1)

    companion object {
        val all: List<ProductionCalculatorStep> = values().toList()
    }
}

data class ProductionCalculatorUiState(
    val step: ProductionCalculatorStep = ProductionCalculatorStep.PROJECT,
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
    const val dayRateEur: Int = 1200
    const val minShootDays: Int = 1
    const val maxShootDays: Int = 10

    val projectOptions: List<ProductionProjectOption> = listOf(
        ProductionProjectOption(
            id = "recruiting_video",
            title = "Recruiting Video",
            subtitle = "Employer Branding, Teamstories und klare Bewerber-Aktivierung.",
            basePrice = 2500,
        ),
        ProductionProjectOption(
            id = "imagefilm",
            title = "Imagefilm",
            subtitle = "Markenfilm mit Konzept, hochwertigem Look und sauberer Dramaturgie.",
            basePrice = 4000,
        ),
        ProductionProjectOption(
            id = "social_media_ads",
            title = "Social Media Ads",
            subtitle = "Performance-orientierte Kurzformate fuer Reels, Shorts und Kampagnen.",
            basePrice = 1800,
        ),
        ProductionProjectOption(
            id = "eventfilm",
            title = "Eventfilm",
            subtitle = "Aftermovie, Recap oder Highlight-Schnitt fuer Events und Launches.",
            basePrice = 3000,
        ),
    )

    val extraOptions: List<ProductionExtraOption> = listOf(
        ProductionExtraOption(
            id = "drone",
            title = "Drohnenaufnahmen",
            subtitle = "Aerial Establishing Shots und dynamische Location-Perspektiven.",
            price = 500,
        ),
        ProductionExtraOption(
            id = "voiceover",
            title = "Sprecher/Voiceover",
            subtitle = "Professionelle Stimme fuer Story, Hook oder Erklaerung.",
            price = 300,
        ),
        ProductionExtraOption(
            id = "photography",
            title = "Fotografie",
            subtitle = "Begleitende Stills fuer Website, Social und Presse.",
            price = 400,
        ),
        ProductionExtraOption(
            id = "subtitles",
            title = "Untertitel",
            subtitle = "Saubere Captions fuer mobile Wiedergabe ohne Ton.",
            price = 150,
        ),
        ProductionExtraOption(
            id = "social_cuts",
            title = "Social Media Cuts",
            subtitle = "Zusaetzliche Vertical Cuts fuer bezahlte und organische Kanaele.",
            price = 600,
        ),
    )
}

fun ProductionCalculatorUiState.selectedProjectOption(): ProductionProjectOption? =
    ProductionCalculatorCatalog.projectOptions.firstOrNull { it.id == selectedProjectId }

fun ProductionCalculatorUiState.selectedExtras(): List<ProductionExtraOption> =
    ProductionCalculatorCatalog.extraOptions.filter { it.id in selectedExtraIds }

fun ProductionCalculatorUiState.totalPrice(): Int {
    val basePrice = selectedProjectOption()?.basePrice ?: 0
    val shootDaysPrice = shootDays * ProductionCalculatorCatalog.dayRateEur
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
                detail = "${ProductionCalculatorCatalog.dayRateEur} EUR pro Drehtag",
                amount = shootDays * ProductionCalculatorCatalog.dayRateEur,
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
        ProductionCalculatorStep.PROJECT -> selectedProjectId != null
        ProductionCalculatorStep.SHOOT_DAYS,
        ProductionCalculatorStep.EXTRAS,
        ProductionCalculatorStep.RESULT,
        -> true
    }
