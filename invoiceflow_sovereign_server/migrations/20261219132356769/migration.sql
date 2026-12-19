BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "app_user" (
    "id" bigserial PRIMARY KEY,
    "email" text NOT NULL,
    "displayName" text NOT NULL,
    "role" text NOT NULL DEFAULT 'apOperator'::text,
    "active" boolean NOT NULL DEFAULT true,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE UNIQUE INDEX "app_user__email__unique_idx" ON "app_user" USING btree ("email");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "approval_request" (
    "id" bigserial PRIMARY KEY,
    "invoiceId" bigint NOT NULL,
    "ruleToken" text NOT NULL,
    "requiredRole" text NOT NULL,
    "status" text NOT NULL DEFAULT 'pending'::text,
    "decidedBy" text,
    "reason" text,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "decidedAt" timestamp without time zone
);

--
-- ACTION CREATE TABLE
--
CREATE TABLE "approval_rule" (
    "id" bigserial PRIMARY KEY,
    "name" text NOT NULL,
    "ruleToken" text NOT NULL,
    "minAmountCents" bigint NOT NULL,
    "maxAmountCents" bigint,
    "approverRole" text NOT NULL,
    "priority" bigint NOT NULL,
    "active" boolean NOT NULL DEFAULT true
);

--
-- ACTION CREATE TABLE
--
CREATE TABLE "artifact" (
    "id" bigserial PRIMARY KEY,
    "invoiceId" bigint,
    "exportId" bigint,
    "kind" text NOT NULL,
    "fileName" text,
    "aeadAlg" text NOT NULL DEFAULT 'AES-256-GCM'::text,
    "nonceBase64" text NOT NULL,
    "ciphertextBase64" text NOT NULL,
    "wrappedDekJson" text NOT NULL,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

--
-- ACTION CREATE TABLE
--
CREATE TABLE "audit_entry" (
    "id" bigserial PRIMARY KEY,
    "seq" bigint NOT NULL,
    "invoiceId" bigint,
    "actor" text NOT NULL,
    "actorRole" text,
    "action" text NOT NULL,
    "reasoning" text NOT NULL,
    "confidence" double precision NOT NULL,
    "ruleFired" text,
    "inputSnapshot" text,
    "outputSnapshot" text,
    "durationMs" bigint NOT NULL DEFAULT 0,
    "prevHash" text NOT NULL,
    "entryHash" text NOT NULL,
    "signatureJson" text,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE UNIQUE INDEX "audit_entry__seq__unique_idx" ON "audit_entry" USING btree ("seq");
CREATE UNIQUE INDEX "audit_entry__entryHash__unique_idx" ON "audit_entry" USING btree ("entryHash");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "auth_session" (
    "id" bigserial PRIMARY KEY,
    "tokenHash" text NOT NULL,
    "userId" bigint NOT NULL,
    "expiresAt" timestamp without time zone NOT NULL,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE UNIQUE INDEX "auth_session__tokenHash__unique_idx" ON "auth_session" USING btree ("tokenHash");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "export_bundle" (
    "id" bigserial PRIMARY KEY,
    "scope" text NOT NULL,
    "invoiceId" bigint,
    "manifestJson" text NOT NULL,
    "wrappedKeysJson" text NOT NULL,
    "signatureJson" text NOT NULL,
    "checksum" text NOT NULL,
    "createdBy" text NOT NULL,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

--
-- ACTION CREATE TABLE
--
CREATE TABLE "invoice" (
    "id" bigserial PRIMARY KEY,
    "invoiceNumber" text NOT NULL,
    "vendorName" text NOT NULL,
    "vendorEmail" text,
    "amountCents" bigint NOT NULL,
    "currency" text NOT NULL DEFAULT 'USD'::text,
    "taxAmountCents" bigint,
    "invoiceDate" timestamp without time zone,
    "dueDate" timestamp without time zone,
    "poNumber" text,
    "bankName" text,
    "bankAccount" text,
    "bankAccountLast4" text,
    "bankFingerprint" text,
    "lineItemsJson" text,
    "rawText" text,
    "sourceFileName" text,
    "documentType" text DEFAULT 'invoice'::text,
    "status" text NOT NULL DEFAULT 'pending'::text,
    "extractedFieldsJson" text,
    "issuesJson" text,
    "brief" text,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

--
-- ACTION CREATE TABLE
--
CREATE TABLE "key_registry" (
    "id" bigserial PRIMARY KEY,
    "purpose" text NOT NULL,
    "algIds" text NOT NULL,
    "publicKeyBase64" text NOT NULL,
    "keyFingerprint" text NOT NULL,
    "privateKeyBase64" text,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

--
-- ACTION CREATE TABLE
--
CREATE TABLE "ledger_checkpoint" (
    "id" bigserial PRIMARY KEY,
    "headSeq" bigint NOT NULL,
    "headEntryHash" text NOT NULL,
    "scope" text NOT NULL,
    "signatureJson" text NOT NULL,
    "publicKeyIdsJson" text NOT NULL,
    "signedAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

--
-- ACTION CREATE TABLE
--
CREATE TABLE "purchase_order" (
    "id" bigserial PRIMARY KEY,
    "poNumber" text NOT NULL,
    "vendorName" text,
    "itemsJson" text NOT NULL,
    "totalCents" bigint NOT NULL,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE UNIQUE INDEX "purchase_order__poNumber__unique_idx" ON "purchase_order" USING btree ("poNumber");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "vendor" (
    "id" bigserial PRIMARY KEY,
    "name" text NOT NULL,
    "normalizedName" text NOT NULL,
    "bankName" text,
    "bankAccountLast4" text,
    "bankFingerprint" text,
    "bankBaselineStatus" text NOT NULL DEFAULT 'unverified_legacy'::text,
    "bankVerifiedAt" timestamp without time zone,
    "isEstablished" boolean NOT NULL DEFAULT false,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE UNIQUE INDEX "vendor__normalizedName__unique_idx" ON "vendor" USING btree ("normalizedName");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "waiver" (
    "id" bigserial PRIMARY KEY,
    "invoiceId" bigint NOT NULL,
    "managerEmail" text NOT NULL,
    "reason" text NOT NULL,
    "ruleToken" text NOT NULL,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);


--
-- MIGRATION VERSION FOR invoiceflow_sovereign
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('invoiceflow_sovereign', '20261219132356769', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261219132356769', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20261016112037532', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112037532', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_idp
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_idp', '20261125164232178', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261125164232178', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_core
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_core', '20261016112140362', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112140362', "timestamp" = now();


COMMIT;
