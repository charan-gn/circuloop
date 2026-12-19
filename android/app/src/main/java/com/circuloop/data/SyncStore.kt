package com.circuloop.data

import android.content.ContentValues
import android.content.Context
import android.database.sqlite.SQLiteDatabase
import android.database.sqlite.SQLiteOpenHelper
import com.circuloop.core.Event
import com.circuloop.mesh.RelayStore
import org.json.JSONObject

/**
 * Durable outbox for events waiting to reach the ledger, plus the persisted
 * seen-set used by the mesh relay. BatchStore remains the per-screen event log;
 * this queue survives restarts and tracks upload state.
 */
class SyncStore(context: Context) : SQLiteOpenHelper(context, DB_NAME, null, DB_VERSION), RelayStore {

    companion object {
        private const val DB_NAME = "circuloop_sync.db"
        private const val DB_VERSION = 3
        private const val TABLE = "outbox"
        private const val SEEN = "seen"
        private const val CONTENT_TABLE = "content_outbox"
        private const val SEEN_CONTENT = "seen_content"

        private const val CREATE_OUTBOX = """
            CREATE TABLE outbox (
                event_id TEXT PRIMARY KEY,
                batch_id TEXT NOT NULL,
                ts INTEGER NOT NULL,
                json TEXT NOT NULL,
                synced INTEGER NOT NULL DEFAULT 0
            )
        """

        private const val CREATE_SEEN = """
            CREATE TABLE seen (
                event_id TEXT PRIMARY KEY,
                seen_at INTEGER NOT NULL
            )
        """

        private const val CREATE_CONTENT_OUTBOX = """
            CREATE TABLE content_outbox (
                content_id TEXT PRIMARY KEY,
                kind TEXT NOT NULL,
                ts INTEGER NOT NULL,
                json TEXT NOT NULL,
                synced INTEGER NOT NULL DEFAULT 0
            )
        """

        private const val CREATE_SEEN_CONTENT = """
            CREATE TABLE seen_content (
                content_id TEXT PRIMARY KEY,
                seen_at INTEGER NOT NULL
            )
        """
    }

    override fun onCreate(db: SQLiteDatabase) {
        db.execSQL(CREATE_OUTBOX)
        db.execSQL(CREATE_SEEN)
        db.execSQL(CREATE_CONTENT_OUTBOX)
        db.execSQL(CREATE_SEEN_CONTENT)
    }

    override fun onUpgrade(db: SQLiteDatabase, oldVersion: Int, newVersion: Int) {
        if (oldVersion < 2) db.execSQL(CREATE_SEEN)
        if (oldVersion < 3) {
            db.execSQL(CREATE_CONTENT_OUTBOX)
            db.execSQL(CREATE_SEEN_CONTENT)
        }
    }

    override fun enqueue(event: Event): Boolean {
        val values = ContentValues().apply {
            put("event_id", event.eventId)
            put("batch_id", event.batchId)
            put("ts", event.ts)
            put("json", event.toJsonObject().toString())
            put("synced", 0)
        }
        return writableDatabase.insertWithOnConflict(
            TABLE,
            null,
            values,
            SQLiteDatabase.CONFLICT_IGNORE,
        ) != -1L
    }

    override fun pending(): List<Event> {
        val events = mutableListOf<Event>()
        readableDatabase.query(
            TABLE,
            arrayOf("json"),
            "synced = 0",
            null,
            null,
            null,
            "ts ASC, event_id ASC",
        ).use { cursor ->
            while (cursor.moveToNext()) {
                runCatching { Event.fromJsonObject(JSONObject(cursor.getString(0))) }
                    .getOrNull()
                    ?.let(events::add)
            }
        }
        return events
    }

    override fun markSynced(eventIds: Collection<String>) {
        if (eventIds.isEmpty()) return
        val placeholders = eventIds.joinToString(",") { "?" }
        writableDatabase.execSQL(
            "UPDATE $TABLE SET synced = 1 WHERE event_id IN ($placeholders)",
            eventIds.toTypedArray(),
        )
    }

    override fun hasSeen(eventId: String): Boolean =
        readableDatabase.rawQuery(
            "SELECT 1 FROM $SEEN WHERE event_id = ? LIMIT 1",
            arrayOf(eventId),
        ).use { it.moveToFirst() }

    override fun markSeen(eventIds: Collection<String>) {
        if (eventIds.isEmpty()) return
        val db = writableDatabase
        db.beginTransaction()
        try {
            val now = System.currentTimeMillis()
            for (eventId in eventIds) {
                db.insertWithOnConflict(
                    SEEN,
                    null,
                    ContentValues().apply {
                        put("event_id", eventId)
                        put("seen_at", now)
                    },
                    SQLiteDatabase.CONFLICT_IGNORE,
                )
            }
            db.setTransactionSuccessful()
        } finally {
            db.endTransaction()
        }
    }

    override fun pendingCount(): Int =
        readableDatabase.rawQuery("SELECT COUNT(*) FROM $TABLE WHERE synced = 0", null).use {
            if (it.moveToFirst()) it.getInt(0) else 0
        }

    override fun enqueueContent(content: MeshContent): Boolean {
        val values = ContentValues().apply {
            put("content_id", content.id)
            put(
                "kind",
                when (content) {
                    is MeshContent.Listing -> "listing"
                    is MeshContent.Chat -> "chat"
                },
            )
            put("ts", content.ts)
            put("json", content.toJson().toString())
            put("synced", 0)
        }
        return writableDatabase.insertWithOnConflict(
            CONTENT_TABLE,
            null,
            values,
            SQLiteDatabase.CONFLICT_IGNORE,
        ) != -1L
    }

    override fun pendingContent(): List<MeshContent> {
        val items = mutableListOf<MeshContent>()
        readableDatabase.query(
            CONTENT_TABLE,
            arrayOf("json"),
            "synced = 0",
            null,
            null,
            null,
            "ts ASC, content_id ASC",
        ).use { cursor ->
            while (cursor.moveToNext()) {
                runCatching { MeshContent.fromJson(JSONObject(cursor.getString(0))) }
                    .getOrNull()
                    ?.let(items::add)
            }
        }
        return items
    }

    override fun markContentSynced(contentIds: Collection<String>) {
        if (contentIds.isEmpty()) return
        val placeholders = contentIds.joinToString(",") { "?" }
        writableDatabase.execSQL(
            "UPDATE $CONTENT_TABLE SET synced = 1 WHERE content_id IN ($placeholders)",
            contentIds.toTypedArray(),
        )
    }

    override fun hasSeenContent(contentId: String): Boolean =
        readableDatabase.rawQuery(
            "SELECT 1 FROM $SEEN_CONTENT WHERE content_id = ? LIMIT 1",
            arrayOf(contentId),
        ).use { it.moveToFirst() }

    override fun markContentSeen(contentIds: Collection<String>) {
        if (contentIds.isEmpty()) return
        val db = writableDatabase
        db.beginTransaction()
        try {
            val now = System.currentTimeMillis()
            for (contentId in contentIds) {
                db.insertWithOnConflict(
                    SEEN_CONTENT,
                    null,
                    ContentValues().apply {
                        put("content_id", contentId)
                        put("seen_at", now)
                    },
                    SQLiteDatabase.CONFLICT_IGNORE,
                )
            }
            db.setTransactionSuccessful()
        } finally {
            db.endTransaction()
        }
    }

    override fun pendingContentCount(): Int =
        readableDatabase.rawQuery(
            "SELECT COUNT(*) FROM $CONTENT_TABLE WHERE synced = 0",
            null,
        ).use {
            if (it.moveToFirst()) it.getInt(0) else 0
        }
}
