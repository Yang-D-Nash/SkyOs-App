package com.nash.skyos.data
import kotlinx.coroutines.runBlocking

fun main() = runBlocking {
    generateSequence(::readLine).forEach { row ->
        val fields = row.split('\t')
        val turns = fields.drop(1).dropLast(1).chunked(2).map { it.first() to it.last() }
        val filtered = if (fields.first() == "filtered") emptyList() else turns
        val start = System.nanoTime()
        val selected = GodaiV21Context.select(fields.last(), turns, filtered)
        val ns = System.nanoTime() - start
        check(selected == filtered.takeLast(selected.size))
        println("${fields.first()} ${selected.size} $ns")
    }
}
