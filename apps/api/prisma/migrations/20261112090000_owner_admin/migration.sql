-- The platform admin created on the server (cli:create-admin) is the owner admin: never removed.
ALTER TABLE "Account" ADD COLUMN "isOwnerAdmin" BOOLEAN NOT NULL DEFAULT false;

-- Every admin so far was created by the CLI, so each one is an owner admin.
UPDATE "Account" SET "isOwnerAdmin" = true WHERE "isPlatformAdmin" = true;
