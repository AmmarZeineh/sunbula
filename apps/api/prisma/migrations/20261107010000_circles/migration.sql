-- CreateEnum
CREATE TYPE "CircleStatus" AS ENUM ('ACTIVE', 'ARCHIVED');

-- CreateTable
CREATE TABLE "Circle" (
    "id" UUID NOT NULL,
    "mosqueId" UUID NOT NULL,
    "name" TEXT NOT NULL,
    "teacherAccountId" UUID NOT NULL,
    "scheduleDays" INTEGER[],
    "status" "CircleStatus" NOT NULL DEFAULT 'ACTIVE',
    "createdAt" TIMESTAMPTZ(3) NOT NULL,
    "archivedAt" TIMESTAMPTZ(3),

    CONSTRAINT "Circle_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE INDEX "Circle_mosqueId_idx" ON "Circle"("mosqueId");

-- CreateIndex
CREATE INDEX "Circle_teacherAccountId_idx" ON "Circle"("teacherAccountId");

-- AddForeignKey
ALTER TABLE "Circle" ADD CONSTRAINT "Circle_mosqueId_fkey" FOREIGN KEY ("mosqueId") REFERENCES "Mosque"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Circle" ADD CONSTRAINT "Circle_teacherAccountId_fkey" FOREIGN KEY ("teacherAccountId") REFERENCES "Account"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

