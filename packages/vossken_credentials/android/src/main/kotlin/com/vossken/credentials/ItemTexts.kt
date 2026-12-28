package com.vossken.credentials

import java.text.BreakIterator

/** How the sheets name and find items. */
internal object ItemTexts {
    private val LETTER = Regex("^[\\p{L}\\p{N}].*", RegexOption.DOT_MATCHES_ALL)

    /** The one or two letters in an item's circle, as in the app. Null if there are none. */
    fun letters(name: String): String? {
        val words = name.split(Regex("\\s+")).map { characters(it).filter(LETTER::matches) }
            .filter { it.isNotEmpty() }
        return when (words.size) {
            0 -> null
            1 -> words[0].take(2).joinToString("").uppercase()
            else -> (words[0][0] + words[1][0]).uppercase()
        }
    }

    private fun characters(word: String): List<String> {
        val breaks = BreakIterator.getCharacterInstance().apply { setText(word) }
        val out = mutableListOf<String>()
        var start = breaks.first()
        var end = breaks.next()
        while (end != BreakIterator.DONE) {
            out += word.substring(start, end)
            start = end
            end = breaks.next()
        }
        return out
    }

    fun path(location: List<String>): String = location.joinToString(" › ")

    fun line(vararg parts: String): String = parts.filter { it.isNotEmpty() }.joinToString(" · ")

    /** Items with every word of [query] in their name, username or folders. */
    fun search(items: List<Results.Item>, query: String): List<Results.Item> {
        val words = query.lowercase().split(Regex("\\s+")).filter { it.isNotEmpty() }
        return items.filter { item ->
            val text = (listOf(item.name, item.username) + item.location).joinToString("\n").lowercase()
            words.all { it in text }
        }
    }
}
