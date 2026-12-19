from __future__ import annotations

import sqlite3
from contextlib import contextmanager
from pathlib import Path

SCHEMA = """
CREATE TABLE IF NOT EXISTS actors (
    actor_id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    role TEXT NOT NULL,
    pub_key TEXT NOT NULL,
    created_at INTEGER NOT NULL
);

CREATE TABLE IF NOT EXISTS events (
    seq INTEGER PRIMARY KEY AUTOINCREMENT,
    event_id TEXT NOT NULL UNIQUE,
    batch_id TEXT NOT NULL,
    type TEXT NOT NULL,
    actor_id TEXT NOT NULL,
    ts INTEGER NOT NULL,
    lat TEXT,
    lon TEXT,
    data_json TEXT NOT NULL,
    prev_hash TEXT NOT NULL,
    hash TEXT NOT NULL UNIQUE,
    sig TEXT NOT NULL,
    created_at INTEGER NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_events_batch_seq ON events(batch_id, seq);
CREATE INDEX IF NOT EXISTS idx_events_batch_prev ON events(batch_id, prev_hash);

CREATE TABLE IF NOT EXISTS listings (
    listing_id TEXT PRIMARY KEY,
    lot_id TEXT NOT NULL,
    material TEXT NOT NULL,
    condition TEXT NOT NULL,
    weight_kg INTEGER NOT NULL,
    note TEXT,
    lat TEXT,
    lon TEXT,
    owner_id TEXT,
    actor_name TEXT,
    ts INTEGER NOT NULL,
    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL
);

CREATE TABLE IF NOT EXISTS listing_messages (
    message_id TEXT PRIMARY KEY,
    listing_id TEXT NOT NULL,
    sender_id TEXT NOT NULL,
    sender_name TEXT NOT NULL,
    body TEXT NOT NULL,
    ts INTEGER NOT NULL,
    created_at INTEGER NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_listings_created ON listings(created_at);
CREATE INDEX IF NOT EXISTS idx_listing_messages_listing
    ON listing_messages(listing_id, created_at, message_id);
CREATE INDEX IF NOT EXISTS idx_listing_messages_created ON listing_messages(created_at);
"""

LISTING_SELECT = """
SELECT l.*,
    (SELECT COUNT(*) FROM listing_messages m WHERE m.listing_id = l.listing_id) AS message_count,
    (SELECT MAX(m.created_at) FROM listing_messages m WHERE m.listing_id = l.listing_id) AS last_message_at
FROM listings l
"""


class PrevMismatch(Exception):
    def __init__(self, head: str) -> None:
        self.head = head
        super().__init__("prevHash does not match the batch head")


class BatchNotFound(Exception):
    pass


class EventConflict(Exception):
    pass


class LedgerDb:
    def __init__(self, path: str) -> None:
        self.path = str(path)
        Path(self.path).parent.mkdir(parents=True, exist_ok=True)
        conn = self._connect()
        try:
            conn.execute("PRAGMA journal_mode=WAL")
            conn.executescript(SCHEMA)
        finally:
            conn.close()

    def _connect(self) -> sqlite3.Connection:
        conn = sqlite3.connect(self.path, timeout=30, isolation_level=None)
        conn.row_factory = sqlite3.Row
        return conn

    @contextmanager
    def connection(self):
        conn = self._connect()
        try:
            yield conn
        finally:
            conn.close()

    @contextmanager
    def transaction(self):
        conn = self._connect()
        try:
            conn.execute("BEGIN IMMEDIATE")
            yield conn
            conn.execute("COMMIT")
        except Exception:
            conn.execute("ROLLBACK")
            raise
        finally:
            conn.close()

    def get_actor(self, actor_id: str) -> dict | None:
        with self.connection() as conn:
            row = conn.execute("SELECT * FROM actors WHERE actor_id = ?", (actor_id,)).fetchone()
        return dict(row) if row else None

    def add_actor(self, actor_id: str, name: str, role: str, pub_key: str, now: int) -> tuple[bool, dict]:
        with self.transaction() as conn:
            row = conn.execute("SELECT * FROM actors WHERE actor_id = ?", (actor_id,)).fetchone()
            if row:
                return False, dict(row)
            conn.execute(
                "INSERT INTO actors (actor_id, name, role, pub_key, created_at) VALUES (?, ?, ?, ?, ?)",
                (actor_id, name, role, pub_key, now),
            )
            return True, {}

    def append_event(self, event: dict, data_json: str, now: int) -> tuple[int, str]:
        with self.transaction() as conn:
            existing = conn.execute(
                "SELECT seq, hash FROM events WHERE event_id = ?", (event["eventId"],)
            ).fetchone()
            if existing:
                if existing["hash"] == event["hash"]:
                    return existing["seq"], existing["hash"]
                raise EventConflict("eventId already exists with a different hash")

            head_row = conn.execute(
                "SELECT hash FROM events WHERE batch_id = ? ORDER BY seq DESC LIMIT 1",
                (event["batchId"],),
            ).fetchone()
            head = head_row["hash"] if head_row else ""

            if not head:
                genesis_allowed = event["type"] == "REGISTER" or (
                    event["batchId"] == "market" and event["type"] == "PRICE"
                )
                if not genesis_allowed:
                    raise BatchNotFound(event["batchId"])
                if event["prevHash"] != "":
                    raise PrevMismatch("")
            else:
                if event["type"] == "REGISTER":
                    raise PrevMismatch(head)
                if event["prevHash"] != head:
                    raise PrevMismatch(head)

            cursor = conn.execute(
                """
                INSERT INTO events
                    (event_id, batch_id, type, actor_id, ts, lat, lon, data_json,
                     prev_hash, hash, sig, created_at)
                VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
                """,
                (
                    event["eventId"],
                    event["batchId"],
                    event["type"],
                    event["actorId"],
                    event["ts"],
                    event["lat"],
                    event["lon"],
                    data_json,
                    event["prevHash"],
                    event["hash"],
                    event["sig"],
                    now,
                ),
            )
            return int(cursor.lastrowid), event["hash"]

    def events_for_batch(self, batch_id: str) -> list[dict]:
        with self.connection() as conn:
            rows = conn.execute(
                "SELECT * FROM events WHERE batch_id = ? ORDER BY seq", (batch_id,)
            ).fetchall()
        return [dict(row) for row in rows]

    def register_batches(self) -> list[str]:
        with self.connection() as conn:
            rows = conn.execute(
                "SELECT batch_id FROM events WHERE type = 'REGISTER' ORDER BY seq"
            ).fetchall()
        return [row["batch_id"] for row in rows]

    def all_actors(self) -> dict[str, dict]:
        with self.connection() as conn:
            rows = conn.execute("SELECT * FROM actors").fetchall()
        return {row["actor_id"]: dict(row) for row in rows}

    def recent_events(self, limit: int) -> list[dict]:
        with self.connection() as conn:
            rows = conn.execute(
                "SELECT * FROM events ORDER BY seq DESC LIMIT ?", (limit,)
            ).fetchall()
        return [dict(row) for row in rows]

    def event_count(self) -> int:
        with self.connection() as conn:
            row = conn.execute("SELECT COUNT(*) AS n FROM events").fetchone()
        return int(row["n"])

    def add_listing(self, listing: dict, now: int) -> tuple[bool, dict]:
        with self.transaction() as conn:
            existing = conn.execute(
                "SELECT * FROM listings WHERE listing_id = ?",
                (listing["listingId"],),
            ).fetchone()
            if existing:
                return False, dict(existing)
            conn.execute(
                """
                INSERT INTO listings
                    (listing_id, lot_id, material, condition, weight_kg, note,
                     lat, lon, owner_id, actor_name, ts, created_at, updated_at)
                VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
                """,
                (
                    listing["listingId"],
                    listing["lotId"],
                    listing["material"],
                    listing["condition"],
                    listing["weightKg"],
                    listing.get("note"),
                    listing.get("lat"),
                    listing.get("lon"),
                    listing.get("ownerId"),
                    listing.get("actorName"),
                    listing["ts"],
                    now,
                    now,
                ),
            )
            row = conn.execute(
                LISTING_SELECT + " WHERE l.listing_id = ?",
                (listing["listingId"],),
            ).fetchone()
            return True, dict(row)

    def get_listing(self, listing_id: str) -> dict | None:
        with self.connection() as conn:
            row = conn.execute(
                LISTING_SELECT + " WHERE l.listing_id = ?",
                (listing_id,),
            ).fetchone()
        return dict(row) if row else None

    def list_listings(self, limit: int = 200) -> list[dict]:
        with self.connection() as conn:
            rows = conn.execute(
                LISTING_SELECT + " ORDER BY l.created_at DESC, l.listing_id DESC LIMIT ?",
                (limit,),
            ).fetchall()
        return [dict(row) for row in rows]

    def listings_since(self, since: int, limit: int = 100) -> list[dict]:
        with self.connection() as conn:
            rows = conn.execute(
                LISTING_SELECT
                + " WHERE l.created_at > ? ORDER BY l.created_at ASC, l.listing_id ASC LIMIT ?",
                (since, limit),
            ).fetchall()
        return [dict(row) for row in rows]

    def add_listing_message(self, listing_id: str, message: dict, now: int) -> tuple[bool, dict]:
        with self.transaction() as conn:
            existing = conn.execute(
                "SELECT * FROM listing_messages WHERE message_id = ?",
                (message["messageId"],),
            ).fetchone()
            if existing:
                return False, dict(existing)
            conn.execute(
                """
                INSERT INTO listing_messages
                    (message_id, listing_id, sender_id, sender_name, body, ts, created_at)
                VALUES (?, ?, ?, ?, ?, ?, ?)
                """,
                (
                    message["messageId"],
                    listing_id,
                    message["senderId"],
                    message["senderName"],
                    message["body"],
                    message["ts"],
                    now,
                ),
            )
            conn.execute(
                "UPDATE listings SET updated_at = MAX(updated_at, ?) WHERE listing_id = ?",
                (now, listing_id),
            )
            row = conn.execute(
                "SELECT * FROM listing_messages WHERE message_id = ?",
                (message["messageId"],),
            ).fetchone()
            return True, dict(row)

    def listing_messages(self, listing_id: str) -> list[dict]:
        with self.connection() as conn:
            rows = conn.execute(
                """
                SELECT * FROM listing_messages
                WHERE listing_id = ?
                ORDER BY created_at ASC, message_id ASC
                """,
                (listing_id,),
            ).fetchall()
        return [dict(row) for row in rows]

    def messages_since(self, since: int, limit: int = 200) -> list[dict]:
        with self.connection() as conn:
            rows = conn.execute(
                """
                SELECT * FROM listing_messages
                WHERE created_at > ?
                ORDER BY created_at ASC, message_id ASC
                LIMIT ?
                """,
                (since, limit),
            ).fetchall()
        return [dict(row) for row in rows]
