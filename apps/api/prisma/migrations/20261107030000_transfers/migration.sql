-- CreateTable
CREATE TABLE "TransferCode" (
    "id" UUID NOT NULL,
    "studentId" UUID NOT NULL,
    "codeHash" TEXT NOT NULL,
    "expiresAt" TIMESTAMPTZ(3) NOT NULL,
    "usedAt" TIMESTAMPTZ(3),
    "revokedAt" TIMESTAMPTZ(3),
    "createdBy" UUID NOT NULL,
    "createdAt" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "TransferCode_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "TransferCode_codeHash_key" ON "TransferCode"("codeHash");

-- CreateIndex
CREATE INDEX "TransferCode_studentId_idx" ON "TransferCode"("studentId");

-- AddForeignKey
ALTER TABLE "TransferCode" ADD CONSTRAINT "TransferCode_studentId_fkey" FOREIGN KEY ("studentId") REFERENCES "Student"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

