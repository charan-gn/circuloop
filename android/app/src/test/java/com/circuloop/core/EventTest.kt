package com.circuloop.core

import org.junit.Assert.assertEquals
import org.junit.Assert.assertThrows
import org.junit.Test
import java.nio.charset.StandardCharsets

class EventTest {

    private val fields = linkedMapOf<String, Any?>(
        "eventId" to "11111111-1111-4111-8111-111111111111",
        "lotId" to "22222222-2222-4222-8222-222222222222",
        "type" to "REGISTER",
        "actorId" to "generator:33333333-3333-4333-8333-333333333333",
        "ts" to 1764000000000L,
        "lat" to null,
        "lon" to null,
        "data" to linkedMapOf(
            "condition" to "reusable",
            "material" to "pet_plastic",
            "weightKg" to 100,
        ),
        "prevHash" to "",
    )

    private val expectedCanonical =
        """{"actorId":"generator:33333333-3333-4333-8333-333333333333","data":{"condition":"reusable","material":"pet_plastic","weightKg":100},"eventId":"11111111-1111-4111-8111-111111111111","lat":null,"lon":null,"lotId":"22222222-2222-4222-8222-222222222222","prevHash":"","ts":1764000000000,"type":"REGISTER"}"""

    @Test
    fun `canonical and hash match the README test vector`() {
        val canonical = EventCodec.canonical(fields)
        assertEquals(expectedCanonical, canonical)
        assertEquals(
            "c3c56027ff8d4f7bf87d89e6a40d86853ce838c3af165ab10c22a270c3ace933",
            EventCodec.sha256Hex(canonical.toByteArray(StandardCharsets.UTF_8)),
        )
    }

    @Test
    fun `data key order does not change the hash`() {
        val reordered = fields.toMutableMap()
        reordered["data"] = linkedMapOf(
            "weightKg" to 100,
            "material" to "pet_plastic",
            "condition" to "reusable",
        )
        assertEquals(
            EventCodec.sha256Hex(expectedCanonical.toByteArray(StandardCharsets.UTF_8)),
            EventCodec.sha256Hex(EventCodec.canonical(reordered).toByteArray(StandardCharsets.UTF_8)),
        )
    }

    @Test
    fun `floats are rejected`() {
        assertThrows(IllegalArgumentException::class.java) {
            CanonicalJson.encode(mapOf("bad" to 1.5))
        }
    }
}
