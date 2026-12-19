BEGIN;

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
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('circuloop', '20261219110000000', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261219110000000', "timestamp" = now();

COMMIT;
