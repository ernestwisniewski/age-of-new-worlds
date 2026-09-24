BEGIN;

--
-- ACTION ALTER TABLE
--
ALTER TABLE "aonw_game_lobby_listing" ADD COLUMN "matchmakingKey" text;
ALTER TABLE "aonw_game_lobby_listing" ADD COLUMN "availableUntil" timestamp without time zone;
CREATE INDEX "aonw_game_lobby_listing_queue_idx" ON "aonw_game_lobby_listing" USING btree ("matchmakingKey", "availableUntil");
--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "aonw_game_lobby_listing"
    ADD CONSTRAINT "aonw_game_lobby_listing_fk_0"
    FOREIGN KEY("matchId")
    REFERENCES "aonw_game_match"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- MIGRATION VERSION FOR aonw
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('aonw', '20260927005030690-quickplay-queue', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20260927005030690-quickplay-queue', "timestamp" = now();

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
