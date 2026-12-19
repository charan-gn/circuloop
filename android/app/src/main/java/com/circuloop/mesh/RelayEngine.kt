package com.circuloop.mesh

import com.circuloop.core.Event

/**
 * Transport-agnostic relay: dedupe by envelopeId and event/content id, forward
 * with TTL across every available medium, upload events and listings/chats when
 * a ledger is reachable, and relay ACKs back so senders can clear their outbox.
 */
class RelayEngine(
    private val selfId: String,
    private val store: RelayStore,
    private val ledger: LedgerGateway?,
    private val transports: MutableList<Transport> = mutableListOf(),
    private val log: (String) -> Unit = {},
) {

    private val seenEnvelopes = LinkedHashSet<String>()
    private var feedCursor: Long = 0L

    fun addTransport(transport: Transport) {
        synchronized(transports) {
            if (transports.none { it.id == transport.id }) transports += transport
        }
    }

    fun removeTransport(transport: Transport) {
        synchronized(transports) { transports.removeAll { it.id == transport.id } }
    }

    @Synchronized
    fun receive(envelope: MeshEnvelope, viaTransportId: String? = null): ReceiveResult {
        if (envelope.senderId == selfId) {
            return ReceiveResult(0, envelope.events.size + envelope.contents.size, false, 0)
        }
        if (!rememberEnvelope(envelope.envelopeId)) {
            return ReceiveResult(0, envelope.events.size + envelope.contents.size, false, 0)
        }
        return when (envelope.kind) {
            MeshKind.EVENTS -> receiveEvents(envelope, viaTransportId)
            MeshKind.ACK -> receiveAck(envelope, viaTransportId)
            MeshKind.CONTENT -> receiveContent(envelope, viaTransportId)
        }
    }

    private fun rememberEnvelope(envelopeId: String): Boolean {
        if (!seenEnvelopes.add(envelopeId)) return false
        if (seenEnvelopes.size > MAX_SEEN_ENVELOPES) {
            val iterator = seenEnvelopes.iterator()
            if (iterator.hasNext()) {
                iterator.next()
                iterator.remove()
            }
        }
        return true
    }

    private fun receiveEvents(envelope: MeshEnvelope, viaTransportId: String?): ReceiveResult {
        var fresh = 0
        var duplicates = 0
        for (event in envelope.events) {
            if (store.hasSeen(event.eventId)) {
                duplicates++
                continue
            }
            if (store.enqueue(event)) fresh++ else duplicates++
            store.markSeen(listOf(event.eventId))
        }

        var forwarded = false
        if (fresh > 0 && envelope.ttl > 1) {
            val next = envelope.withTtl(envelope.ttl - 1)
            forward(next, viaTransportId)
            forwarded = true
            log("relay $fresh event(s), ttl ${next.ttl}")
        }

        val uploaded = if (fresh > 0 && ledger?.available() == true) {
            pump().uploaded
        } else {
            0
        }
        return ReceiveResult(fresh, duplicates, forwarded, uploaded)
    }

    private fun receiveContent(envelope: MeshEnvelope, viaTransportId: String?): ReceiveResult {
        var fresh = 0
        var duplicates = 0
        for (item in envelope.contents) {
            if (store.hasSeenContent(item.id)) {
                duplicates++
                continue
            }
            if (store.enqueueContent(item)) fresh++ else duplicates++
            store.markContentSeen(listOf(item.id))
        }

        var forwarded = false
        if (fresh > 0 && envelope.ttl > 1) {
            val next = envelope.withTtl(envelope.ttl - 1)
            forward(next, viaTransportId)
            forwarded = true
            log("relay $fresh listing/chat item(s), ttl ${next.ttl}")
        }

        val uploaded = if (fresh > 0 && ledger?.available() == true) {
            pump().contentUploaded
        } else {
            0
        }
        return ReceiveResult(
            freshEvents = 0,
            duplicates = duplicates,
            forwarded = forwarded,
            uploaded = uploaded,
            freshContent = fresh,
        )
    }

    private fun receiveAck(envelope: MeshEnvelope, viaTransportId: String?): ReceiveResult {
        val ids = envelope.ackedEventIds
        val contentIds = envelope.ackedContentIds
        store.markSynced(ids)
        store.markContentSynced(contentIds)
        var forwarded = false
        if (envelope.ttl > 1) {
            forward(envelope.withTtl(envelope.ttl - 1), viaTransportId)
            forwarded = true
        }
        log("ack ${ids.size + contentIds.size} item(s)")
        return ReceiveResult(0, 0, forwarded, 0)
    }

    /** Uploads everything pending if a ledger is reachable, then broadcasts an ACK. */
    @Synchronized
    fun pump(): PumpResult {
        val gateway = ledger
        if (gateway == null || !gateway.available()) {
            return PumpResult(0, store.pendingCount() + store.pendingContentCount())
        }
        val pending = store.pending()
        val pendingContent = store.pendingContent()
        if (pending.isEmpty() && pendingContent.isEmpty()) return PumpResult(0, 0)

        val eventResult = if (pending.isEmpty()) {
            UploadResult(emptyList(), emptyList())
        } else {
            gateway.upload(pending)
        }
        val contentResult = if (pendingContent.isEmpty()) {
            UploadResult(emptyList(), emptyList())
        } else {
            gateway.uploadContent(pendingContent)
        }

        if (eventResult.accepted.isNotEmpty()) {
            store.markSynced(eventResult.accepted)
            store.markSeen(eventResult.accepted)
        }
        if (contentResult.accepted.isNotEmpty()) {
            store.markContentSynced(contentResult.accepted)
            store.markContentSeen(contentResult.accepted)
        }
        if (eventResult.accepted.isNotEmpty() || contentResult.accepted.isNotEmpty()) {
            val ack = MeshEnvelope.ack(
                selfId,
                eventResult.accepted,
                contentIds = contentResult.accepted,
            )
            forward(ack)
            log(
                "uploaded ${eventResult.accepted.size} event(s), " +
                    "${contentResult.accepted.size} listing/chat item(s), ack sent",
            )
        }
        val error = eventResult.error ?: contentResult.error
        if (error != null) log("upload error: $error")
        return PumpResult(
            uploaded = eventResult.accepted.size,
            pending = store.pendingCount() + store.pendingContentCount(),
            error = error,
            contentUploaded = contentResult.accepted.size,
        )
    }

    /** Sends the whole outbox over every available transport. */
    @Synchronized
    fun broadcastPending(): Int {
        var sent = 0
        val pending = store.pending()
        if (pending.isNotEmpty()) {
            sent += forward(MeshEnvelope.events(selfId, pending))
        }
        val pendingContent = store.pendingContent()
        if (pendingContent.isNotEmpty()) {
            sent += forward(MeshEnvelope.content(selfId, pendingContent))
        }
        return sent
    }

    /** Sends already-known listings/chats (for example after pulling the ledger feed). */
    @Synchronized
    fun broadcastContent(items: List<MeshContent>): Int {
        if (items.isEmpty()) return 0
        return forward(MeshEnvelope.content(selfId, items))
    }

    /**
     * Pulls listings/chats from the ledger (when internet is available) and
     * broadcasts unseen items to every mesh peer, so devices without a direct
     * internet link still receive them over Nearby/SMS.
     */
    @Synchronized
    fun pullContentFeed(): Int {
        val gateway = ledger ?: return 0
        if (!gateway.available()) return 0
        val feed = gateway.fetchContent(feedCursor) ?: return 0
        feedCursor = maxOf(feedCursor, feed.updatedAt)
        val fresh = feed.contents.filterNot { store.hasSeenContent(it.id) }
        if (fresh.isEmpty()) return 0
        fresh.forEach { store.markContentSeen(listOf(it.id)) }
        log("pulled ${fresh.size} listing/chat item(s) from ledger")
        return forward(MeshEnvelope.content(selfId, fresh))
    }

    private fun forward(envelope: MeshEnvelope, excludeTransportId: String? = null): Int {
        val peers = synchronized(transports) { transports.toList() }
        var sent = 0
        for (transport in peers) {
            if (excludeTransportId != null && transport.id == excludeTransportId) continue
            if (!transport.available()) continue
            sent += runCatching { transport.send(envelope) }
                .onFailure { log("${transport.id} send failed: ${it.message}") }
                .getOrDefault(0)
        }
        return sent
    }

    companion object {
        private const val MAX_SEEN_ENVELOPES = 4_096
    }
}
