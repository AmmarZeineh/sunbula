-- CreateEnum
CREATE TYPE "Grade" AS ENUM ('EXCELLENT', 'VERY_GOOD', 'GOOD', 'REPEAT');

-- CreateEnum
CREATE TYPE "MistakeType" AS ENUM ('FORGOT', 'DIACRITICS', 'PRONUNCIATION', 'HESITATION', 'TAJWEED', 'PROMPTED');

-- CreateTable
CREATE TABLE "Recitation" (
    "id" UUID NOT NULL,
    "idempotencyKey" UUID NOT NULL,
    "studentId" UUID NOT NULL,
    "circleId" UUID NOT NULL,
    "mosqueId" UUID NOT NULL,
    "sessionId" UUID,
    "recordedBy" UUID NOT NULL,
    "recordedAt" TIMESTAMPTZ(3) NOT NULL,
    "updatedAt" TIMESTAMPTZ(3) NOT NULL,
    "fromSurah" INTEGER NOT NULL,
    "fromAyah" INTEGER NOT NULL,
    "toSurah" INTEGER NOT NULL,
    "toAyah" INTEGER NOT NULL,
    "fromGlobal" INTEGER NOT NULL,
    "toGlobal" INTEGER NOT NULL,
    "grade" "Grade" NOT NULL,
    "note" TEXT,

    CONSTRAINT "Recitation_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Mistake" (
    "id" UUID NOT NULL,
    "recitationId" UUID NOT NULL,
    "surah" INTEGER NOT NULL,
    "ayah" INTEGER NOT NULL,
    "word" INTEGER NOT NULL,
    "type" "MistakeType" NOT NULL,

    CONSTRAINT "Mistake_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "Recitation_idempotencyKey_key" ON "Recitation"("idempotencyKey");

-- CreateIndex
CREATE INDEX "Recitation_studentId_recordedAt_id_idx" ON "Recitation"("studentId", "recordedAt" DESC, "id" DESC);

-- CreateIndex
CREATE INDEX "Recitation_mosqueId_idx" ON "Recitation"("mosqueId");

-- CreateIndex
CREATE INDEX "Recitation_circleId_idx" ON "Recitation"("circleId");

-- CreateIndex
CREATE INDEX "Recitation_sessionId_idx" ON "Recitation"("sessionId");

-- CreateIndex
CREATE UNIQUE INDEX "Mistake_recitationId_surah_ayah_word_key" ON "Mistake"("recitationId", "surah", "ayah", "word");

-- AddForeignKey
ALTER TABLE "Recitation" ADD CONSTRAINT "Recitation_studentId_fkey" FOREIGN KEY ("studentId") REFERENCES "Student"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Recitation" ADD CONSTRAINT "Recitation_circleId_fkey" FOREIGN KEY ("circleId") REFERENCES "Circle"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Recitation" ADD CONSTRAINT "Recitation_mosqueId_fkey" FOREIGN KEY ("mosqueId") REFERENCES "Mosque"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Recitation" ADD CONSTRAINT "Recitation_sessionId_fkey" FOREIGN KEY ("sessionId") REFERENCES "Session"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Mistake" ADD CONSTRAINT "Mistake_recitationId_fkey" FOREIGN KEY ("recitationId") REFERENCES "Recitation"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

