BEGIN;

--
-- ACTION ALTER TABLE
--
ALTER TABLE "app_user" ADD COLUMN "authUserId" text;
CREATE UNIQUE INDEX "app_user__authUserId__unique_idx" ON "app_user" USING btree ("authUserId");
--
-- ACTION ALTER TABLE
--
ALTER TABLE "approval_request" ADD COLUMN "workspaceId" bigint NOT NULL DEFAULT 1;
--
-- ACTION ALTER TABLE
--
ALTER TABLE "approval_rule" ADD COLUMN "workspaceId" bigint NOT NULL DEFAULT 1;
--
-- ACTION ALTER TABLE
--
ALTER TABLE "artifact" ADD COLUMN "workspaceId" bigint NOT NULL DEFAULT 1;
--
-- ACTION ALTER TABLE
--
DROP INDEX "audit_entry__seq__unique_idx";
DROP INDEX "audit_entry__entryHash__unique_idx";
ALTER TABLE "audit_entry" ADD COLUMN "workspaceId" bigint NOT NULL DEFAULT 1;
--
-- ACTION ALTER TABLE
--
ALTER TABLE "auth_session" ADD COLUMN "workspaceId" bigint;
--
-- ACTION ALTER TABLE
--
ALTER TABLE "export_bundle" ADD COLUMN "workspaceId" bigint NOT NULL DEFAULT 1;
--
-- ACTION ALTER TABLE
--
ALTER TABLE "invoice" ADD COLUMN "workspaceId" bigint NOT NULL DEFAULT 1;
--
-- ACTION ALTER TABLE
--
ALTER TABLE "key_registry" ADD COLUMN "workspaceId" bigint NOT NULL DEFAULT 1;
--
-- ACTION ALTER TABLE
--
ALTER TABLE "ledger_checkpoint" ADD COLUMN "workspaceId" bigint NOT NULL DEFAULT 1;
--
-- ACTION ALTER TABLE
--
DROP INDEX "purchase_order__poNumber__unique_idx";
ALTER TABLE "purchase_order" ADD COLUMN "workspaceId" bigint NOT NULL DEFAULT 1;
--
-- ACTION ALTER TABLE
--
DROP INDEX "vendor__normalizedName__unique_idx";
ALTER TABLE "vendor" ADD COLUMN "workspaceId" bigint NOT NULL DEFAULT 1;
--
-- ACTION ALTER TABLE
--
ALTER TABLE "waiver" ADD COLUMN "workspaceId" bigint NOT NULL DEFAULT 1;
--
-- ACTION CREATE TABLE
--
CREATE TABLE "workspace" (
    "id" bigserial PRIMARY KEY,
    "name" text NOT NULL,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

--
-- ACTION CREATE TABLE
--
CREATE TABLE "workspace_invite" (
    "id" bigserial PRIMARY KEY,
    "workspaceId" bigint NOT NULL,
    "codeHash" text NOT NULL,
    "role" text NOT NULL,
    "createdByUserId" bigint NOT NULL,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "expiresAt" timestamp without time zone NOT NULL,
    "usedAt" timestamp without time zone,
    "usedByUserId" bigint,
    "revokedAt" timestamp without time zone
);

-- Indexes
CREATE UNIQUE INDEX "workspace_invite__codeHash__unique_idx" ON "workspace_invite" USING btree ("codeHash");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "workspace_member" (
    "id" bigserial PRIMARY KEY,
    "workspaceId" bigint NOT NULL,
    "userId" bigint NOT NULL,
    "role" text NOT NULL DEFAULT 'apOperator'::text,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);


--
-- MIGRATION VERSION FOR invoiceflow_sovereign
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('invoiceflow_sovereign', '20261224191240107', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261224191240107', "timestamp" = now();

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
