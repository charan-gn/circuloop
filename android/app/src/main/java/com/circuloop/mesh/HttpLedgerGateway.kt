package com.circuloop.mesh

import android.content.Context
import android.net.ConnectivityManager
import android.net.NetworkCapabilities
import com.circuloop.core.Event
import com.circuloop.data.LedgerApi
import com.circuloop.data.LedgerException
import com.circuloop.data.SyncPlanner
import com.circuloop.net.LedgerSettings
import java.io.IOException

/**
 * Internet transport. Uploads whatever is in the outbox to the ledger; the
 * ledger treats a repeated eventId as a success, so retries are safe.
 */
class HttpLedgerGateway(context: Context) : LedgerGateway {

    private val app = context.applicationContext

    override fun available(): Boolean {
        val base = LedgerSettings.baseUrl(app)
        if (base.startsWith("http://127.0.0.1") || base.startsWith("http://localhost")) {
            return true // adb reverse works without a validated network
        }
        val manager = app.getSystemService(ConnectivityManager::class.java) ?: return false
        val network = manager.activeNetwork ?: return false
        val capabilities = manager.getNetworkCapabilities(network) ?: return false
        return capabilities.hasCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET) ||
            capabilities.hasTransport(NetworkCapabilities.TRANSPORT_WIFI) ||
            capabilities.hasTransport(NetworkCapabilities.TRANSPORT_ETHERNET) ||
            capabilities.hasTransport(NetworkCapabilities.TRANSPORT_CELLULAR) ||
            capabilities.hasTransport(NetworkCapabilities.TRANSPORT_VPN)
    }

    override fun upload(events: List<Event>): UploadResult {
        val api = LedgerApi(LedgerSettings.baseUrl(app))
        val accepted = mutableListOf<String>()
        val rejected = mutableListOf<String>()
        var error: String? = null

        for ((batchId, group) in events.groupBy { it.batchId }) {
            var server = try {
                api.fetchBatch(batchId)
            } catch (failure: IOException) {
                error = failure.message
                rejected += group.map { it.eventId }
                continue
            }
            var head = server?.head.orEmpty()
            var ids = server?.eventIds ?: emptySet()

            group.filter { it.eventId in ids }.forEach { accepted += it.eventId }
            for (event in SyncPlanner.order(group, ids, head)) {
                if (event.eventId in ids) {
                    accepted += event.eventId
                    continue
                }
                if (!canAppend(event, head)) {
                    val refreshed = try {
                        api.fetchBatch(batchId)
                    } catch (failure: IOException) {
                        null
                    }
                    if (refreshed != null) {
                        head = refreshed.head
                        ids = refreshed.eventIds
                    }
                    if (event.eventId in ids) {
                        accepted += event.eventId
                        continue
                    }
                    if (!canAppend(event, head)) {
                        rejected += event.eventId
                        error = "prev_mismatch"
                        continue
                    }
                }

                try {
                    head = api.postEvent(event)
                    ids = ids + event.eventId
                    accepted += event.eventId
                } catch (failure: LedgerException) {
                    rejected += event.eventId
                    error = "${failure.code}: ${failure.detail}"
                    if (failure.status == 409 && failure.head != null) head = failure.head
                    if (failure.status == 422 || failure.status == 400) {
                        // A bad signature/hash/actor will not fix itself.
                        continue
                    }
                } catch (failure: IOException) {
                    rejected += event.eventId
                    error = failure.message
                    break
                }
            }
        }
        return UploadResult(accepted, rejected, error)
    }

    override fun uploadContent(items: List<MeshContent>): UploadResult {
        if (items.isEmpty()) return UploadResult(emptyList(), emptyList())
        val listings = items.filterIsInstance<MeshContent.Listing>().map { it.toLedgerJson() }
        val chats = items.filterIsInstance<MeshContent.Chat>().map { it.toLedgerJson() }
        return try {
            val response = LedgerApi(LedgerSettings.baseUrl(app)).postMeshRelay(listings, chats)
            val accepted = mutableListOf<String>()
            val rejected = mutableListOf<String>()
            response.optJSONArray("acceptedListings")?.let { array ->
                for (index in 0 until array.length()) {
                    array.optString(index).takeIf { it.isNotEmpty() }?.let(accepted::add)
                }
            }
            response.optJSONArray("acceptedChats")?.let { array ->
                for (index in 0 until array.length()) {
                    array.optString(index).takeIf { it.isNotEmpty() }?.let(accepted::add)
                }
            }
            response.optJSONArray("rejected")?.let { array ->
                for (index in 0 until array.length()) {
                    val item = array.optJSONObject(index) ?: continue
                    item.optString("id").takeIf { it.isNotEmpty() }?.let(rejected::add)
                }
            }
            UploadResult(accepted, rejected, null)
        } catch (failure: IOException) {
            UploadResult(emptyList(), items.map { it.id }, failure.message ?: "network error")
        } catch (failure: Exception) {
            UploadResult(emptyList(), items.map { it.id }, failure.message ?: "relay failed")
        }
    }

    override fun fetchContent(sinceMs: Long): ContentFeed? {
        if (!available()) return null
        return try {
            val response = LedgerApi(LedgerSettings.baseUrl(app))
                .fetchMeshFeed(sinceMs.coerceAtLeast(0L))
            val contents = mutableListOf<MeshContent>()
            response.optJSONArray("listings")?.let { array ->
                for (index in 0 until array.length()) {
                    val item = array.optJSONObject(index) ?: continue
                    MeshContent.fromJson(item)?.let(contents::add)
                }
            }
            response.optJSONArray("chats")?.let { array ->
                for (index in 0 until array.length()) {
                    val item = array.optJSONObject(index) ?: continue
                    MeshContent.fromJson(item)?.let(contents::add)
                }
            }
            ContentFeed(response.optLong("updatedAt", sinceMs), contents)
        } catch (failure: Exception) {
            null
        }
    }

    private fun canAppend(event: Event, head: String): Boolean {
        if (head.isEmpty()) {
            return event.prevHash.isEmpty() &&
                (event.type == "REGISTER" || (event.batchId == "market" && event.type == "PRICE"))
        }
        return event.type != "REGISTER" && event.prevHash == head
    }
}
