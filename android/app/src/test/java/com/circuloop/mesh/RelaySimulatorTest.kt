package com.circuloop.mesh

import com.circuloop.core.Event
import com.circuloop.core.Signer
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test
import kotlin.random.Random

/**
 * JVM proof of the relay: virtual nodes, fake radio/SMS links with loss and
 * reordering, and an idempotent fake ledger. No Android classes are involved.
 */
class RelaySimulatorTest {

    private val batchId = "22222222-2222-4222-8222-222222222222"

    private object SignerA : Signer {
        override val actorId = "farmer:aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa"
        override fun sign(bytes: ByteArray): ByteArray = byteArrayOf(1)
    }

    private fun events(): List<Event> {
        val register = Event.create(
            batchId = batchId,
            type = "REGISTER",
            data = mapOf("crop" to "wheat", "grade" to "A", "weightKg" to 100),
            signer = SignerA,
            ts = 1_000,
            prevHash = "",
        )
        val tamper = Event.create(
            batchId = batchId,
            type = "TAMPER",
            data = mapOf("kind" to "light", "detail" to "lid opened"),
            signer = SignerA,
            ts = 2_000,
            prevHash = register.hash,
        )
        val gps = Event.create(
            batchId = batchId,
            type = "GPS",
            data = mapOf("accuracyM" to 5),
            signer = SignerA,
            ts = 3_000,
            lat = "17.385044",
            lon = "78.486671",
            prevHash = tamper.hash,
        )
        return listOf(register, tamper, gps)
    }

    private class SimStore : RelayStore {
        val outbox = LinkedHashMap<String, Event>()
        val seen = mutableSetOf<String>()
        val synced = mutableSetOf<String>()
        val contentOutbox = LinkedHashMap<String, MeshContent>()
        val seenContent = mutableSetOf<String>()
        val syncedContent = mutableSetOf<String>()

        override fun hasSeen(eventId: String) = eventId in seen
        override fun markSeen(eventIds: Collection<String>) {
            seen += eventIds
        }

        override fun enqueue(event: Event): Boolean =
            outbox.putIfAbsent(event.eventId, event) == null

        override fun pending(): List<Event> =
            outbox.values.filter { it.eventId !in synced }.sortedBy { it.ts }

        override fun markSynced(eventIds: Collection<String>) {
            eventIds.forEach { if (it in outbox) synced += it }
        }

        override fun pendingCount(): Int = pending().size

        override fun hasSeenContent(contentId: String) = contentId in seenContent
        override fun markContentSeen(contentIds: Collection<String>) {
            seenContent += contentIds
        }

        override fun enqueueContent(content: MeshContent): Boolean =
            contentOutbox.putIfAbsent(content.id, content) == null

        override fun pendingContent(): List<MeshContent> =
            contentOutbox.values.filter { it.id !in syncedContent }.sortedBy { it.ts }

        override fun markContentSynced(contentIds: Collection<String>) {
            contentIds.forEach { if (it in contentOutbox) syncedContent += it }
        }

        override fun pendingContentCount(): Int = pendingContent().size
    }

    private class FakeLedger : LedgerGateway {
        val events = LinkedHashMap<String, Event>()
        private val byBatch = mutableMapOf<String, MutableList<Event>>()
        val listings = LinkedHashMap<String, MeshContent.Listing>()
        val chats = LinkedHashMap<String, MeshContent.Chat>()
        var online = true

        override fun available(): Boolean = online

        override fun upload(events: List<Event>): UploadResult {
            if (!online) return UploadResult(emptyList(), events.map { it.eventId }, "offline")
            val accepted = mutableListOf<String>()
            val rejected = mutableListOf<String>()
            for (event in events.sortedWith(compareBy({ it.ts }, { it.eventId }))) {
                if (this.events.containsKey(event.eventId)) {
                    accepted += event.eventId
                    continue
                }
                val head = byBatch[event.batchId]?.lastOrNull()?.hash.orEmpty()
                val canAppend = if (head.isEmpty()) {
                    event.prevHash.isEmpty() &&
                        (event.type == "REGISTER" ||
                            (event.batchId == "market" && event.type == "PRICE"))
                } else {
                    event.type != "REGISTER" && event.prevHash == head
                }
                if (!canAppend) {
                    rejected += event.eventId
                    continue
                }
                this.events[event.eventId] = event
                byBatch.getOrPut(event.batchId) { mutableListOf() } += event
                accepted += event.eventId
            }
            return UploadResult(accepted, rejected)
        }

        override fun uploadContent(items: List<MeshContent>): UploadResult {
            if (!online) return UploadResult(emptyList(), items.map { it.id }, "offline")
            val accepted = mutableListOf<String>()
            val rejected = mutableListOf<String>()
            for (item in items) {
                when (item) {
                    is MeshContent.Listing -> {
                        listings.putIfAbsent(item.listingId, item)
                        accepted += item.listingId
                    }
                    is MeshContent.Chat -> {
                        if (item.listingId !in listings) {
                            rejected += item.messageId
                        } else {
                            chats.putIfAbsent(item.messageId, item)
                            accepted += item.messageId
                        }
                    }
                }
            }
            return UploadResult(accepted, rejected)
        }
    }

    private class SimNetwork {
        private data class Radio(val from: String, val to: String, val envelope: MeshEnvelope)
        private data class Sms(
            val from: String,
            val to: String,
            val chunk: String,
            val deliverAt: Long,
        )

        val engines = mutableMapOf<String, RelayEngine>()
        val stores = mutableMapOf<String, SimStore>()
        val transports = mutableMapOf<String, Transport>()
        val smsTransports = mutableMapOf<String, SimSmsTransport>()
        val numbers = mutableMapOf<String, String>()
        val nodeByNumber = mutableMapOf<String, String>()
        private val links = mutableMapOf<String, MutableSet<String>>()
        private val inboxes = mutableMapOf<String, SmsReassembler>()
        private val radioQueue = ArrayDeque<Radio>()
        private val smsQueue = ArrayDeque<Sms>()

        var radioLoss: (String, String) -> Boolean = { _, _ -> false }
        var smsLoss: (String, String, String) -> Boolean = { _, _, _ -> false }
        var shuffleSms = false
        var smsDelay = 0L
        private var clock = 0L

        fun add(node: String, engine: RelayEngine, store: SimStore, transport: Transport) {
            engines[node] = engine
            stores[node] = store
            transports[node] = transport
            inboxes[node] = SmsReassembler()
        }

        fun addSms(node: String, number: String, transport: SimSmsTransport) {
            numbers[node] = number
            nodeByNumber[number] = node
            smsTransports[node] = transport
        }

        fun connectRadio(first: String, second: String) {
            links.getOrPut(first) { mutableSetOf() } += second
            links.getOrPut(second) { mutableSetOf() } += first
        }

        fun radioSend(from: String, envelope: MeshEnvelope) {
            links[from].orEmpty().forEach { to ->
                if (!radioLoss(from, to)) radioQueue.addLast(Radio(from, to, envelope))
            }
        }

        fun smsSend(from: String, to: String, chunks: List<String>) {
            val target = nodeByNumber[to] ?: return
            chunks.forEach { chunk ->
                if (!smsLoss(from, target, chunk)) {
                    smsQueue.addLast(Sms(from, target, chunk, clock + smsDelay))
                }
            }
        }

        fun deliverAll(maxSteps: Int = 5_000) {
            var steps = 0
            while ((radioQueue.isNotEmpty() || smsQueue.isNotEmpty()) && steps++ < maxSteps) {
                clock++
                if (radioQueue.isNotEmpty()) {
                    val next = radioQueue.removeFirst()
                    engines.getValue(next.to).receive(next.envelope)
                    continue
                }
                val due = smsQueue.filter { it.deliverAt <= clock }
                if (due.isEmpty()) continue
                smsQueue.removeAll(due.toSet())
                val ordered = if (shuffleSms) due.shuffled(Random(steps)) else due
                for (sms in ordered) {
                    val envelope = inboxes.getValue(sms.to).accept(sms.chunk, steps.toLong())
                        ?: continue
                    smsTransports[sms.to]?.replyTo = numbers[sms.from]
                    engines.getValue(sms.to).receive(envelope)
                }
            }
            check(steps < maxSteps) { "simulation did not settle" }
        }
    }

    private class SimRadio(
        private val node: String,
        private val network: SimNetwork,
    ) : Transport {
        override val id = "radio-$node"
        override val maxPayload = 32_000
        override fun available() = true
        override fun start(onReceive: (MeshEnvelope, Transport) -> Unit, onLog: (String) -> Unit) = Unit
        override fun stop() = Unit
        override fun send(envelope: MeshEnvelope): Int {
            network.radioSend(node, envelope)
            return 1
        }
    }

    private class SimSmsTransport(
        private val node: String,
        private val network: SimNetwork,
        private val gateway: String?,
    ) : Transport {
        override val id = "sms-$node"
        override val maxPayload = 160
        @Volatile
        var replyTo: String? = null

        override fun available() = gateway != null || replyTo != null
        override fun start(onReceive: (MeshEnvelope, Transport) -> Unit, onLog: (String) -> Unit) = Unit
        override fun stop() = Unit

        override fun send(envelope: MeshEnvelope): Int {
            val filtered = SmsPolicy.filter(envelope).let { filtered ->
                when {
                    filtered.kind == MeshKind.EVENTS && filtered.events.size > 4 ->
                        filtered.copy(events = filtered.events.take(4))
                    filtered.kind == MeshKind.CONTENT && filtered.contents.size > 4 ->
                        filtered.copy(contents = filtered.contents.take(4))
                    else -> filtered
                }
            }
            if (filtered.isEmpty()) return 0
            val destination = if (envelope.kind == MeshKind.ACK) {
                replyTo ?: gateway
            } else {
                gateway
            } ?: return 0
            val chunks = SmsCodec.chunks(filtered)
            network.smsSend(node, destination, chunks)
            return chunks.size
        }
    }

    private fun radioNode(
        network: SimNetwork,
        name: String,
        ledger: LedgerGateway? = null,
    ): Pair<RelayEngine, SimStore> {
        val store = SimStore()
        val transport = SimRadio(name, network)
        val engine = RelayEngine(name, store, ledger, mutableListOf(transport))
        network.add(name, engine, store, transport)
        return engine to store
    }

    @Test
    fun `sms radio only node reaches the ledger through an internet gateway`() {
        val network = SimNetwork()
        val ledger = FakeLedger()
        val storeA = SimStore()
        val smsA = SimSmsTransport("A", network, "+910000000002")
        val engineA = RelayEngine("A", storeA, null, mutableListOf(smsA))
        network.add("A", engineA, storeA, smsA)
        network.addSms("A", "+910000000001", smsA)

        val storeB = SimStore()
        val smsB = SimSmsTransport("B", network, null)
        val engineB = RelayEngine("B", storeB, ledger, mutableListOf(smsB))
        network.add("B", engineB, storeB, smsB)
        network.addSms("B", "+910000000002", smsB)

        events().forEach { storeA.enqueue(it) }
        engineA.broadcastPending()
        network.deliverAll()

        assertEquals(2, ledger.events.size) // REGISTER + TAMPER; GPS never goes over SMS
        assertEquals(0, storeB.pendingCount())
        assertEquals(1, storeA.pendingCount()) // GPS stays for Nearby/internet
        assertEquals(0, ledger.events.values.count { it.type == "GPS" })
    }

    @Test
    fun `sms chunks survive loss and reordering`() {
        val network = SimNetwork()
        network.shuffleSms = true
        network.smsDelay = 3
        val ledger = FakeLedger()
        val storeA = SimStore()
        val smsA = SimSmsTransport("A", network, "+910000000002")
        val engineA = RelayEngine("A", storeA, null, mutableListOf(smsA))
        network.add("A", engineA, storeA, smsA)
        network.addSms("A", "+910000000001", smsA)

        val storeB = SimStore()
        val smsB = SimSmsTransport("B", network, null)
        val engineB = RelayEngine("B", storeB, ledger, mutableListOf(smsB))
        network.add("B", engineB, storeB, smsB)
        network.addSms("B", "+910000000002", smsB)

        events().forEach { storeA.enqueue(it) }
        var dropped = true
        network.smsLoss = { _, _, chunk ->
            if (dropped && chunk.contains("|1/")) {
                dropped = false
                true
            } else {
                false
            }
        }
        engineA.broadcastPending()
        network.deliverAll()
        assertEquals(0, ledger.events.size)

        engineA.broadcastPending()
        network.deliverAll()
        assertEquals(2, ledger.events.size)
        assertEquals(0, storeB.pendingCount())
        assertTrue(storeA.pendingCount() <= 1)
    }

    @Test
    fun `multi hop radio relay reaches the gateway and ack clears the sender`() {
        val network = SimNetwork()
        val ledger = FakeLedger()
        val (engineA, storeA) = radioNode(network, "A")
        val (engineB, storeB) = radioNode(network, "B")
        val (engineC, storeC) = radioNode(network, "C", ledger)
        network.connectRadio("A", "B")
        network.connectRadio("B", "C")

        events().forEach { storeA.enqueue(it) }
        engineA.broadcastPending()
        network.deliverAll()

        assertEquals(3, ledger.events.size)
        assertEquals(0, storeA.pendingCount())
        assertEquals(0, storeB.pendingCount())
        assertEquals(0, storeC.pendingCount())
        assertEquals(3, ledger.events.values.map { it.type }.toSet().size)
    }

    @Test
    fun `duplicate envelopes do not double append`() {
        val network = SimNetwork()
        val ledger = FakeLedger()
        val (engineA, storeA) = radioNode(network, "A")
        radioNode(network, "B")
        radioNode(network, "C", ledger)
        network.connectRadio("A", "B")
        network.connectRadio("B", "C")

        events().forEach { storeA.enqueue(it) }
        val envelope = MeshEnvelope.events("A", storeA.pending())
        network.radioSend("A", envelope)
        network.radioSend("A", envelope)
        network.deliverAll()

        assertEquals(3, ledger.events.size)
        assertEquals(0, storeA.pendingCount())
    }

    @Test
    fun `an ack does not hide a later event`() {
        val store = SimStore()
        val engine = RelayEngine("A", store, null, mutableListOf())
        val event = events().first()

        engine.receive(MeshEnvelope.ack("B", listOf(event.eventId)))
        assertEquals(0, store.pendingCount())

        engine.receive(MeshEnvelope.events("B", listOf(event)))
        assertEquals(1, store.pendingCount())
    }

    @Test
    fun `ttl stops forwarding before the gateway`() {
        val network = SimNetwork()
        val ledger = FakeLedger()
        val (engineA, storeA) = radioNode(network, "A")
        val (engineB, storeB) = radioNode(network, "B")
        radioNode(network, "C", ledger)
        network.connectRadio("A", "B")
        network.connectRadio("B", "C")

        events().forEach { storeA.enqueue(it) }
        val envelope = MeshEnvelope.events("A", storeA.pending(), ttl = 1)
        network.radioSend("A", envelope)
        network.deliverAll()

        assertEquals(0, ledger.events.size)
        assertEquals(3, storeB.pendingCount())
        assertEquals(3, storeA.pendingCount())
    }

    private fun listing(): MeshContent.Listing = MeshContent.Listing(
        listingId = "44444444-4444-4444-8444-444444444441",
        lotId = "44444444-4444-4444-8444-444444444442",
        material = "ewaste",
        condition = "reusable",
        weightKg = 8,
        note = "Old laptop",
        lat = "17.385044",
        lon = "78.486671",
        ownerId = "generator:aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa",
        actorName = "Asha",
        ts = 5_000,
    )

    private fun chat(listingId: String): MeshContent.Chat = MeshContent.Chat(
        messageId = "44444444-4444-4444-8444-444444444443",
        listingId = listingId,
        senderId = "collector:bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb",
        senderName = "Ravi",
        body = "I can pick this up this evening.",
        ts = 6_000,
    )

    @Test
    fun `listing and per-listing chat relay through multi hop radio and upload once`() {
        val network = SimNetwork()
        val ledger = FakeLedger()
        val (engineA, storeA) = radioNode(network, "A")
        val (_, storeB) = radioNode(network, "B")
        val (_, storeC) = radioNode(network, "C", ledger)
        network.connectRadio("A", "B")
        network.connectRadio("B", "C")
        // C also has another path; duplicates must not double upload.
        network.connectRadio("A", "C")

        val listing = listing()
        val chat = chat(listing.listingId)
        storeA.enqueueContent(listing)
        storeA.enqueueContent(chat)
        engineA.broadcastPending()
        network.deliverAll()

        assertEquals(setOf(listing), ledger.listings.values.toSet())
        assertEquals(setOf(chat), ledger.chats.values.toSet())
        assertEquals(0, storeA.pendingContentCount())
        assertEquals(0, storeB.pendingContentCount())
        assertEquals(0, storeC.pendingContentCount())
    }

    @Test
    fun `offline listing relay queues at the next node until internet returns`() {
        val network = SimNetwork()
        val ledger = FakeLedger().apply { online = false }
        val (engineA, storeA) = radioNode(network, "A")
        val (_, storeB) = radioNode(network, "B")
        val (engineC, storeC) = radioNode(network, "C", ledger)
        network.connectRadio("A", "B")
        network.connectRadio("B", "C")

        val listing = listing()
        storeA.enqueueContent(listing)
        engineA.broadcastPending()
        network.deliverAll()

        assertEquals(0, ledger.listings.size)
        assertEquals(1, storeC.pendingContentCount())
        assertEquals(1, storeA.pendingContentCount())
        assertEquals(1, storeB.pendingContentCount())

        ledger.online = true
        val result = engineC.pump()
        assertEquals(1, result.contentUploaded)
        assertEquals(setOf(listing), ledger.listings.values.toSet())
        assertEquals(0, storeC.pendingContentCount())
        assertEquals(0, storeA.pendingContentCount())
        assertEquals(0, storeB.pendingContentCount())
    }

    @Test
    fun `listing and chat travel over sms when no internet is near`() {
        val network = SimNetwork()
        val ledger = FakeLedger()
        val storeA = SimStore()
        val smsA = SimSmsTransport("A", network, "+910000000002")
        val engineA = RelayEngine("A", storeA, null, mutableListOf(smsA))
        network.add("A", engineA, storeA, smsA)
        network.addSms("A", "+910000000001", smsA)

        val storeB = SimStore()
        val smsB = SimSmsTransport("B", network, null)
        val engineB = RelayEngine("B", storeB, ledger, mutableListOf(smsB))
        network.add("B", engineB, storeB, smsB)
        network.addSms("B", "+910000000002", smsB)

        val listing = listing()
        val chat = chat(listing.listingId)
        storeA.enqueueContent(listing)
        engineA.broadcastPending()
        network.deliverAll()
        assertEquals(setOf(listing), ledger.listings.values.toSet())
        assertEquals(0, ledger.chats.size) // chat sent before B had the listing

        storeA.enqueueContent(chat)
        engineA.broadcastPending()
        network.deliverAll()
        assertEquals(setOf(chat), ledger.chats.values.toSet())
        assertEquals(0, storeA.pendingContentCount())
        assertEquals(0, storeB.pendingContentCount())
    }

    @Test
    fun `content feed pull broadcasts listings to peers without internet`() {
        val network = SimNetwork()
        val ledger = FakeLedger()
        val listing = listing()
        ledger.listings[listing.listingId] = listing
        val chat = chat(listing.listingId)
        ledger.chats[chat.messageId] = chat
        var feedCursor = 0L
        val feedGateway = object : LedgerGateway by ledger {
            override fun fetchContent(sinceMs: Long): ContentFeed? {
                val items = mutableListOf<MeshContent>()
                items += ledger.listings.values.filter { it.ts > sinceMs }
                items += ledger.chats.values.filter { it.ts > sinceMs }
                feedCursor = maxOf(sinceMs, items.maxOfOrNull { it.ts } ?: sinceMs)
                return ContentFeed(feedCursor, items)
            }
        }
        val (engineA, storeA) = radioNode(network, "A", feedGateway)
        val (engineB, storeB) = radioNode(network, "B")
        network.connectRadio("A", "B")

        engineA.pullContentFeed()
        network.deliverAll()

        assertEquals(2, storeB.pendingContentCount())
        assertEquals(1, storeB.pendingContent().count { it is MeshContent.Listing })
        assertEquals(1, storeB.pendingContent().count { it is MeshContent.Chat })
        assertEquals(0, storeA.pendingContentCount())
        assertTrue(storeA.hasSeenContent(listing.listingId))
        // Pulling again is a no-op at the ledger cursor.
        assertEquals(0, engineA.pullContentFeed())
    }
}
