BEGIN;

--
-- Class CloudStorageEntry as table serverpod_cloud_storage
--
CREATE TABLE "serverpod_cloud_storage" (
    "id" bigserial PRIMARY KEY,
    "storageId" text NOT NULL,
    "path" text NOT NULL,
    "addedTime" timestamp without time zone NOT NULL,
    "expiration" timestamp without time zone,
    "byteData" bytea NOT NULL,
    "verified" boolean NOT NULL,
    "contentType" text,
    "cacheControl" text,
    "contentDisposition" text,
    "contentEncoding" text,
    "customMetadata" text
);

-- Indexes
CREATE UNIQUE INDEX "serverpod_cloud_storage_path_idx" ON "serverpod_cloud_storage" USING btree ("storageId", "path");
CREATE INDEX "serverpod_cloud_storage_expiration" ON "serverpod_cloud_storage" USING btree ("expiration");

--
-- Class CloudStorageDirectDownloadEntry as table serverpod_cloud_storage_direct_download
--
CREATE TABLE "serverpod_cloud_storage_direct_download" (
    "id" bigserial PRIMARY KEY,
    "storageId" text NOT NULL,
    "path" text NOT NULL,
    "expiration" timestamp without time zone NOT NULL,
    "authKey" text NOT NULL,
    "downloadFileName" text,
    "contentType" text
);

-- Indexes
CREATE UNIQUE INDEX "serverpod_cloud_storage_direct_download_auth_key" ON "serverpod_cloud_storage_direct_download" USING btree ("authKey");
CREATE INDEX "serverpod_cloud_storage_direct_download_expiration" ON "serverpod_cloud_storage_direct_download" USING btree ("expiration");

--
-- Class CloudStorageDirectUploadEntry as table serverpod_cloud_storage_direct_upload
--
CREATE TABLE "serverpod_cloud_storage_direct_upload" (
    "id" bigserial PRIMARY KEY,
    "storageId" text NOT NULL,
    "path" text NOT NULL,
    "expiration" timestamp without time zone NOT NULL,
    "authKey" text NOT NULL,
    "maxFileSize" bigint NOT NULL DEFAULT 10485760,
    "contentLength" bigint,
    "preventOverwrite" boolean NOT NULL DEFAULT false,
    "contentType" text,
    "cacheControl" text,
    "contentDisposition" text,
    "contentEncoding" text,
    "customMetadata" text
);

-- Indexes
CREATE UNIQUE INDEX "serverpod_cloud_storage_direct_upload_storage_path" ON "serverpod_cloud_storage_direct_upload" USING btree ("storageId", "path");

--
-- Class FutureCallEntry as table serverpod_future_call
--
CREATE TABLE "serverpod_future_call" (
    "id" bigserial PRIMARY KEY,
    "name" text NOT NULL,
    "time" timestamp without time zone NOT NULL,
    "serializedObject" text,
    "serverId" text NOT NULL,
    "identifier" text,
    "scheduling" json,
    "serializedRetryPolicy" text,
    "failedAttempts" bigint NOT NULL DEFAULT 0
);

-- Indexes
CREATE INDEX "serverpod_future_call_time_idx" ON "serverpod_future_call" USING btree ("time");
CREATE INDEX "serverpod_future_call_serverId_idx" ON "serverpod_future_call" USING btree ("serverId");
CREATE INDEX "serverpod_future_call_identifier_idx" ON "serverpod_future_call" USING btree ("identifier");

--
-- Class FutureCallClaimEntry as table serverpod_future_call_claim
--
CREATE TABLE "serverpod_future_call_claim" (
    "id" bigserial PRIMARY KEY,
    "futureCallId" bigint,
    "lastHeartbeatTime" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "future_call_unique_idx" ON "serverpod_future_call_claim" USING btree ("futureCallId");

--
-- Class ServerHealthConnectionInfo as table serverpod_health_connection_info
--
CREATE TABLE "serverpod_health_connection_info" (
    "id" bigserial PRIMARY KEY,
    "serverId" text NOT NULL,
    "timestamp" timestamp without time zone NOT NULL,
    "active" bigint NOT NULL,
    "closing" bigint NOT NULL,
    "idle" bigint NOT NULL,
    "granularity" bigint NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "serverpod_health_connection_info_timestamp_idx" ON "serverpod_health_connection_info" USING btree ("timestamp", "serverId", "granularity");

--
-- Class ServerHealthMetric as table serverpod_health_metric
--
CREATE TABLE "serverpod_health_metric" (
    "id" bigserial PRIMARY KEY,
    "name" text NOT NULL,
    "serverId" text NOT NULL,
    "timestamp" timestamp without time zone NOT NULL,
    "isHealthy" boolean NOT NULL,
    "value" double precision NOT NULL,
    "granularity" bigint NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "serverpod_health_metric_timestamp_idx" ON "serverpod_health_metric" USING btree ("timestamp", "serverId", "name", "granularity");

--
-- Class LogEntry as table serverpod_log
--
CREATE TABLE "serverpod_log" (
    "id" bigserial PRIMARY KEY,
    "sessionLogId" bigint NOT NULL,
    "messageId" bigint,
    "reference" text,
    "serverId" text NOT NULL,
    "time" timestamp without time zone NOT NULL,
    "logLevel" bigint NOT NULL,
    "message" text NOT NULL,
    "error" text,
    "stackTrace" text,
    "order" bigint NOT NULL
);

-- Indexes
CREATE INDEX "serverpod_log_sessionLogId_idx" ON "serverpod_log" USING btree ("sessionLogId", "order");

--
-- Class MessageLogEntry as table serverpod_message_log
--
CREATE TABLE "serverpod_message_log" (
    "id" bigserial PRIMARY KEY,
    "sessionLogId" bigint NOT NULL,
    "serverId" text NOT NULL,
    "messageId" bigint NOT NULL,
    "endpoint" text NOT NULL,
    "messageName" text NOT NULL,
    "duration" double precision NOT NULL,
    "error" text,
    "stackTrace" text,
    "slow" boolean NOT NULL,
    "order" bigint NOT NULL
);

-- Indexes
CREATE INDEX "serverpod_message_log_sessionLogId_idx" ON "serverpod_message_log" USING btree ("sessionLogId", "order");

--
-- Class MethodInfo as table serverpod_method
--
CREATE TABLE "serverpod_method" (
    "id" bigserial PRIMARY KEY,
    "endpoint" text NOT NULL,
    "method" text NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "serverpod_method_endpoint_method_idx" ON "serverpod_method" USING btree ("endpoint", "method");

--
-- Class DatabaseMigrationVersion as table serverpod_migrations
--
CREATE TABLE "serverpod_migrations" (
    "id" bigserial PRIMARY KEY,
    "module" text NOT NULL,
    "version" text NOT NULL,
    "timestamp" timestamp without time zone
);

-- Indexes
CREATE UNIQUE INDEX "serverpod_migrations_ids" ON "serverpod_migrations" USING btree ("module");

--
-- Class QueryLogEntry as table serverpod_query_log
--
CREATE TABLE "serverpod_query_log" (
    "id" bigserial PRIMARY KEY,
    "serverId" text NOT NULL,
    "sessionLogId" bigint NOT NULL,
    "messageId" bigint,
    "query" text NOT NULL,
    "duration" double precision NOT NULL,
    "numRows" bigint,
    "error" text,
    "stackTrace" text,
    "slow" boolean NOT NULL,
    "order" bigint NOT NULL
);

-- Indexes
CREATE INDEX "serverpod_query_log_sessionLogId_idx" ON "serverpod_query_log" USING btree ("sessionLogId", "order");

--
-- Class ReadWriteTestEntry as table serverpod_readwrite_test
--
CREATE TABLE "serverpod_readwrite_test" (
    "id" bigserial PRIMARY KEY,
    "number" bigint NOT NULL
);

--
-- Class RuntimeSettings as table serverpod_runtime_settings
--
CREATE TABLE "serverpod_runtime_settings" (
    "id" bigserial PRIMARY KEY,
    "logSettings" json NOT NULL,
    "logSettingsOverrides" json NOT NULL,
    "logServiceCalls" boolean NOT NULL,
    "logMalformedCalls" boolean NOT NULL
);

--
-- Class SessionLogEntry as table serverpod_session_log
--
CREATE TABLE "serverpod_session_log" (
    "id" bigserial PRIMARY KEY,
    "serverId" text NOT NULL,
    "time" timestamp without time zone NOT NULL,
    "module" text,
    "endpoint" text,
    "method" text,
    "duration" double precision,
    "numQueries" bigint,
    "slow" boolean,
    "error" text,
    "stackTrace" text,
    "authenticatedUserId" bigint,
    "userId" text,
    "isOpen" boolean,
    "touched" timestamp without time zone NOT NULL
);

-- Indexes
CREATE INDEX "serverpod_session_log_serverid_idx" ON "serverpod_session_log" USING btree ("serverId");
CREATE INDEX "serverpod_session_log_time_idx" ON "serverpod_session_log" USING btree ("time");
CREATE INDEX "serverpod_session_log_touched_idx" ON "serverpod_session_log" USING btree ("touched");
CREATE INDEX "serverpod_session_log_isopen_idx" ON "serverpod_session_log" USING btree ("isOpen");

--
-- Foreign relations for "serverpod_future_call_claim" table
--
ALTER TABLE ONLY "serverpod_future_call_claim"
    ADD CONSTRAINT "serverpod_future_call_claim_fk_0"
    FOREIGN KEY("futureCallId")
    REFERENCES "serverpod_future_call"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- Foreign relations for "serverpod_log" table
--
ALTER TABLE ONLY "serverpod_log"
    ADD CONSTRAINT "serverpod_log_fk_0"
    FOREIGN KEY("sessionLogId")
    REFERENCES "serverpod_session_log"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- Foreign relations for "serverpod_message_log" table
--
ALTER TABLE ONLY "serverpod_message_log"
    ADD CONSTRAINT "serverpod_message_log_fk_0"
    FOREIGN KEY("sessionLogId")
    REFERENCES "serverpod_session_log"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- Foreign relations for "serverpod_query_log" table
--
ALTER TABLE ONLY "serverpod_query_log"
    ADD CONSTRAINT "serverpod_query_log_fk_0"
    FOREIGN KEY("sessionLogId")
    REFERENCES "serverpod_session_log"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;



--
-- CircuLoop Part A compatibility tables (actors, lots, lot transfers)
--
CREATE TABLE "actors" (
    "actor_id" text PRIMARY KEY,
    "public_key" text NOT NULL,
    "display_name" text NOT NULL DEFAULT '',
    "created_at" bigint NOT NULL,
    "updated_at" bigint NOT NULL
);
CREATE UNIQUE INDEX "actors_public_key_idx" ON "actors" USING btree ("public_key");

CREATE TABLE "lots" (
    "lot_id" text PRIMARY KEY,
    "owner_actor_id" text NOT NULL,
    "material_code" integer NOT NULL,
    "grade" integer NOT NULL,
    "contamination_bps" integer NOT NULL,
    "grams" bigint NOT NULL,
    "held_grams" bigint NOT NULL,
    "reserved_grams" bigint NOT NULL DEFAULT 0,
    "in_transit_grams" bigint NOT NULL DEFAULT 0,
    "status" text NOT NULL,
    "source_lot_id" text,
    "created_at" bigint NOT NULL,
    "updated_at" bigint NOT NULL,
    CONSTRAINT "lots_grams_nonneg" CHECK ("grams" >= 0),
    CONSTRAINT "lots_held_nonneg" CHECK ("held_grams" >= 0),
    CONSTRAINT "lots_reserved_nonneg" CHECK ("reserved_grams" >= 0),
    CONSTRAINT "lots_transit_nonneg" CHECK ("in_transit_grams" >= 0),
    CONSTRAINT "lots_reserved_le_grams" CHECK ("reserved_grams" <= "grams"),
    CONSTRAINT "lots_accounting" CHECK ("held_grams" + "in_transit_grams" = "grams"),
    CONSTRAINT "lots_owner_fk" FOREIGN KEY ("owner_actor_id") REFERENCES "actors"("actor_id")
);
CREATE INDEX "lots_owner_idx" ON "lots" USING btree ("owner_actor_id");

CREATE TABLE "lot_transfers" (
    "transfer_id" text PRIMARY KEY,
    "msg_id" text NOT NULL,
    "lot_id" text NOT NULL,
    "from_actor_id" text NOT NULL,
    "to_actor_id" text NOT NULL,
    "grams" bigint NOT NULL,
    "status" text NOT NULL,
    "order_id" text,
    "created_at" bigint NOT NULL,
    "updated_at" bigint NOT NULL,
    CONSTRAINT "lot_transfers_grams_nonneg" CHECK ("grams" >= 0),
    CONSTRAINT "lot_transfers_lot_fk" FOREIGN KEY ("lot_id") REFERENCES "lots"("lot_id"),
    CONSTRAINT "lot_transfers_from_fk" FOREIGN KEY ("from_actor_id") REFERENCES "actors"("actor_id"),
    CONSTRAINT "lot_transfers_to_fk" FOREIGN KEY ("to_actor_id") REFERENCES "actors"("actor_id")
);
CREATE UNIQUE INDEX "lot_transfers_msg_id_idx" ON "lot_transfers" USING btree ("msg_id");
CREATE INDEX "lot_transfers_lookup_idx" ON "lot_transfers" USING btree ("lot_id", "from_actor_id", "to_actor_id", "status");
CREATE INDEX "lot_transfers_order_idx" ON "lot_transfers" USING btree ("order_id");

--
-- Listings, orders, settlements
--
CREATE TABLE "listings" (
    "listing_id" text PRIMARY KEY,
    "lot_id" text NOT NULL,
    "owner_actor_id" text NOT NULL,
    "quantity_grams" bigint NOT NULL,
    "sold_grams" bigint NOT NULL DEFAULT 0,
    "reserved_grams" bigint NOT NULL DEFAULT 0,
    "price_per_kg_paise" bigint NOT NULL,
    "expires_at" bigint NOT NULL,
    "status" text NOT NULL,
    "created_at" bigint NOT NULL,
    "updated_at" bigint NOT NULL,
    CONSTRAINT "listings_qty_positive" CHECK ("quantity_grams" > 0),
    CONSTRAINT "listings_price_positive" CHECK ("price_per_kg_paise" > 0),
    CONSTRAINT "listings_sold_reserved" CHECK ("sold_grams" >= 0 AND "reserved_grams" >= 0 AND "sold_grams" + "reserved_grams" <= "quantity_grams"),
    CONSTRAINT "listings_lot_fk" FOREIGN KEY ("lot_id") REFERENCES "lots"("lot_id"),
    CONSTRAINT "listings_owner_fk" FOREIGN KEY ("owner_actor_id") REFERENCES "actors"("actor_id")
);
CREATE UNIQUE INDEX "listings_one_active_per_lot_idx" ON "listings" USING btree ("lot_id") WHERE "status" = 'ACTIVE';
CREATE INDEX "listings_status_idx" ON "listings" USING btree ("status");

CREATE TABLE "orders" (
    "order_id" text PRIMARY KEY,
    "msg_id" text NOT NULL,
    "listing_id" text NOT NULL,
    "lot_id" text NOT NULL,
    "buyer_actor_id" text NOT NULL,
    "seller_actor_id" text NOT NULL,
    "quantity_grams" bigint NOT NULL,
    "price_per_kg_paise" bigint NOT NULL,
    "total_paise" bigint NOT NULL,
    "status" text NOT NULL,
    "expires_at" bigint NOT NULL,
    "settlement_id" text,
    "dispute_id" text,
    "created_at" bigint NOT NULL,
    "updated_at" bigint NOT NULL,
    CONSTRAINT "orders_qty_positive" CHECK ("quantity_grams" > 0),
    CONSTRAINT "orders_price_positive" CHECK ("price_per_kg_paise" > 0),
    CONSTRAINT "orders_total_nonneg" CHECK ("total_paise" >= 0),
    CONSTRAINT "orders_listing_fk" FOREIGN KEY ("listing_id") REFERENCES "listings"("listing_id"),
    CONSTRAINT "orders_lot_fk" FOREIGN KEY ("lot_id") REFERENCES "lots"("lot_id"),
    CONSTRAINT "orders_buyer_fk" FOREIGN KEY ("buyer_actor_id") REFERENCES "actors"("actor_id"),
    CONSTRAINT "orders_seller_fk" FOREIGN KEY ("seller_actor_id") REFERENCES "actors"("actor_id")
);
CREATE UNIQUE INDEX "orders_msg_id_idx" ON "orders" USING btree ("msg_id");
CREATE INDEX "orders_buyer_idx" ON "orders" USING btree ("buyer_actor_id");
CREATE INDEX "orders_seller_idx" ON "orders" USING btree ("seller_actor_id");
CREATE INDEX "orders_status_idx" ON "orders" USING btree ("status");

CREATE TABLE "settlements" (
    "settlement_id" text PRIMARY KEY,
    "order_id" text NOT NULL,
    "lot_id" text NOT NULL,
    "buyer_actor_id" text NOT NULL,
    "seller_actor_id" text NOT NULL,
    "quantity_grams" bigint NOT NULL,
    "price_per_kg_paise" bigint NOT NULL,
    "total_paise" bigint NOT NULL,
    "seller_payable_paise" bigint NOT NULL,
    "buyer_refund_paise" bigint NOT NULL DEFAULT 0,
    "buyer_lot_id" text,
    "seller_lot_id" text,
    "status" text NOT NULL,
    "created_at" bigint NOT NULL,
    "updated_at" bigint NOT NULL,
    CONSTRAINT "settlements_qty_nonneg" CHECK ("quantity_grams" >= 0),
    CONSTRAINT "settlements_total_nonneg" CHECK ("total_paise" >= 0),
    CONSTRAINT "settlements_payable_nonneg" CHECK ("seller_payable_paise" >= 0),
    CONSTRAINT "settlements_refund_nonneg" CHECK ("buyer_refund_paise" >= 0),
    CONSTRAINT "settlements_order_fk" FOREIGN KEY ("order_id") REFERENCES "orders"("order_id")
);
CREATE UNIQUE INDEX "settlements_order_idx" ON "settlements" USING btree ("order_id");

--
-- Price samples and median-of-20 tables
--
CREATE TABLE "price_samples" (
    "id" bigserial PRIMARY KEY,
    "material_code" integer NOT NULL,
    "price_per_kg_paise" bigint NOT NULL,
    "quantity_grams" bigint NOT NULL,
    "order_id" text NOT NULL,
    "settlement_id" text NOT NULL,
    "created_at" bigint NOT NULL
);
CREATE INDEX "price_samples_material_idx" ON "price_samples" USING btree ("material_code", "id" DESC);
CREATE UNIQUE INDEX "price_samples_settlement_idx" ON "price_samples" USING btree ("settlement_id");

CREATE TABLE "price_tables" (
    "material_code" integer PRIMARY KEY,
    "median_price_per_kg_paise" bigint NOT NULL,
    "sample_count" integer NOT NULL,
    "window_size" integer NOT NULL DEFAULT 20,
    "updated_at" bigint NOT NULL
);

--
-- Credits with vesting
--
CREATE TABLE "credit_mints" (
    "lot_id" text PRIMARY KEY,
    "msg_id" text NOT NULL,
    "actor_id" text NOT NULL,
    "grams" bigint NOT NULL,
    "created_at" bigint NOT NULL,
    CONSTRAINT "credit_mints_grams_positive" CHECK ("grams" > 0),
    CONSTRAINT "credit_mints_lot_fk" FOREIGN KEY ("lot_id") REFERENCES "lots"("lot_id")
);
CREATE UNIQUE INDEX "credit_mints_msg_id_idx" ON "credit_mints" USING btree ("msg_id");

CREATE TABLE "credit_buckets" (
    "bucket_id" text PRIMARY KEY,
    "owner_actor_id" text NOT NULL,
    "lot_id" text,
    "source_bucket_id" text,
    "mint_msg_id" text,
    "grams_total" bigint NOT NULL,
    "grams_remaining" bigint NOT NULL,
    "released_grams" bigint NOT NULL DEFAULT 0,
    "vesting_start" bigint NOT NULL,
    "vesting_duration_secs" bigint NOT NULL,
    "created_at" bigint NOT NULL,
    CONSTRAINT "credit_buckets_total_positive" CHECK ("grams_total" > 0),
    CONSTRAINT "credit_buckets_remaining_range" CHECK ("grams_remaining" >= 0 AND "grams_remaining" <= "grams_total"),
    CONSTRAINT "credit_buckets_released_range" CHECK ("released_grams" >= 0 AND "released_grams" <= "grams_total"),
    CONSTRAINT "credit_buckets_duration_nonneg" CHECK ("vesting_duration_secs" >= 0),
    CONSTRAINT "credit_buckets_owner_fk" FOREIGN KEY ("owner_actor_id") REFERENCES "actors"("actor_id")
);
CREATE INDEX "credit_buckets_owner_idx" ON "credit_buckets" USING btree ("owner_actor_id", "created_at", "bucket_id");
CREATE UNIQUE INDEX "credit_buckets_mint_msg_idx" ON "credit_buckets" USING btree ("mint_msg_id");

CREATE TABLE "credit_events" (
    "event_id" text PRIMARY KEY,
    "event_type" text NOT NULL,
    "actor_id" text NOT NULL,
    "counterparty_actor_id" text,
    "grams" bigint NOT NULL,
    "lot_id" text,
    "msg_id" text NOT NULL,
    "created_at" bigint NOT NULL,
    CONSTRAINT "credit_events_grams_positive" CHECK ("grams" > 0),
    CONSTRAINT "credit_events_actor_fk" FOREIGN KEY ("actor_id") REFERENCES "actors"("actor_id")
);
CREATE INDEX "credit_events_actor_idx" ON "credit_events" USING btree ("actor_id", "created_at", "event_id");

--
-- Disputes
--
CREATE TABLE "disputes" (
    "dispute_id" text PRIMARY KEY,
    "order_id" text NOT NULL,
    "opened_by_actor_id" text NOT NULL,
    "reason_code" integer NOT NULL,
    "claimed_grams" bigint NOT NULL,
    "evidence_hash" text NOT NULL,
    "status" text NOT NULL,
    "auto_opened" boolean NOT NULL DEFAULT false,
    "received_grams" bigint,
    "award_buyer_grams" bigint,
    "award_seller_grams" bigint,
    "resolved_by_actor_id" text,
    "resolved_at" bigint,
    "resolution_msg_id" text,
    "msg_id" text NOT NULL,
    "created_at" bigint NOT NULL,
    "updated_at" bigint NOT NULL,
    "version" bigint NOT NULL DEFAULT 1,
    CONSTRAINT "disputes_claimed_nonneg" CHECK ("claimed_grams" >= 0),
    CONSTRAINT "disputes_order_fk" FOREIGN KEY ("order_id") REFERENCES "orders"("order_id"),
    CONSTRAINT "disputes_opener_fk" FOREIGN KEY ("opened_by_actor_id") REFERENCES "actors"("actor_id")
);
CREATE UNIQUE INDEX "disputes_msg_id_idx" ON "disputes" USING btree ("msg_id");
CREATE UNIQUE INDEX "disputes_one_open_per_order_idx" ON "disputes" USING btree ("order_id") WHERE "status" = 'OPEN';
CREATE INDEX "disputes_status_idx" ON "disputes" USING btree ("status");

--
-- Reputation
--
CREATE TABLE "reputation" (
    "actor_id" text PRIMARY KEY,
    "score" integer NOT NULL DEFAULT 500,
    "completed_orders" integer NOT NULL DEFAULT 0,
    "disputes_won" integer NOT NULL DEFAULT 0,
    "disputes_partial" integer NOT NULL DEFAULT 0,
    "disputes_lost" integer NOT NULL DEFAULT 0,
    "canceled_orders" integer NOT NULL DEFAULT 0,
    "updated_at" bigint NOT NULL,
    CONSTRAINT "reputation_actor_fk" FOREIGN KEY ("actor_id") REFERENCES "actors"("actor_id")
);

--
-- Accepted signed ledger messages (idempotency / audit)
--
CREATE TABLE "ledger_messages" (
    "msg_id" text PRIMARY KEY,
    "message_type" text NOT NULL,
    "actor_id" text NOT NULL,
    "body" bytea NOT NULL,
    "signature" bytea NOT NULL,
    "raw" bytea NOT NULL,
    "receipt" text NOT NULL,
    "entity_id" text NOT NULL,
    "notices_json" text NOT NULL DEFAULT '[]',
    "created_at" bigint NOT NULL
);
CREATE INDEX "ledger_messages_actor_idx" ON "ledger_messages" USING btree ("actor_id", "created_at");

--
-- MIGRATION VERSION FOR circuloop
--

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20261016112037532', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112037532', "timestamp" = now();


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
