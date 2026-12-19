package com.circuloop.mesh

import android.content.Context
import android.net.ConnectivityManager
import android.net.Network
import android.util.Log
import com.circuloop.core.Event
import com.circuloop.data.SyncStore
import java.util.UUID

/**
 * Process-wide relay. The SMS receiver and the Mesh screen share this instance so
 * a chunked envelope can arrive while the activity is closed.
 */
class MeshRuntime private constructor(context: Context) {

    private val app = context.applicationContext
    private val prefs = app.getSharedPreferences("circuloop_mesh", Context.MODE_PRIVATE)
    private val store = SyncStore(app)
    private val sms = SmsTransport(app)
    private val ledger = HttpLedgerGateway(app)

    val selfId: String = prefs.getString("senderId", null)
        ?: "phone-${UUID.randomUUID().toString().take(8)}".also {
            prefs.edit().putString("senderId", it).apply()
        }

    private val engine = RelayEngine(selfId, store, ledger, mutableListOf(sms)) { line -> log(line) }

    @Volatile
    private var nearby: NearbyMeshTransport? = null

    @Volatile
    var logSink: ((String) -> Unit)? = null

    init {
        sms.start({ _, _ -> }, { line -> log(line) })
        runCatching {
            app.getSystemService(ConnectivityManager::class.java)?.registerDefaultNetworkCallback(
                object : ConnectivityManager.NetworkCallback() {
                    override fun onAvailable(network: Network) {
                        Thread {
                            pullContentFeed()
                            pump()
                        }.start()
                    }
                }
            )
        }.onFailure { log("network callback unavailable: ${it.message}") }
    }

    fun onEnvelope(
        envelope: MeshEnvelope,
        viaId: String,
        replyTo: String? = null,
    ): ReceiveResult {
        if (replyTo != null) sms.replyTo = replyTo
        val result = engine.receive(
            envelope,
            viaTransportId = viaId.takeIf { it != "paste" && it != "manual" },
        )
        log(
            "$viaId: ${result.freshEvents} event(s), ${result.freshContent} content(s) new, " +
                "${result.duplicates} dup, ${result.uploaded} uploaded"
        )
        return result
    }

    fun pump(): PumpResult = engine.pump()

    /** Pulls listings/chats from the ledger and rebroadcasts them over the mesh. */
    fun pullContentFeed(): Int = engine.pullContentFeed()

    fun ledgerReachable(): Boolean = ledger.available()

    fun broadcastPending(): Int = engine.broadcastPending()

    fun pending(): List<Event> = store.pending()

    fun pendingCount(): Int = store.pendingCount()

    fun pendingContent(): List<MeshContent> = store.pendingContent()

    fun pendingContentCount(): Int = store.pendingContentCount()

    /** Starts the Nearby (Bluetooth/Wi-Fi Direct) transport for this process. */
    @Synchronized
    fun startNearby(): Boolean {
        if (nearby != null) return true
        val transport = NearbyMeshTransport(app, selfId)
        nearby = transport
        register(transport)
        return transport.available()
    }

    @Synchronized
    fun stopNearby() {
        nearby?.let { unregister(it) }
        nearby = null
    }

    fun nearbyRunning(): Boolean = nearby?.available() == true

    fun register(transport: Transport) {
        engine.addTransport(transport)
        transport.start(
            { envelope, via -> onEnvelope(envelope, via.id) },
            { line -> log("${transport.id}: $line") },
        )
    }

    fun unregister(transport: Transport) {
        transport.stop()
        engine.removeTransport(transport)
    }

    private fun log(line: String) {
        Log.i("CircuLoopMesh", line)
        logSink?.invoke(line)
    }

    companion object {
        @Volatile
        private var instance: MeshRuntime? = null

        fun get(context: Context): MeshRuntime =
            instance ?: synchronized(this) {
                instance ?: MeshRuntime(context.applicationContext).also { instance = it }
            }
    }
}
