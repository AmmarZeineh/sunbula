-- CreateTable
CREATE TABLE "StudentCreationKey" (
    "idempotencyKey" UUID NOT NULL,
    "studentId" UUID NOT NULL,
    "submissionHash" TEXT NOT NULL,
    "createdAt" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "StudentCreationKey_pkey" PRIMARY KEY ("idempotencyKey")
);

-- CreateIndex
CREATE UNIQUE INDEX "StudentCreationKey_studentId_key" ON "StudentCreationKey"("studentId");

-- AddForeignKey
ALTER TABLE "StudentCreationKey" ADD CONSTRAINT "StudentCreationKey_studentId_fkey" FOREIGN KEY ("studentId") REFERENCES "Student"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

