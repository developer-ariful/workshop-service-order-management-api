import { PrismaPg } from "@prisma/adapter-pg";
import { PrismaClient } from "./generator/client.js"


const adapter = new PrismaPg({
    connectionString: process.env.DATABASE_URL!,
})

const prisma = new PrismaClient({adapter});

async function main() {
  const manufacturers = [
    { name: "VE" },
    { name: "TV" },
    { name: "TS" },
    { name: "Toshiba" },
  ];

  for (const manufacturer of manufacturers) {
    await prisma.manufacturer.upsert({
      where: {
        name: manufacturer.name,
      },
      update: {},
      create: manufacturer,
    });
  }

  console.log("Manufacturer seed completed");
}

main()
  .catch((error) => {
    console.error(error);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });