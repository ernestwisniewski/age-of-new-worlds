BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "aonw_game_lobby_listing" (
    "id" bigserial PRIMARY KEY,
    "matchId" bigint NOT NULL,
    "visibility" text NOT NULL,
    "name" text NOT NULL,
    "inviteCode" text
);

-- Indexes
CREATE UNIQUE INDEX "aonw_game_lobby_listing_match_idx" ON "aonw_game_lobby_listing" USING btree ("matchId");
CREATE UNIQUE INDEX "aonw_game_lobby_listing_invite_idx" ON "aonw_game_lobby_listing" USING btree ("inviteCode");
CREATE INDEX "aonw_game_lobby_listing_visibility_idx" ON "aonw_game_lobby_listing" USING btree ("visibility", "id");


--
-- MIGRATION VERSION FOR aonw
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('aonw', '20260927004305324-lobby-discovery', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20260927004305324-lobby-discovery', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20260129180959368', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20260129180959368', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_core
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_core', '20260129181112269', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20260129181112269', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_idp
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_idp', '20260213194423028', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20260213194423028', "timestamp" = now();


COMMIT;
