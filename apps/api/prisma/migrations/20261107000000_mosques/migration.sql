-- CreateEnum
CREATE TYPE "MosqueStatus" AS ENUM ('ACTIVE', 'DEACTIVATED');

-- CreateTable
CREATE TABLE "Mosque" (
    "id" UUID NOT NULL,
    "name" TEXT NOT NULL,
    "status" "MosqueStatus" NOT NULL DEFAULT 'ACTIVE',
    "managerAccountId" UUID NOT NULL,
    "createdAt" TIMESTAMPTZ(3) NOT NULL,
    "deactivatedAt" TIMESTAMPTZ(3),

    CONSTRAINT "Mosque_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE INDEX "Mosque_managerAccountId_idx" ON "Mosque"("managerAccountId");

-- AddForeignKey
ALTER TABLE "Mosque" ADD CONSTRAINT "Mosque_managerAccountId_fkey" FOREIGN KEY ("managerAccountId") REFERENCES "Account"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

