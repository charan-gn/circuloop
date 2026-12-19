package com.circuloop.mesh

import android.content.Context
import com.google.android.gms.nearby.Nearby
import com.google.android.gms.nearby.connection.AdvertisingOptions
import com.google.android.gms.nearby.connection.ConnectionInfo
import com.google.android.gms.nearby.connection.ConnectionLifecycleCallback
import com.google.android.gms.nearby.connection.ConnectionResolution
import com.google.android.gms.nearby.connection.ConnectionsClient
import com.google.android.gms.nearby.connection.DiscoveredEndpointInfo
import com.google.android.gms.nearby.connection.DiscoveryOptions
import com.google.android.gms.nearby.connection.EndpointDiscoveryCallback
import com.google.android.gms.nearby.connection.Payload
import com.google.android.gms.nearby.connection.PayloadCallback
import com.google.android.gms.nearby.connection.PayloadTransferUpdate
import com.google.android.gms.nearby.connection.Strategy
import java.util.UUID

/**
 * Nearby Connections (Bluetooth / WiFi Direct) link. The relay forwards the same
 * envelope it uses for SMS, so peers do not care which radio delivered it.
 */
class NearbyMeshTransport(
    context: Context,
    private val identity: String,
) : Transport {

    override val id: String = "nearby"
    override val maxPayload: Int = 32_000

    private val client: ConnectionsClient = Nearby.getConnectionsClient(context)
    private val endpoints = mutableSetOf<String>()
    private val connecting = mutableSetOf<String>()
    private var running = false
    private var onEnvelope: ((MeshEnvelope, Transport) -> Unit)? = null
    private var onLog: ((String) -> Unit)? = null

    private val payloadCallback = object : PayloadCallback() {
        override fun onPayloadReceived(endpointId: String, payload: Payload) {
            val bytes = payload.asBytes() ?: return
            val envelope = MeshEnvelope.parse(String(bytes, Charsets.UTF_8)) ?: return
            onEnvelope?.invoke(envelope, this@NearbyMeshTransport)
        }

        override fun onPayloadTransferUpdate(
            endpointId: String,
            update: PayloadTransferUpdate,
        ) = Unit
    }

    private val connectionCallback = object : ConnectionLifecycleCallback() {
        override fun onConnectionInitiated(endpointId: String, info: ConnectionInfo) {
            client.acceptConnection(endpointId, payloadCallback)
            onLog?.invoke("connecting to ${info.endpointName}")
        }

        override fun onConnectionResult(endpointId: String, result: ConnectionResolution) {
            synchronized(connecting) { connecting -= endpointId }
            if (result.status.isSuccess) {
                synchronized(endpoints) { endpoints += endpointId }
                onLog?.invoke("connected (${peerCount()} peer(s))")
            } else {
                onLog?.invoke("connection failed: ${result.status.statusMessage}")
            }
        }

        override fun onDisconnected(endpointId: String) {
            synchronized(endpoints) { endpoints -= endpointId }
            synchronized(connecting) { connecting -= endpointId }
            onLog?.invoke("disconnected (${peerCount()} peer(s))")
        }
    }

    private val discoveryCallback = object : EndpointDiscoveryCallback() {
        override fun onEndpointFound(endpointId: String, info: DiscoveredEndpointInfo) {
            val shouldConnect = synchronized(endpoints) {
                synchronized(connecting) {
                    endpointId !in endpoints && connecting.add(endpointId)
                }
            }
            if (!shouldConnect) return
            client.requestConnection(identity, endpointId, connectionCallback)
                .addOnFailureListener {
                    synchronized(connecting) { connecting -= endpointId }
                    onLog?.invoke("request failed: ${it.message}")
                }
        }

        override fun onEndpointLost(endpointId: String) = Unit
    }

    private fun peerCount(): Int = synchronized(endpoints) { endpoints.size }

    override fun available(): Boolean = running

    override fun start(
        onReceive: (MeshEnvelope, Transport) -> Unit,
        onLog: (String) -> Unit,
    ) {
        if (running) return
        onEnvelope = onReceive
        this.onLog = onLog

        val strategy = Strategy.P2P_CLUSTER // Bluetooth + WiFi Direct, multi-peer mesh
        try {
            client.startAdvertising(
                identity,
                SERVICE_ID,
                connectionCallback,
                AdvertisingOptions.Builder().setStrategy(strategy).build(),
            )
                .addOnSuccessListener { onLog("advertising as $identity") }
                .addOnFailureListener { onLog("advertise failed: ${it.message}") }
            client.startDiscovery(
                SERVICE_ID,
                discoveryCallback,
                DiscoveryOptions.Builder().setStrategy(strategy).build(),
            ).addOnFailureListener { onLog("discovery failed: ${it.message}") }
            running = true
            onLog("nearby started (Bluetooth + WiFi Direct)")
        } catch (error: Exception) {
            onLog("nearby failed: ${error.message}")
        }
    }

    override fun stop() {
        if (!running) return
        running = false
        client.stopAdvertising()
        client.stopDiscovery()
        client.stopAllEndpoints()
        synchronized(endpoints) { endpoints.clear() }
        synchronized(connecting) { connecting.clear() }
        onLog?.invoke("nearby stopped")
    }

    override fun send(envelope: MeshEnvelope): Int {
        if (!running) return 0
        val peers = synchronized(endpoints) { endpoints.toList() }
        if (peers.isEmpty()) return 0
        val parts = split(envelope)
        var sent = 0
        return try {
            for (part in parts) {
                val payload = Payload.fromBytes(part.encode().toByteArray(Charsets.UTF_8))
                client.sendPayload(peers, payload)
                    .addOnFailureListener { onLog?.invoke("send failed: ${it.message}") }
                sent += peers.size
            }
            sent
        } catch (error: Exception) {
            onLog?.invoke("send failed: ${error.message}")
            sent
        }
    }

    /** Nearby rejects payloads above [maxPayload]; split big event/content batches. */
    private fun split(envelope: MeshEnvelope): List<MeshEnvelope> {
        if (envelope.byteSize() <= maxPayload) return listOf(envelope)
        return when (envelope.kind) {
            MeshKind.EVENTS -> pack(envelope.events) { group ->
                envelope.copy(envelopeId = UUID.randomUUID().toString(), events = group)
            }
            MeshKind.CONTENT -> pack(envelope.contents) { group ->
                envelope.copy(envelopeId = UUID.randomUUID().toString(), contents = group)
            }
            MeshKind.ACK -> listOf(envelope)
        }.ifEmpty { listOf(envelope) }
    }

    private fun <T> pack(items: List<T>, wrap: (List<T>) -> MeshEnvelope): List<MeshEnvelope> {
        if (items.isEmpty()) return emptyList()
        val parts = mutableListOf<MeshEnvelope>()
        val current = mutableListOf<T>()
        for (item in items) {
            current += item
            val candidate = wrap(current.toList())
            if (current.size > 1 && candidate.byteSize() > maxPayload) {
                current.removeAt(current.lastIndex)
                parts += wrap(current.toList())
                current.clear()
                current += item
            }
        }
        if (current.isNotEmpty()) parts += wrap(current.toList())
        return parts
    }

    companion object {
        private const val SERVICE_ID = "com.circuloop.mesh"
    }
}
