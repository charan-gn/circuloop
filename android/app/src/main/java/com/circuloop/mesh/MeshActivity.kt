package com.circuloop.mesh

import android.Manifest
import android.content.ClipData
import android.content.ClipboardManager
import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import androidx.activity.result.contract.ActivityResultContracts
import androidx.appcompat.app.AppCompatActivity
import androidx.core.content.ContextCompat
import com.circuloop.R
import com.circuloop.databinding.ActivityMeshBinding

class MeshActivity : AppCompatActivity() {

    private lateinit var binding: ActivityMeshBinding
    private lateinit var runtime: MeshRuntime
    private var running = false

    private val permissionLauncher = registerForActivityResult(
        ActivityResultContracts.RequestMultiplePermissions()
    ) { grants ->
        val denied = grants.filterValues { !it }.keys
        if (denied.isNotEmpty()) log("Denied: ${denied.joinToString()}")
        startMesh()
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        binding = ActivityMeshBinding.inflate(layoutInflater)
        setContentView(binding.root)

        runtime = MeshRuntime.get(this)
        runtime.logSink = { line -> ui { log(line) } }

        binding.senderId.text = runtime.selfId
        binding.gatewayNumberInput.setText(SmsSettings.gatewayNumber(this).orEmpty())
        binding.startButton.setOnClickListener { ensurePermissions() }
        binding.stopButton.setOnClickListener { stopMesh() }
        binding.saveGatewayButton.setOnClickListener { saveGateway() }
        binding.broadcastButton.setOnClickListener { broadcastPending() }
        binding.syncButton.setOnClickListener { syncNow() }
        binding.copyButton.setOnClickListener { copyPending() }
        binding.relayButton.setOnClickListener { relayPasted() }
        binding.stopButton.isEnabled = false
        updateTransports()
        refreshPending()
    }

    override fun onDestroy() {
        if (running) runtime.stopNearby()
        runtime.logSink = null
        super.onDestroy()
    }

    private fun ensurePermissions() {
        val missing = meshPermissions().filter {
            ContextCompat.checkSelfPermission(this, it) != PackageManager.PERMISSION_GRANTED
        }
        if (missing.isEmpty()) startMesh() else permissionLauncher.launch(missing.toTypedArray())
    }

    private fun startMesh() {
        if (running) return
        running = true
        runtime.startNearby()
        binding.startButton.isEnabled = false
        binding.stopButton.isEnabled = true
        binding.status.text = "Mesh running as ${runtime.selfId}"
        binding.status.setTextColor(getColor(R.color.status_ok))
        updateTransports()
        Thread {
            val result = runtime.pump()
            val shared = runtime.pullContentFeed()
            ui {
                log(
                    "startup sync: ${result.uploaded} uploaded, ${result.pending} pending, " +
                        "$shared content link(s) shared"
                )
            }
        }.start()
    }

    private fun stopMesh() {
        if (!running) return
        runtime.stopNearby()
        running = false
        binding.startButton.isEnabled = true
        binding.stopButton.isEnabled = false
        binding.status.text = "Mesh stopped"
        binding.status.setTextColor(getColor(R.color.status_neutral))
        updateTransports()
    }

    private fun saveGateway() {
        try {
            val saved = SmsSettings.setGatewayNumber(
                this,
                binding.gatewayNumberInput.text.toString(),
            )
            binding.gatewayNumberInput.setText(saved.orEmpty())
            log(if (saved == null) "Gateway cleared" else "Gateway: $saved")
            updateTransports()
        } catch (error: IllegalArgumentException) {
            log(error.message ?: "Bad number")
        }
    }

    private fun broadcastPending() {
        val sent = runtime.broadcastPending()
        log("Sent queued envelope to $sent link(s)")
        refreshPending()
    }

    private fun syncNow() {
        binding.syncButton.isEnabled = false
        Thread {
            val result = runtime.pump()
            val shared = runtime.pullContentFeed()
            ui {
                log(
                    "Sync: ${result.uploaded} uploaded, ${result.contentUploaded} content uploaded, " +
                        "${result.pending} pending, $shared content link(s) shared" +
                        (result.error?.let { " · $it" } ?: "")
                )
                binding.syncButton.isEnabled = true
                refreshPending()
            }
        }.start()
    }

    private fun copyPending() {
        val pending = runtime.pending()
        val pendingContent = runtime.pendingContent()
        if (pending.isEmpty() && pendingContent.isEmpty()) {
            log("No queued events to copy")
            return
        }
        val text = if (pending.isNotEmpty()) {
            MeshEnvelope.events(runtime.selfId, pending).encode()
        } else {
            MeshEnvelope.content(runtime.selfId, pendingContent).encode()
        }
        val clipboard = getSystemService(ClipboardManager::class.java)
        clipboard.setPrimaryClip(ClipData.newPlainText("CircuLoop envelope", text))
        log(
            "Copied envelope with ${pending.size} event(s), " +
                "${pendingContent.size} listing/chat item(s)"
        )
    }

    private fun relayPasted() {
        val envelope = MeshEnvelope.parse(binding.envelopeInput.text.toString().trim())
        if (envelope == null) {
            log("Not a valid v2 or v1 envelope")
            return
        }
        val result = runtime.onEnvelope(envelope, "paste")
        log(
            "Pasted: ${result.freshEvents} event(s), ${result.freshContent} content(s) new, " +
                "${result.uploaded} uploaded"
        )
        binding.envelopeInput.text?.clear()
        refreshPending()
    }

    private fun updateTransports() {
        val smsReady = ContextCompat.checkSelfPermission(
            this,
            Manifest.permission.SEND_SMS,
        ) == PackageManager.PERMISSION_GRANTED &&
            SmsSettings.gatewayNumber(this) != null
        binding.transports.text =
            "nearby ${if (running && runtime.nearbyRunning()) "on" else "off"} · " +
                "sms ${if (smsReady) "ready" else "off"} · " +
                "internet ${if (runtime.ledgerReachable()) "on" else "off"}"
    }

    private fun refreshPending() {
        binding.status.post {
            val events = runtime.pendingCount()
            val content = runtime.pendingContentCount()
            binding.status.text = "$events event(s), $content listing/chat item(s) pending"
            binding.status.setTextColor(
                getColor(if (events + content == 0) R.color.status_ok else R.color.status_neutral)
            )
        }
    }

    private fun meshPermissions(): List<String> = buildList {
        add(Manifest.permission.SEND_SMS)
        add(Manifest.permission.RECEIVE_SMS)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            add(Manifest.permission.BLUETOOTH_SCAN)
            add(Manifest.permission.BLUETOOTH_ADVERTISE)
            add(Manifest.permission.BLUETOOTH_CONNECT)
        } else {
            add(Manifest.permission.ACCESS_FINE_LOCATION)
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            add(Manifest.permission.NEARBY_WIFI_DEVICES)
        }
    }

    private fun log(line: String) {
        binding.log.append(if (binding.log.text.isEmpty()) line else "\n$line")
    }

    private fun ui(block: () -> Unit) {
        runOnUiThread {
            if (!isFinishing && !isDestroyed) block()
        }
    }
}
