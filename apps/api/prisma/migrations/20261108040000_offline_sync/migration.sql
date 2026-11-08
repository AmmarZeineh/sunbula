-- AlterTable
ALTER TABLE "AttendanceRecord" ADD COLUMN     "clientRecordId" UUID;

-- CreateTable
CREATE TABLE "CircleTeacherAssignment" (
    "id" UUID NOT NULL,
    "circleId" UUID NOT NULL,
    "accountId" UUID NOT NULL,
    "startedAt" TIMESTAMPTZ(3) NOT NULL,
    "endedAt" TIMESTAMPTZ(3),

    CONSTRAINT "CircleTeacherAssignment_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE INDEX "CircleTeacherAssignment_circleId_idx" ON "CircleTeacherAssignment"("circleId");

-- CreateIndex
CREATE INDEX "CircleTeacherAssignment_accountId_idx" ON "CircleTeacherAssignment"("accountId");

-- CreateIndex
CREATE UNIQUE INDEX "AttendanceRecord_clientRecordId_key" ON "AttendanceRecord"("clientRecordId");

-- AddForeignKey
ALTER TABLE "CircleTeacherAssignment" ADD CONSTRAINT "CircleTeacherAssignment_circleId_fkey" FOREIGN KEY ("circleId") REFERENCES "Circle"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "CircleTeacherAssignment" ADD CONSTRAINT "CircleTeacherAssignment_accountId_fkey" FOREIGN KEY ("accountId") REFERENCES "Account"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- At most one open (current) assignment per circle (Prisma cannot express a partial index).
CREATE UNIQUE INDEX "CircleTeacherAssignment_circleId_open_key" ON "CircleTeacherAssignment"("circleId") WHERE "endedAt" IS NULL;

-- Backfill: no history was kept before, so each circle's current teacher is taken to have
-- taught it since the circle was created (archived circles included).
INSERT INTO "CircleTeacherAssignment" ("id", "circleId", "accountId", "startedAt", "endedAt")
SELECT gen_random_uuid(), "id", "teacherAccountId", "createdAt", NULL FROM "Circle";
