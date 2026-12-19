package com.circuloop.mesh

import com.circuloop.core.Event

/**
 * One envelope format, many links. Nearby, SMS and the internet all implement this.
 */
interface Transport {
    val id: String

    fun available(): Boolean

    /** Largest envelope this link can carry in one send; SMS is the smallest. */
    val maxPayload: Int

    fun start(onReceive: (MeshEnvelope, Transport) -> Unit, onLog: (String) -> Unit)

    fun stop()

    /** Returns the number of peers/chunks the envelope was handed to; 0 when unavailable. */
    fun send(envelope: MeshEnvelope): Int
}

interface RelayStore {
    fun hasSeen(eventId: String): Boolean
    fun markSeen(eventIds: Collection<String>)
    fun enqueue(event: Event): Boolean
    fun pending(): List<Event>
    fun markSynced(eventIds: Collection<String>)
    fun pendingCount(): Int

    // Listings and chat use the same durable relay queue. Default no-ops keep
    // older stores (and the event-only simulator) source compatible.
    fun hasSeenContent(contentId: String): Boolean = false
    fun markContentSeen(contentIds: Collection<String>) {}
    fun enqueueContent(content: MeshContent): Boolean = false
    fun pendingContent(): List<MeshContent> = emptyList()
    fun markContentSynced(contentIds: Collection<String>) {}
    fun pendingContentCount(): Int = pendingContent().size
}

data class ReceiveResult(
    val freshEvents: Int,
    val duplicates: Int,
    val forwarded: Boolean,
    val uploaded: Int,
    val freshContent: Int = 0,
)

data class PumpResult(
    val uploaded: Int,
    val pending: Int,
    val error: String? = null,
    val contentUploaded: Int = 0,
)

interface LedgerGateway {
    fun available(): Boolean
    fun upload(events: List<Event>): UploadResult

    fun uploadContent(items: List<MeshContent>): UploadResult =
        UploadResult(emptyList(), emptyList(), null)

    fun fetchContent(sinceMs: Long): ContentFeed? = null
}

data class ContentFeed(
    val updatedAt: Long,
    val contents: List<MeshContent>,
)

data class UploadResult(
    val accepted: List<String>,
    val rejected: List<String>,
    val error: String? = null,
)
