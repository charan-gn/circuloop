BEGIN;

-- CircuLoop Part A sequencing, pending messages, receipts, notices, checkpoints and outbox
ALTER TABLE "actors" ADD COLUMN "role" text NOT NULL DEFAULT 'household';
ALTER TABLE "actors" ADD COLUMN "status" text NOT NULL DEFAULT 'ACTIVE';

CREATE TABLE "ledger_head" (
    "id" integer PRIMARY KEY,
    "seq" bigint NOT NULL DEFAULT 0,
    "updated_at" bigint NOT NULL DEFAULT 0,
    CONSTRAINT "ledger_head_single_row" CHECK ("id" = 1),
    CONSTRAINT "ledger_head_seq_nonneg" CHECK ("seq" >= 0)
);
INSERT INTO "ledger_head" ("id", "seq", "updated_at")
    VALUES (1, 0, 0)
    ON CONFLICT ("id") DO NOTHING;

CREATE TABLE "ledger_entry" (
    "seq" bigint PRIMARY KEY,
    "msg_id" text NOT NULL,
    "type" text NOT NULL,
    "message_type" text NOT NULL,
    "actor_id" text NOT NULL,
    "bytes" bytea NOT NULL,
    "received_at" bigint NOT NULL,
    "status" text NOT NULL DEFAULT 'ACCEPTED',
    "entity_id" text NOT NULL DEFAULT '',
    "receipt" text NOT NULL DEFAULT '',
    "notices_json" text NOT NULL DEFAULT '[]',
    CONSTRAINT "ledger_entry_seq_positive" CHECK ("seq" > 0)
);
CREATE UNIQUE INDEX "ledger_entry_msg_id_idx" ON "ledger_entry" USING btree ("msg_id");
CREATE INDEX "ledger_entry_received_idx" ON "ledger_entry" USING btree ("received_at", "seq");
CREATE INDEX "ledger_entry_actor_idx" ON "ledger_entry" USING btree ("actor_id", "seq");

CREATE TABLE "pending_message" (
    "msg_id" text PRIMARY KEY,
    "message_type" text NOT NULL,
    "actor_id" text NOT NULL,
    "bytes" bytea NOT NULL,
    "missing_dependency" text NOT NULL,
    "retry_count" integer NOT NULL DEFAULT 0,
    "max_retries" integer NOT NULL DEFAULT 5,
    "status" text NOT NULL DEFAULT 'PENDING',
    "receipt" text NOT NULL DEFAULT '',
    "created_at" bigint NOT NULL,
    "updated_at" bigint NOT NULL,
    "resolved_seq" bigint,
    CONSTRAINT "pending_message_retry_nonneg" CHECK ("retry_count" >= 0)
);
CREATE INDEX "pending_message_status_idx" ON "pending_message" USING btree ("status", "created_at");
CREATE INDEX "pending_message_dependency_idx" ON "pending_message" USING btree ("missing_dependency", "status");

CREATE TABLE "lot_event" (
    "event_id" text PRIMARY KEY,
    "seq" bigint NOT NULL DEFAULT 0,
    "msg_id" text NOT NULL,
    "lot_id" text NOT NULL,
    "related_lot_id" text,
    "event_type" text NOT NULL,
    "actor_id" text NOT NULL,
    "grams" bigint NOT NULL DEFAULT 0,
    "payload" text NOT NULL DEFAULT '{}',
    "created_at" bigint NOT NULL
);
CREATE INDEX "lot_event_lot_idx" ON "lot_event" USING btree ("lot_id", "seq", "event_id");
CREATE INDEX "lot_event_related_idx" ON "lot_event" USING btree ("related_lot_id", "seq");
CREATE INDEX "lot_event_msg_idx" ON "lot_event" USING btree ("msg_id");

CREATE TABLE "receipt" (
    "msg_id" text PRIMARY KEY,
    "seq" bigint NOT NULL DEFAULT 0,
    "status" text NOT NULL,
    "message_type" text NOT NULL,
    "actor_id" text NOT NULL,
    "entity_id" text NOT NULL DEFAULT '',
    "receipt" text NOT NULL,
    "notices_json" text NOT NULL DEFAULT '[]',
    "payload" text NOT NULL,
    "signature" text NOT NULL,
    "signer_public_key" text NOT NULL DEFAULT '',
    "created_at" bigint NOT NULL
);
CREATE INDEX "receipt_seq_idx" ON "receipt" USING btree ("seq");
CREATE INDEX "receipt_actor_idx" ON "receipt" USING btree ("actor_id", "created_at");

CREATE TABLE "notice" (
    "notice_id" text PRIMARY KEY,
    "seq" bigint NOT NULL DEFAULT 0,
    "msg_id" text NOT NULL,
    "actor_id" text NOT NULL,
    "type" text NOT NULL,
    "message_type" text NOT NULL,
    "entity_id" text NOT NULL DEFAULT '',
    "source_actor_id" text NOT NULL,
    "payload" text NOT NULL,
    "signature" text NOT NULL,
    "signer_public_key" text NOT NULL DEFAULT '',
    "created_at" bigint NOT NULL
);
CREATE INDEX "notice_actor_idx" ON "notice" USING btree ("actor_id", "seq", "notice_id");
CREATE INDEX "notice_seq_idx" ON "notice" USING btree ("seq");

CREATE TABLE "checkpoint" (
    "seq" bigint PRIMARY KEY,
    "prev_hash" text NOT NULL DEFAULT '',
    "head_hash" text NOT NULL,
    "msg_id" text NOT NULL DEFAULT '',
    "payload" text NOT NULL,
    "signature" text NOT NULL DEFAULT '',
    "signer_public_key" text NOT NULL DEFAULT '',
    "created_at" bigint NOT NULL
);

CREATE TABLE "outbox" (
    "outbox_id" bigserial PRIMARY KEY,
    "msg_id" text NOT NULL,
    "seq" bigint NOT NULL DEFAULT 0,
    "target" text NOT NULL,
    "payload" text NOT NULL,
    "status" text NOT NULL DEFAULT 'PENDING',
    "attempts" integer NOT NULL DEFAULT 0,
    "created_at" bigint NOT NULL,
    "updated_at" bigint NOT NULL
);
CREATE INDEX "outbox_status_idx" ON "outbox" USING btree ("status", "created_at");

-- Backfill ledger_entry/receipt from legacy ledger_messages rows.
INSERT INTO "ledger_entry" ("seq", "msg_id", "type", "message_type", "actor_id", "bytes", "received_at", "status", "entity_id", "receipt", "notices_json")
SELECT row_number() OVER (ORDER BY "created_at" ASC, "msg_id" ASC), "msg_id", "message_type", "message_type", "actor_id", "raw", "created_at", 'ACCEPTED', "entity_id", "receipt", "notices_json"
FROM "ledger_messages"
ON CONFLICT ("msg_id") DO NOTHING;

UPDATE "ledger_head" SET "seq" = COALESCE((SELECT MAX("seq") FROM "ledger_entry"), 0),
    "updated_at" = COALESCE((SELECT MAX("received_at") FROM "ledger_entry"), 0)
WHERE "id" = 1;

INSERT INTO "receipt" ("msg_id", "seq", "status", "message_type", "actor_id", "entity_id", "receipt", "notices_json", "payload", "signature", "signer_public_key", "created_at")
SELECT "msg_id", "seq", 'ACCEPTED', "message_type", "actor_id", "entity_id", "receipt", "notices_json", '{}', '', '', "received_at"
FROM "ledger_entry"
ON CONFLICT ("msg_id") DO NOTHING;

-- Genesis checkpoint so latestCheckpoint is always available.
INSERT INTO "checkpoint" ("seq", "prev_hash", "head_hash", "msg_id", "payload", "signature", "signer_public_key", "created_at")
VALUES (0, '', 'genesis', '', '{"seq":0,"headHash":"genesis","prevHash":""}', '', '', 0)
ON CONFLICT ("seq") DO NOTHING;

-- MIGRATION VERSION FOR circuloop
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('circuloop', '20261219120000000', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261219120000000', "timestamp" = now();

COMMIT;
