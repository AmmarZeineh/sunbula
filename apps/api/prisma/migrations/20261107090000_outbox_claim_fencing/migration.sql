-- AlterTable
ALTER TABLE "OutboxEvent" ADD COLUMN     "claimToken" UUID,
ADD COLUMN     "nextAttemptAt" TIMESTAMPTZ(3);

