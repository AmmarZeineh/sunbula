-- AlterTable: every record so far was written live, so it arrived when it was recorded.
ALTER TABLE "AttendanceRecord" ADD COLUMN     "arrivedAt" TIMESTAMPTZ(3);
UPDATE "AttendanceRecord" SET "arrivedAt" = "recordedAt";
ALTER TABLE "AttendanceRecord" ALTER COLUMN "arrivedAt" SET NOT NULL;
