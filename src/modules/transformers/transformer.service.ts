
import { Prisma } from "../../../prisma/generator/client.js";
import { prisma } from "../../lib/prisma.js";

interface CreateTransformerInput {
  manufacturerId: string;
  serial: string;
  kva: number;
  phase: "SINGLE_PHASE" | "THREE_PHASE";
  manufactureYear: number;
}

export async function createTransformer(input: CreateTransformerInput) {


const manufacturer = await prisma.manufacturer.findUnique({
    where: {
        id: input.manufacturerId
    }
})

  if (!manufacturer) {
    throw new Error("MANUFACTURER_NOT_FOUND");
  }

  return prisma.transformer.create({
    data: {
      manufacturerId: input.manufacturerId,
      serial: input.serial,
      kva: new Prisma.Decimal(input.kva),
      phase: input.phase,
      manufactureYear: input.manufactureYear,
    },
    include: {
      manufacturer: true,
    },
  });
}

export async function getTransformers() {
  return prisma.transformer.findMany({
    include: {
      manufacturer: true,
    },
    orderBy: {
      createdAt: "desc",
    },
  });
}

export async function getTransformerById(id: string) {
  return prisma.transformer.findUnique({
    where: { id },
    include: {
      manufacturer: true,
    },
  });
}
