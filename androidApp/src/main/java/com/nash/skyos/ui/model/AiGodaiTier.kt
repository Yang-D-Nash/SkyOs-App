package com.nash.skyos.ui.model

import com.skydown.shared.model.UserQuotaPlan

/**
 * Skydown Godai: the five elements as AI tiers, ascending by plan (Owner-Entscheidung 06.12.2026).
 * Kū (空, sky/void) is the highest element and stays reserved for the owner. Presentation only, never authorization.
 */
enum class AiGodaiTier(val label: String, val kanji: String) {
    Chi("Chi", "地"), Sui("Sui", "水"), Ka("Ka", "火"), Fu("Fū", "風"), Ku("Kū", "空");

    companion object {
        const val systemName = "Skydown Godai"
        fun from(plan: UserQuotaPlan): AiGodaiTier = when (plan) {
            UserQuotaPlan.Free -> Chi
            UserQuotaPlan.Creator -> Sui
            UserQuotaPlan.Studio -> Ka
            UserQuotaPlan.InternalTeam -> Fu
            UserQuotaPlan.OwnerUnlimited -> Ku
        }
    }
}
