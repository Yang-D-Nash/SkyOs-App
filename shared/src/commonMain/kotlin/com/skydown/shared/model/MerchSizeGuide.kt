package com.skydown.shared.model

import kotlinx.serialization.Serializable

@Serializable
data class MerchSizeGuideRow(val label: String, val values: List<String>)

@Serializable
data class MerchSizeGuide(
    val unit: String,
    val sizes: List<String>,
    val rows: List<MerchSizeGuideRow>,
    val note: String,
    val verifiedOn: String,
) {
    val isValid: Boolean
        get() = unit == "cm" && sizes.size in 1..10 && rows.size in 1..12 &&
            sizes.distinct().size == sizes.size && sizes.all { it.isNotBlank() && it.length <= 40 } &&
            rows.map { it.label }.distinct().size == rows.size && note.isNotBlank() && note.length <= 1200 &&
            verifiedOn.length <= 20 && rows.all { row ->
                row.label.isNotBlank() && row.label.length <= 80 && row.values.size == sizes.size &&
                    row.values.all { it.matches(Regex("^[0-9]{1,3}([.,][0-9]{1,2})?(\\s*[-–]\\s*[0-9]{1,3}([.,][0-9]{1,2})?)?$")) }
            }
}
