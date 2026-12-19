package com.circuloop.mesh

import org.json.JSONObject

/**
 * Listings and per-listing chat carried by the mesh relay. They are compact on
 * the wire (like events) and expanded to the long JSON field names used by the
 * ledger's `/mesh/relay` endpoint when an online node uploads them.
 */
sealed class MeshContent {
    abstract val id: String
    abstract val ts: Long
    abstract fun toJson(): JSONObject
    abstract fun toLedgerJson(): JSONObject

    data class Listing(
        val listingId: String,
        val lotId: String,
        val material: String,
        val condition: String,
        val weightKg: Int,
        val note: String? = null,
        val lat: String? = null,
        val lon: String? = null,
        val ownerId: String? = null,
        val actorName: String? = null,
        override val ts: Long = System.currentTimeMillis(),
    ) : MeshContent() {
        override val id: String get() = listingId

        override fun toJson(): JSONObject = JSONObject()
            .put("k", "L")
            .put("id", listingId)
            .put("lot", lotId)
            .put("m", material)
            .put("c", condition)
            .put("w", weightKg)
            .put("t", ts)
            .apply {
                note?.let { put("n", it) }
                if (lat != null && lon != null) {
                    put("la", lat)
                    put("lo", lon)
                }
                ownerId?.let { put("o", it) }
                actorName?.let { put("an", it) }
            }

        override fun toLedgerJson(): JSONObject = JSONObject()
            .put("listingId", listingId)
            .put("lotId", lotId)
            .put("material", material)
            .put("condition", condition)
            .put("weightKg", weightKg)
            .put("ts", ts)
            .apply {
                note?.let { put("note", it) }
                if (lat != null && lon != null) {
                    put("lat", lat)
                    put("lon", lon)
                }
                ownerId?.let { put("ownerId", it) }
                actorName?.let { put("actorName", it) }
            }
    }

    data class Chat(
        val messageId: String,
        val listingId: String,
        val senderId: String,
        val senderName: String,
        val body: String,
        override val ts: Long = System.currentTimeMillis(),
    ) : MeshContent() {
        override val id: String get() = messageId

        override fun toJson(): JSONObject = JSONObject()
            .put("k", "M")
            .put("id", messageId)
            .put("l", listingId)
            .put("s", senderId)
            .put("sn", senderName)
            .put("b", body)
            .put("t", ts)

        override fun toLedgerJson(): JSONObject = JSONObject()
            .put("messageId", messageId)
            .put("listingId", listingId)
            .put("senderId", senderId)
            .put("senderName", senderName)
            .put("body", body)
            .put("ts", ts)
    }

    companion object {
        fun fromJson(json: JSONObject): MeshContent? {
            val kind = json.optString("k")
            return when (kind) {
                "L", "LISTING" -> parseListing(json)
                "M", "CHAT" -> parseChat(json)
                else -> when {
                    json.has("messageId") || json.has("body") -> parseChat(json)
                    json.has("listingId") || json.has("material") -> parseListing(json)
                    else -> null
                }
            }
        }

        private fun parseListing(json: JSONObject): MeshContent.Listing? {
            val compact = json.has("k")
            val listingId = json.text(if (compact) "id" else "listingId") ?: return null
            val lotId = json.text(if (compact) "lot" else "lotId") ?: return null
            val material = json.text(if (compact) "m" else "material") ?: return null
            val condition = json.text(if (compact) "c" else "condition") ?: return null
            val weightKg = if (compact) json.optInt("w", 0) else json.optInt("weightKg", 0)
            val ts = if (compact) json.optLong("t", 0L) else json.optLong("ts", 0L)
            if (weightKg <= 0 || ts <= 0L) return null
            val lat = json.text(if (compact) "la" else "lat")
            val lon = json.text(if (compact) "lo" else "lon")
            if ((lat == null) != (lon == null)) return null
            return MeshContent.Listing(
                listingId = listingId,
                lotId = lotId,
                material = material,
                condition = condition,
                weightKg = weightKg,
                note = json.text(if (compact) "n" else "note"),
                lat = lat,
                lon = lon,
                ownerId = json.text(if (compact) "o" else "ownerId"),
                actorName = json.text(if (compact) "an" else "actorName"),
                ts = ts,
            )
        }

        private fun parseChat(json: JSONObject): MeshContent.Chat? {
            val compact = json.has("k")
            val messageId = json.text(if (compact) "id" else "messageId") ?: return null
            val listingId = json.text(if (compact) "l" else "listingId") ?: return null
            val senderId = json.text(if (compact) "s" else "senderId") ?: "guest"
            val senderName =
                json.text(if (compact) "sn" else "senderName") ?: senderId
            val body = json.text(if (compact) "b" else "body") ?: return null
            val ts = if (compact) json.optLong("t", 0L) else json.optLong("ts", 0L)
            if (ts <= 0L) return null
            return MeshContent.Chat(
                messageId = messageId,
                listingId = listingId,
                senderId = senderId,
                senderName = senderName,
                body = body,
                ts = ts,
            )
        }

        private fun JSONObject.text(key: String): String? =
            if (!has(key) || isNull(key)) null else optString(key).takeIf { it.isNotEmpty() }
    }
}
