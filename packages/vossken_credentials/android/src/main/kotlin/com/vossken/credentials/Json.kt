package com.vossken.credentials

/**
 * A small strict JSON reader and writer for the calls to the core library.
 * Objects become maps, arrays lists, and numbers [Long] or [Double]. Repeated
 * keys, trailing data and nesting deeper than [MAX_DEPTH] are errors.
 */
internal object Json {
    const val MAX_DEPTH = 64

    fun parse(text: String): Any? {
        val r = Reader(text)
        r.ws()
        val v = r.value(0)
        r.ws()
        if (r.i != text.length) throw JsonException()
        return v
    }

    fun parse(bytes: ByteArray): Any? = parse(String(bytes, Charsets.UTF_8))

    fun encode(value: Any?): String = StringBuilder().also { write(it, value) }.toString()

    private fun write(b: StringBuilder, v: Any?) {
        when (v) {
            null -> b.append("null")
            is String -> quote(b, v)
            is Boolean -> b.append(if (v) "true" else "false")
            is Int, is Long -> b.append(v.toString())
            is Double -> {
                if (v.isNaN() || v.isInfinite()) throw JsonException()
                b.append(v.toString())
            }
            is Map<*, *> -> {
                b.append('{')
                var first = true
                for ((k, value) in v) {
                    if (k !is String) throw JsonException()
                    if (!first) b.append(',')
                    first = false
                    quote(b, k)
                    b.append(':')
                    write(b, value)
                }
                b.append('}')
            }
            is List<*> -> {
                b.append('[')
                v.forEachIndexed { i, e ->
                    if (i > 0) b.append(',')
                    write(b, e)
                }
                b.append(']')
            }
            else -> throw JsonException()
        }
    }

    fun quote(b: StringBuilder, s: String) {
        b.append('"')
        for (c in s) {
            when {
                c == '"' -> b.append("\\\"")
                c == '\\' -> b.append("\\\\")
                c == '\n' -> b.append("\\n")
                c == '\r' -> b.append("\\r")
                c == '\t' -> b.append("\\t")
                c < ' ' || c == ' ' || c == ' ' ->
                    b.append("\\u").append(String.format("%04x", c.code))
                else -> b.append(c)
            }
        }
        b.append('"')
    }

    private class Reader(val s: String) {
        var i = 0

        fun ws() {
            while (i < s.length && (s[i] == ' ' || s[i] == '\n' || s[i] == '\r' || s[i] == '\t')) i++
        }

        fun value(depth: Int): Any? {
            if (depth > MAX_DEPTH || i >= s.length) throw JsonException()
            return when (s[i]) {
                '{' -> obj(depth)
                '[' -> arr(depth)
                '"' -> str()
                't' -> lit("true", true)
                'f' -> lit("false", false)
                'n' -> lit("null", null)
                else -> num()
            }
        }

        fun lit(word: String, v: Any?): Any? {
            if (!s.startsWith(word, i)) throw JsonException()
            i += word.length
            return v
        }

        fun obj(depth: Int): Map<String, Any?> {
            i++
            val m = LinkedHashMap<String, Any?>()
            ws()
            if (i < s.length && s[i] == '}') {
                i++
                return m
            }
            while (true) {
                ws()
                if (i >= s.length || s[i] != '"') throw JsonException()
                val k = str()
                ws()
                if (i >= s.length || s[i] != ':') throw JsonException()
                i++
                ws()
                if (m.containsKey(k)) throw JsonException()
                m[k] = value(depth + 1)
                ws()
                if (i >= s.length) throw JsonException()
                when (s[i++]) {
                    ',' -> continue
                    '}' -> return m
                    else -> throw JsonException()
                }
            }
        }

        fun arr(depth: Int): List<Any?> {
            i++
            val l = ArrayList<Any?>()
            ws()
            if (i < s.length && s[i] == ']') {
                i++
                return l
            }
            while (true) {
                ws()
                l.add(value(depth + 1))
                ws()
                if (i >= s.length) throw JsonException()
                when (s[i++]) {
                    ',' -> continue
                    ']' -> return l
                    else -> throw JsonException()
                }
            }
        }

        fun str(): String {
            i++ // opening quote
            val b = StringBuilder()
            while (true) {
                if (i >= s.length) throw JsonException()
                val c = s[i++]
                when {
                    c == '"' -> break
                    c == '\\' -> {
                        if (i >= s.length) throw JsonException()
                        when (s[i++]) {
                            '"' -> b.append('"')
                            '\\' -> b.append('\\')
                            '/' -> b.append('/')
                            'b' -> b.append('\b')
                            'f' -> b.append('\u000c')
                            'n' -> b.append('\n')
                            'r' -> b.append('\r')
                            't' -> b.append('\t')
                            'u' -> {
                                if (i + 4 > s.length) throw JsonException()
                                val hex = s.substring(i, i + 4)
                                if (!hex.all { it in '0'..'9' || it in 'a'..'f' || it in 'A'..'F' }) {
                                    throw JsonException()
                                }
                                b.append(hex.toInt(16).toChar())
                                i += 4
                            }
                            else -> throw JsonException()
                        }
                    }
                    c < ' ' -> throw JsonException()
                    else -> b.append(c)
                }
            }
            val out = b.toString()
            // Lone surrogates (from \u escapes) are not valid text.
            var k = 0
            while (k < out.length) {
                val ch = out[k]
                if (Character.isHighSurrogate(ch)) {
                    if (k + 1 >= out.length || !Character.isLowSurrogate(out[k + 1])) throw JsonException()
                    k += 2
                    continue
                }
                if (Character.isLowSurrogate(ch)) throw JsonException()
                k++
            }
            return out
        }

        fun num(): Any {
            val start = i
            if (i < s.length && s[i] == '-') i++
            if (i >= s.length) throw JsonException()
            if (s[i] == '0') {
                i++
            } else if (s[i] in '1'..'9') {
                while (i < s.length && s[i].isAsciiDigit()) i++
            } else {
                throw JsonException()
            }
            var integer = true
            if (i < s.length && s[i] == '.') {
                integer = false
                i++
                if (i >= s.length || !s[i].isAsciiDigit()) throw JsonException()
                while (i < s.length && s[i].isAsciiDigit()) i++
            }
            if (i < s.length && (s[i] == 'e' || s[i] == 'E')) {
                integer = false
                i++
                if (i < s.length && (s[i] == '+' || s[i] == '-')) i++
                if (i >= s.length || !s[i].isAsciiDigit()) throw JsonException()
                while (i < s.length && s[i].isAsciiDigit()) i++
            }
            val text = s.substring(start, i)
            return if (integer) text.toLongOrNull() ?: throw JsonException() else text.toDouble()
        }

        private fun Char.isAsciiDigit() = this in '0'..'9'
    }
}

internal class JsonException : Exception("invalid JSON")

/** Typed access to a parsed JSON object; every miss / wrong type throws [JsonException]. */
internal class JsonObject(val map: Map<String, Any?>) {
    companion object {
        fun of(v: Any?): JsonObject = JsonObject((v as? Map<*, *>)?.let { m ->
            @Suppress("UNCHECKED_CAST")
            m as Map<String, Any?>
        } ?: throw JsonException())
    }

    fun string(key: String): String = map[key] as? String ?: throw JsonException()

    fun stringOr(key: String, default: String): String = when (val v = map[key]) {
        null -> default
        is String -> v
        else -> throw JsonException()
    }

    fun bool(key: String): Boolean = map[key] as? Boolean ?: throw JsonException()

    fun boolOr(key: String, default: Boolean): Boolean =
        if (map[key] == null) default else bool(key)

    fun long(key: String): Long = map[key] as? Long ?: throw JsonException()

    fun obj(key: String): JsonObject = of(map[key])

    fun list(key: String): List<Any?> = map[key] as? List<*> ?: throw JsonException()

    fun listOr(key: String): List<Any?> = when (val v = map[key]) {
        null -> emptyList()
        is List<*> -> v
        else -> throw JsonException()
    }

    fun strings(key: String): List<String> = listOr(key).map { it as? String ?: throw JsonException() }
}
