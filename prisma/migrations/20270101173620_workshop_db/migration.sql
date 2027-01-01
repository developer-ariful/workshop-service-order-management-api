-- CreateEnum
CREATE TYPE "TransformerPhase" AS ENUM ('SINGLE_PHASE', 'THREE_PHASE');

-- CreateEnum
CREATE TYPE "ReceiverCondition" AS ENUM ('GOOD', 'DAMAGE', 'SALVAGE');

-- CreateEnum
CREATE TYPE "Severity" AS ENUM ('LOW', 'MEDIUM', 'HIGH', 'CRITICAL');

-- CreateEnum
CREATE TYPE "ServiceOrderStatus" AS ENUM ('PENDING', 'IN_PROGRESS', 'PAUSED', 'COMPLETED', 'CANCELLED', 'ON_HOLD');

-- CreateEnum
CREATE TYPE "RepairStageStatus" AS ENUM ('PENDING', 'IN_PROGRESS', 'COMPLETED', 'FAILED', 'SKIPPED');

-- CreateEnum
CREATE TYPE "Priority" AS ENUM ('LOW', 'NORMAL', 'HIGH', 'URGENT');

-- CreateEnum
CREATE TYPE "ApprovalStep" AS ENUM ('INITIAL_ASSESSMENT', 'COST_APPROVAL', 'REPAIR_START', 'PRE_OIL_TEST', 'FINAL_APPROVAL');

-- CreateEnum
CREATE TYPE "ApprovalStatus" AS ENUM ('PENDING', 'APPROVED', 'REJECTED', 'CONDITION');

-- CreateEnum
CREATE TYPE "OilTestStatus" AS ENUM ('PENDING', 'IN_PROGRESS', 'PASSED', 'FAILED', 'CONDITION');

-- CreateEnum
CREATE TYPE "UserRole" AS ENUM ('LINEMAN_GRADE_1', 'LINE_TECHNICIAN', 'JUNIOR_ENGINEER', 'ASSISTANT_JUNIOR_ENGINEER', 'AGM_EC', 'DGM_TECH', 'GM');

-- CreateEnum
CREATE TYPE "WorkerType" AS ENUM ('SKILLED', 'UNSKILLED');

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

-- CreateTable
CREATE TABLE "users" (
    "id" UUID NOT NULL,
    "name" VARCHAR(100) NOT NULL,
    "email" VARCHAR(100) NOT NULL,
    "phone" VARCHAR(20) NOT NULL,
    "password" VARCHAR(255) NOT NULL,
    "designation" VARCHAR(100) NOT NULL,
    "role" "UserRole" NOT NULL,
    "office" VARCHAR(100) NOT NULL,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "users_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "workers" (
    "id" UUID NOT NULL,
    "name" VARCHAR(100) NOT NULL,
    "phone" VARCHAR(20) NOT NULL,
    "backup_phone_number" VARCHAR(20),
    "address" TEXT NOT NULL,
    "picture_url" VARCHAR(255),
    "worker_type" "WorkerType" NOT NULL,
    "educational_qualification" VARCHAR(100),
    "join_date" DATE NOT NULL,
    "promotion_date" DATE,
    "join_reference_by" VARCHAR(100),
    "is_active" BOOLEAN NOT NULL DEFAULT true,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "workers_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "transformer_receiving" (
    "id" UUID NOT NULL,
    "transformer_id" UUID NOT NULL,
    "received_by" UUID NOT NULL,
    "received_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "condition" "ReceiverCondition" NOT NULL,
    "notes" TEXT,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "transformer_receiving_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "salvage_damage_details" (
    "id" UUID NOT NULL,
    "receiving_id" UUID NOT NULL,
    "transformer_id" UUID NOT NULL,
    "damageType" VARCHAR(100) NOT NULL,
    "severity" "Severity" NOT NULL,
    "description" TEXT NOT NULL,
    "estimated_repair_cost" DECIMAL(10,2) NOT NULL,
    "is_salvageable" BOOLEAN NOT NULL,
    "salvage_value" DECIMAL(10,2),
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "salvage_damage_details_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "service_orders" (
    "id" UUID NOT NULL,
    "transformer_id" UUID NOT NULL,
    "receiving_id" UUID NOT NULL,
    "created_by" UUID NOT NULL,
    "status" "ServiceOrderStatus" NOT NULL DEFAULT 'PENDING',
    "priority" "Priority" NOT NULL DEFAULT 'NORMAL',
    "estimated_cost" DECIMAL(10,2),
    "actual_cost" DECIMAL(10,2),
    "started_at" TIMESTAMP(3),
    "completed_at" TIMESTAMP(3),
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "service_orders_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "repair_stages" (
    "id" UUID NOT NULL,
    "service_order_id" UUID NOT NULL,
    "stage_number" INTEGER NOT NULL,
    "stageName" VARCHAR(100) NOT NULL,
    "description" TEXT,
    "status" "RepairStageStatus" NOT NULL DEFAULT 'PENDING',
    "expected_days" INTEGER,
    "actual_days" INTEGER,
    "started_at" TIMESTAMP(3),
    "completed_at" TIMESTAMP(3),
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "repair_stages_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "service_order_assignments" (
    "id" UUID NOT NULL,
    "service_order_id" UUID NOT NULL,
    "worker_id" UUID NOT NULL,
    "assigned_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "completed_at" TIMESTAMP(3),
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "service_order_assignments_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "parts" (
    "id" UUID NOT NULL,
    "name" VARCHAR(100) NOT NULL,
    "description" TEXT,
    "unit_price" DECIMAL(10,2) NOT NULL,
    "quantity" INTEGER NOT NULL DEFAULT 0,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "parts_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "order_parts" (
    "id" UUID NOT NULL,
    "service_order_id" UUID NOT NULL,
    "part_id" UUID NOT NULL,
    "quantity" INTEGER NOT NULL,
    "unit_price" DECIMAL(10,2) NOT NULL,
    "total_price" DECIMAL(10,2) NOT NULL,
    "used_at" TIMESTAMP(3),
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "order_parts_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "approvals" (
    "id" UUID NOT NULL,
    "service_order_id" UUID NOT NULL,
    "approvalStep" "ApprovalStep" NOT NULL,
    "approved_by" UUID NOT NULL,
    "status" "ApprovalStatus" NOT NULL DEFAULT 'PENDING',
    "notes" TEXT,
    "approved_at" TIMESTAMP(3),
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "approvals_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "oil_tests" (
    "id" UUID NOT NULL,
    "service_order_id" UUID NOT NULL,
    "transformer_id" UUID NOT NULL,
    "test_date" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "moisture_content" DECIMAL(5,2),
    "acid_number" DECIMAL(5,2),
    "breakdown_voltage" DECIMAL(5,2),
    "interfacial_tension" DECIMAL(5,2),
    "viscosity" DECIMAL(5,2),
    "testStatus" "OilTestStatus" NOT NULL DEFAULT 'PENDING',
    "remarks" TEXT,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "oil_tests_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "manufacturers_name_key" ON "manufacturers"("name");

-- CreateIndex
CREATE INDEX "transformers_serial_idx" ON "transformers"("serial");

-- CreateIndex
CREATE INDEX "transformers_manufacturer_id_idx" ON "transformers"("manufacturer_id");

-- CreateIndex
CREATE UNIQUE INDEX "transformers_manufacturer_id_serial_key" ON "transformers"("manufacturer_id", "serial");

-- CreateIndex
CREATE UNIQUE INDEX "users_email_key" ON "users"("email");

-- CreateIndex
CREATE UNIQUE INDEX "users_phone_key" ON "users"("phone");

-- CreateIndex
CREATE INDEX "users_phone_idx" ON "users"("phone");

-- CreateIndex
CREATE INDEX "users_role_idx" ON "users"("role");

-- CreateIndex
CREATE UNIQUE INDEX "workers_phone_key" ON "workers"("phone");

-- CreateIndex
CREATE INDEX "workers_phone_idx" ON "workers"("phone");

-- CreateIndex
CREATE INDEX "workers_worker_type_idx" ON "workers"("worker_type");

-- CreateIndex
CREATE INDEX "workers_is_active_idx" ON "workers"("is_active");

-- CreateIndex
CREATE INDEX "transformer_receiving_transformer_id_idx" ON "transformer_receiving"("transformer_id");

-- CreateIndex
CREATE INDEX "transformer_receiving_received_by_idx" ON "transformer_receiving"("received_by");

-- CreateIndex
CREATE INDEX "salvage_damage_details_receiving_id_idx" ON "salvage_damage_details"("receiving_id");

-- CreateIndex
CREATE INDEX "salvage_damage_details_transformer_id_idx" ON "salvage_damage_details"("transformer_id");

-- CreateIndex
CREATE INDEX "service_orders_transformer_id_idx" ON "service_orders"("transformer_id");

-- CreateIndex
CREATE INDEX "service_orders_receiving_id_idx" ON "service_orders"("receiving_id");

-- CreateIndex
CREATE INDEX "service_orders_status_idx" ON "service_orders"("status");

-- CreateIndex
CREATE INDEX "repair_stages_service_order_id_idx" ON "repair_stages"("service_order_id");

-- CreateIndex
CREATE UNIQUE INDEX "repair_stages_service_order_id_stage_number_key" ON "repair_stages"("service_order_id", "stage_number");

-- CreateIndex
CREATE INDEX "service_order_assignments_service_order_id_idx" ON "service_order_assignments"("service_order_id");

-- CreateIndex
CREATE INDEX "service_order_assignments_worker_id_idx" ON "service_order_assignments"("worker_id");

-- CreateIndex
CREATE UNIQUE INDEX "parts_name_key" ON "parts"("name");

-- CreateIndex
CREATE INDEX "order_parts_service_order_id_idx" ON "order_parts"("service_order_id");

-- CreateIndex
CREATE INDEX "order_parts_part_id_idx" ON "order_parts"("part_id");

-- CreateIndex
CREATE INDEX "approvals_service_order_id_idx" ON "approvals"("service_order_id");

-- CreateIndex
CREATE INDEX "approvals_approvalStep_idx" ON "approvals"("approvalStep");

-- CreateIndex
CREATE UNIQUE INDEX "approvals_service_order_id_approvalStep_key" ON "approvals"("service_order_id", "approvalStep");

-- CreateIndex
CREATE INDEX "oil_tests_service_order_id_idx" ON "oil_tests"("service_order_id");

-- CreateIndex
CREATE INDEX "oil_tests_transformer_id_idx" ON "oil_tests"("transformer_id");

-- AddForeignKey
ALTER TABLE "transformers" ADD CONSTRAINT "transformers_manufacturer_id_fkey" FOREIGN KEY ("manufacturer_id") REFERENCES "manufacturers"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "transformer_receiving" ADD CONSTRAINT "transformer_receiving_transformer_id_fkey" FOREIGN KEY ("transformer_id") REFERENCES "transformers"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "transformer_receiving" ADD CONSTRAINT "transformer_receiving_received_by_fkey" FOREIGN KEY ("received_by") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "salvage_damage_details" ADD CONSTRAINT "salvage_damage_details_receiving_id_fkey" FOREIGN KEY ("receiving_id") REFERENCES "transformer_receiving"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "salvage_damage_details" ADD CONSTRAINT "salvage_damage_details_transformer_id_fkey" FOREIGN KEY ("transformer_id") REFERENCES "transformers"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "service_orders" ADD CONSTRAINT "service_orders_transformer_id_fkey" FOREIGN KEY ("transformer_id") REFERENCES "transformers"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "service_orders" ADD CONSTRAINT "service_orders_receiving_id_fkey" FOREIGN KEY ("receiving_id") REFERENCES "transformer_receiving"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "service_orders" ADD CONSTRAINT "service_orders_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "repair_stages" ADD CONSTRAINT "repair_stages_service_order_id_fkey" FOREIGN KEY ("service_order_id") REFERENCES "service_orders"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "service_order_assignments" ADD CONSTRAINT "service_order_assignments_service_order_id_fkey" FOREIGN KEY ("service_order_id") REFERENCES "service_orders"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "service_order_assignments" ADD CONSTRAINT "service_order_assignments_worker_id_fkey" FOREIGN KEY ("worker_id") REFERENCES "workers"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "order_parts" ADD CONSTRAINT "order_parts_service_order_id_fkey" FOREIGN KEY ("service_order_id") REFERENCES "service_orders"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "order_parts" ADD CONSTRAINT "order_parts_part_id_fkey" FOREIGN KEY ("part_id") REFERENCES "parts"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "approvals" ADD CONSTRAINT "approvals_service_order_id_fkey" FOREIGN KEY ("service_order_id") REFERENCES "service_orders"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "approvals" ADD CONSTRAINT "approvals_approved_by_fkey" FOREIGN KEY ("approved_by") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "oil_tests" ADD CONSTRAINT "oil_tests_service_order_id_fkey" FOREIGN KEY ("service_order_id") REFERENCES "service_orders"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "oil_tests" ADD CONSTRAINT "oil_tests_transformer_id_fkey" FOREIGN KEY ("transformer_id") REFERENCES "transformers"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
