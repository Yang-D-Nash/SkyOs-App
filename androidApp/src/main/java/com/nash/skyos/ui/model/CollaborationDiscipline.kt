package com.nash.skyos.ui.model

import java.text.Normalizer
import java.util.Locale

/** Uses explicit role words only; no image-, genre-, name- or account-based inference. */
enum class CollaborationDiscipline {
    Artists, Djs, Dance, Crew, Other;

    companion object {
        fun groups(role: String): Set<CollaborationDiscipline> {
            val words = Normalizer.normalize(role, Normalizer.Form.NFD).replace(Regex("\\p{M}+"), "")
                .lowercase(Locale.GERMAN).split(Regex("[^\\p{L}\\p{N}]+" )).filter { it.isNotEmpty() }.toSet()
            val result = mutableSetOf<CollaborationDiscipline>()
            if (words.any { it in setOf("artist", "kunstler", "kunstlerin", "rapper", "musiker", "musikerin", "sanger", "sangerin", "singer") }) result += Artists
            if (words.any { it in setOf("dj", "djs", "deejay") }) result += Djs
            if (words.any { it in setOf("dance", "dancer", "tanz", "tanzer", "tanzerin", "choreograf", "choreografin", "choreographer") }) result += Dance
            if (words.any { it in setOf("producer", "produzent", "produzentin", "regie", "director", "kamera", "camera", "schnitt", "editor", "crew", "partner") }) result += Crew
            return result.ifEmpty { setOf(Other) }
        }
    }
}
