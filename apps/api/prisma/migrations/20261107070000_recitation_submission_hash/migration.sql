-- Recitation was added by the previous migration of the same unreleased task, so the table is
-- still empty wherever this runs and the column needs no backfill.
-- AlterTable
ALTER TABLE "Recitation" ADD COLUMN     "submissionHash" TEXT NOT NULL;

