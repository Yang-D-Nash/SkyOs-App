package com.nash.skyos.ui.component

import android.content.ClipData
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.IntrinsicSize
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.selection.SelectionContainer
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.outlined.Check
import androidx.compose.material.icons.outlined.ContentCopy
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.ClipEntry
import androidx.compose.ui.platform.LocalClipboard
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.AnnotatedString
import androidx.compose.ui.text.LinkAnnotation
import androidx.compose.ui.text.SpanStyle
import androidx.compose.ui.text.TextLinkStyles
import androidx.compose.ui.text.buildAnnotatedString
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextDecoration
import androidx.compose.ui.text.withLink
import androidx.compose.ui.text.withStyle
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch

/**
 * KI-Antworten wie in ChatGPT, Claude und Gemini (Owner 04.12.2026): Überschriften, Listen, Zitate,
 * Codeblöcke und Inline-Formatierung statt roher Sternchen und Rauten. Stabil beim Streamen:
 * ein offener Codeblock bleibt bis zum Ende Code, unfertige Inline-Zeichen bleiben Text.
 */
@Composable
fun AiMarkdownText(text: String, modifier: Modifier = Modifier) {
    val blocks = remember(text) { AiMarkdownBlock.parse(text) }
    SelectionContainer(modifier = modifier) {
        Column(verticalArrangement = Arrangement.spacedBy(10.dp), modifier = Modifier.fillMaxWidth()) {
            blocks.forEach { block -> AiMarkdownBlockView(block) }
        }
    }
}

@Composable
private fun AiMarkdownBlockView(block: AiMarkdownBlock) {
    val colors = MaterialTheme.colorScheme
    val accent = colors.primary
    when (block) {
        is AiMarkdownBlock.Heading -> Text(
            text = aiMarkdownInline(block.content, accent, colors.surfaceVariant),
            style = when (block.level) {
                1 -> MaterialTheme.typography.titleLarge
                2 -> MaterialTheme.typography.titleMedium
                else -> MaterialTheme.typography.titleSmall
            },
            fontWeight = FontWeight.SemiBold,
            color = colors.onSurface,
            modifier = Modifier.padding(top = 4.dp),
        )
        is AiMarkdownBlock.Paragraph -> Text(
            text = aiMarkdownInline(block.content, accent, colors.surfaceVariant),
            style = MaterialTheme.typography.bodyLarge,
            color = colors.onSurface,
        )
        is AiMarkdownBlock.ListBlock -> Column(verticalArrangement = Arrangement.spacedBy(6.dp)) {
            block.items.forEach { item ->
                Row(modifier = Modifier.padding(start = (item.indent * 16).dp)) {
                    Text(
                        text = item.marker,
                        style = MaterialTheme.typography.bodyLarge,
                        color = accent,
                        modifier = Modifier.widthIn(min = if (item.ordered) 24.dp else 14.dp),
                    )
                    Spacer(Modifier.width(6.dp))
                    Text(
                        text = aiMarkdownInline(item.content, accent, colors.surfaceVariant),
                        style = MaterialTheme.typography.bodyLarge,
                        color = colors.onSurface,
                    )
                }
            }
        }
        is AiMarkdownBlock.Quote -> Row(Modifier.height(IntrinsicSize.Min)) {
            Box(Modifier.width(3.dp).fillMaxHeight().background(accent.copy(alpha = 0.6f), RoundedCornerShape(2.dp)))
            Text(
                text = aiMarkdownInline(block.content, accent, colors.surfaceVariant),
                style = MaterialTheme.typography.bodyLarge,
                fontStyle = FontStyle.Italic,
                color = colors.onSurfaceVariant,
                modifier = Modifier.padding(start = 12.dp),
            )
        }
        is AiMarkdownBlock.Code -> AiMarkdownCodeBlock(block.language, block.code)
        AiMarkdownBlock.Rule -> Box(
            Modifier.fillMaxWidth().padding(vertical = 4.dp).height(1.dp).background(colors.outlineVariant),
        )
    }
}

@Composable
private fun AiMarkdownCodeBlock(language: String, code: String) {
    val colors = MaterialTheme.colorScheme
    val clipboard = LocalClipboard.current
    val scope = rememberCoroutineScope()
    var copied by remember { mutableStateOf(false) }
    val copyDescription = stringResource(if (copied) R.string.a11y_copy_done else R.string.a11y_copy_code)
    val shape = RoundedCornerShape(12.dp)
    Column(
        modifier = Modifier
            .fillMaxWidth()
            .background(colors.surfaceVariant.copy(alpha = 0.55f), shape)
            .border(1.dp, colors.outlineVariant, shape),
    ) {
        Row(verticalAlignment = Alignment.CenterVertically, modifier = Modifier.padding(start = 12.dp)) {
            Text(
                text = language.ifBlank { "Code" },
                style = MaterialTheme.typography.labelMedium,
                color = colors.onSurfaceVariant,
                maxLines = 1,
                modifier = Modifier.weight(1f),
            )
            IconButton(
                onClick = {
                    scope.launch {
                        clipboard.setClipEntry(ClipEntry(ClipData.newPlainText("Code", code)))
                        copied = true
                        delay(1600)
                        copied = false
                    }
                },
                modifier = Modifier.size(40.dp).semantics { contentDescription = copyDescription },
            ) {
                Icon(
                    imageVector = if (copied) Icons.Outlined.Check else Icons.Outlined.ContentCopy,
                    contentDescription = null,
                    modifier = Modifier.size(18.dp),
                    tint = colors.onSurfaceVariant,
                )
            }
        }
        Box(Modifier.fillMaxWidth().height(1.dp).background(colors.outlineVariant))
        Text(
            text = code,
            style = MaterialTheme.typography.bodyMedium,
            fontFamily = FontFamily.Monospace,
            color = colors.onSurface,
            softWrap = false,
            modifier = Modifier.horizontalScroll(rememberScrollState()).padding(12.dp),
        )
    }
}

private val inlinePattern = Regex(
    """\*\*(.+?)\*\*|__(.+?)__|`([^`]+)`|\[([^\]]+)]\((https://[^)\s]+)\)|(?<![\w*])\*(?!\s)(.+?)(?<!\s)\*(?![\w*])|(?<![\w_])_(?!\s)(.+?)(?<!\s)_(?![\w_])""",
)

/** Inline: **fett**, *kursiv*, `Code`, [Text](https://…). Andere Link-Schemata bleiben Text. */
internal fun aiMarkdownInline(raw: String, linkColor: Color, codeBackground: Color): AnnotatedString = buildAnnotatedString {
    var index = 0
    for (match in inlinePattern.findAll(raw)) {
        if (match.range.first > index) append(raw.substring(index, match.range.first))
        val groups = match.groups
        when {
            groups[1] != null || groups[2] != null -> withStyle(SpanStyle(fontWeight = FontWeight.Bold)) {
                append(aiMarkdownInline((groups[1] ?: groups[2])!!.value, linkColor, codeBackground))
            }
            groups[3] != null -> withStyle(SpanStyle(fontFamily = FontFamily.Monospace, background = codeBackground)) {
                append(groups[3]!!.value)
            }
            groups[4] != null && groups[5] != null -> withLink(
                LinkAnnotation.Url(
                    url = groups[5]!!.value,
                    styles = TextLinkStyles(SpanStyle(color = linkColor, textDecoration = TextDecoration.Underline)),
                ),
            ) { append(groups[4]!!.value) }
            groups[6] != null || groups[7] != null -> withStyle(SpanStyle(fontStyle = FontStyle.Italic)) {
                append(aiMarkdownInline((groups[6] ?: groups[7])!!.value, linkColor, codeBackground))
            }
            else -> append(match.value)
        }
        index = match.range.last + 1
    }
    if (index < raw.length) append(raw.substring(index))
}

/** Block-Struktur einer KI-Antwort; rein und testbar, gleiche Regeln wie iOS `AIMarkdownBlock`. */
sealed interface AiMarkdownBlock {
    data class Heading(val level: Int, val content: String) : AiMarkdownBlock
    data class Paragraph(val content: String) : AiMarkdownBlock
    data class ListItem(val marker: String, val content: String, val indent: Int, val ordered: Boolean)
    data class ListBlock(val items: List<ListItem>) : AiMarkdownBlock
    data class Quote(val content: String) : AiMarkdownBlock
    data class Code(val language: String, val code: String) : AiMarkdownBlock
    data object Rule : AiMarkdownBlock

    companion object {
        fun parse(text: String): List<AiMarkdownBlock> {
            val blocks = mutableListOf<AiMarkdownBlock>()
            val paragraph = mutableListOf<String>()
            val items = mutableListOf<ListItem>()
            val quote = mutableListOf<String>()
            var code: MutableList<String>? = null
            var codeLanguage = ""

            fun flush() {
                if (paragraph.isNotEmpty()) { blocks += Paragraph(paragraph.joinToString("\n")); paragraph.clear() }
                if (items.isNotEmpty()) { blocks += ListBlock(items.toList()); items.clear() }
                if (quote.isNotEmpty()) { blocks += Quote(quote.joinToString("\n")); quote.clear() }
            }

            for (rawLine in text.replace("\r\n", "\n").split("\n")) {
                val trimmed = rawLine.trim()
                val open = code
                if (open != null) {
                    if (trimmed.startsWith("```")) { blocks += Code(codeLanguage, open.joinToString("\n")); code = null }
                    else open += rawLine
                    continue
                }
                if (trimmed.startsWith("```")) {
                    flush(); codeLanguage = trimmed.drop(3).trim(); code = mutableListOf(); continue
                }
                if (trimmed.isEmpty()) { flush(); continue }
                if (trimmed.length >= 3 && trimmed.toSet().size == 1 && trimmed[0] in "-*_") {
                    flush(); blocks += Rule; continue
                }
                val hashes = trimmed.takeWhile { it == '#' }.length
                if (hashes in 1..6 && trimmed.getOrNull(hashes) == ' ') {
                    flush(); blocks += Heading(minOf(hashes, 3), trimmed.drop(hashes + 1).trim()); continue
                }
                if (trimmed.startsWith(">")) {
                    if (paragraph.isNotEmpty() || items.isNotEmpty()) flush()
                    quote += trimmed.drop(1).trim(); continue
                }
                val item = listItem(rawLine)
                if (item != null) {
                    if (paragraph.isNotEmpty() || quote.isNotEmpty()) flush()
                    items += item; continue
                }
                if (items.isNotEmpty() && rawLine.startsWith("  ")) {
                    val last = items.removeAt(items.lastIndex)
                    items += last.copy(content = last.content + "\n" + trimmed); continue
                }
                if (items.isNotEmpty() || quote.isNotEmpty()) flush()
                paragraph += trimmed
            }
            code?.let { blocks += Code(codeLanguage, it.joinToString("\n")) }
            flush()
            return blocks
        }

        private fun listItem(line: String): ListItem? {
            val indentWidth = line.takeWhile { it == ' ' || it == '\t' }.length
            val body = line.drop(indentWidth)
            val indent = minOf(indentWidth / 2, 3)
            for (bullet in listOf("- ", "* ", "• ", "+ ")) {
                if (body.startsWith(bullet)) return ListItem("•", body.drop(2), indent, ordered = false)
            }
            val digits = body.takeWhile { it.isDigit() }
            if (digits.isEmpty() || digits.length > 3) return null
            val rest = body.drop(digits.length)
            if (rest.length < 2 || (rest[0] != '.' && rest[0] != ')') || rest[1] != ' ') return null
            return ListItem("$digits.", rest.drop(2), indent, ordered = true)
        }
    }
}
