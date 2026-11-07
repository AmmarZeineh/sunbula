-- CreateEnum
CREATE TYPE "PaperHistoryKind" AS ENUM ('JUZ', 'SURAH');

-- CreateTable
CREATE TABLE "PaperHistoryEntry" (
    "id" UUID NOT NULL,
    "studentId" UUID NOT NULL,
    "mosqueId" UUID NOT NULL,
    "kind" "PaperHistoryKind" NOT NULL,
    "number" INTEGER NOT NULL,
    "enteredBy" UUID NOT NULL,
    "enteredAt" TIMESTAMPTZ(3) NOT NULL,
    "revokedAt" TIMESTAMPTZ(3),
    "revokedBy" UUID,

    CONSTRAINT "PaperHistoryEntry_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE INDEX "PaperHistoryEntry_studentId_idx" ON "PaperHistoryEntry"("studentId");

-- CreateIndex
CREATE INDEX "PaperHistoryEntry_mosqueId_idx" ON "PaperHistoryEntry"("mosqueId");

-- AddForeignKey
ALTER TABLE "PaperHistoryEntry" ADD CONSTRAINT "PaperHistoryEntry_studentId_fkey" FOREIGN KEY ("studentId") REFERENCES "Student"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PaperHistoryEntry" ADD CONSTRAINT "PaperHistoryEntry_mosqueId_fkey" FOREIGN KEY ("mosqueId") REFERENCES "Mosque"("id") ON DELETE RESTRICT ON UPDATE CASCADE;


-- Partial unique index (not expressible in schema.prisma; keep it when diffing later migrations).
-- At most one active entry per juz or surah of a student; revoked rows may repeat.
CREATE UNIQUE INDEX "PaperHistoryEntry_studentId_kind_number_active_key" ON "PaperHistoryEntry"("studentId", "kind", "number") WHERE "revokedAt" IS NULL;
