-- CreateEnum
CREATE TYPE "TransformerPhase" AS ENUM ('SINGLE_PHASE', 'THREE_PHASE');

-- CreateTable
CREATE TABLE "manufacturers" (
    "id" UUID NOT NULL,
    "name" VARCHAR(100) NOT NULL,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "manufacturers_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "transformers" (
    "id" UUID NOT NULL,
    "manufacturer_id" UUID NOT NULL,
    "serial" VARCHAR(100) NOT NULL,
    "kva" DECIMAL(6,1) NOT NULL,
    "phase" "TransformerPhase" NOT NULL,
    "manufacture_year" INTEGER NOT NULL,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "transformers_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "manufacturers_name_key" ON "manufacturers"("name");

-- CreateIndex
CREATE INDEX "transformers_serial_idx" ON "transformers"("serial");

-- CreateIndex
CREATE INDEX "transformers_manufacturer_id_idx" ON "transformers"("manufacturer_id");

-- CreateIndex
CREATE UNIQUE INDEX "transformers_manufacturer_id_serial_key" ON "transformers"("manufacturer_id", "serial");

-- AddForeignKey
ALTER TABLE "transformers" ADD CONSTRAINT "transformers_manufacturer_id_fkey" FOREIGN KEY ("manufacturer_id") REFERENCES "manufacturers"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
