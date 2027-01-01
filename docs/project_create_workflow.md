# Project Setup

```
mkdir workshop-service-order-management-api
cd workshop-service-order-management-api

npm init -y

npm install express cors helmet dotenv zod
npm install @prisma/client@7 @prisma/adapter-pg pg

npm install -D typescript tsx prisma@prev
npm install -D @types/node @types/express @types/cors
```

Prisma initialize:

`schema.prisma`

```
database db {
  provider = "postgresql"
}

generator client {
  provider = "prisma-client"
  output = "./generator"
}
```

```
npx prisma generate
```

TypeScript configuration:

```
npx tsc --init
```

# Recommended Folder Structure

```
workshop-service-order-management-api/
├── prisma/
│   ├── schema.prisma
│   └── seed.ts
├── src/
│   ├── app.ts
│   ├── server.ts
│   ├── config/
│   │   └── env.ts
│   ├── lib/
│   │   └── prisma.ts
│   ├── middlewares/
│   │   ├── error.middleware.ts
│   │   └── not-found.middleware.ts
│   └── modules/
│       └── transformers/
│           ├── transformer.routes.ts
│           ├── transformer.controller.ts
│           ├── transformer.service.ts
│           └── transformer.validation.ts
├── .env
├── .env.example
├── package.json
└── tsconfig.json
```

# Environment Configuration

```
DATABASE_URL="postgresql://postgres:postgres@localhost:5432/workshop_db?schema=public"
PORT=5000
NODE_ENV=development
```

# Prisma Schema

`prisma/schema.prisma`

```
generator client {
  provider = "prisma-client"
  output = "./generator"
}

datasource db {
  provider = "postgresql"
}

enum TransformerPhase {
  SINGLE_PHASE
  THREE_PHASE
}

model Manufacturer {
  id           String        @id @default(uuid()) @db.Uuid
  name         String        @unique @db.VarChar(100)
  transformers Transformer[]
  createdAt    DateTime      @default(now()) @map("created_at")
  updatedAt    DateTime      @updatedAt @map("updated_at")

  @@map("manufacturers")
}

model Transformer {
  id              String           @id @default(uuid()) @db.Uuid
  manufacturerId  String           @map("manufacturer_id") @db.Uuid
  serial          String           @db.VarChar(100)
  kva             Decimal          @db.Decimal(6, 1)
  phase           TransformerPhase
  manufactureYear Int              @map("manufacture_year")

  manufacturer Manufacturer @relation(fields:[manufacturerId],references: [id], onDelete: Restrict, onUpdate: Cascade)

  createdAt DateTime @default(now()) @map("created_at")
  updatedAt DateTime @updatedAt @map("updated_at")

  @@unique([manufacturerId, serial])
  @@index([serial])
  @@index([manufacturerId])
  @@map("transformers")
}
```

Run Again

```
npx prisma generate
```

# KVA Validation

`src/modules/transformers/transformer.validation.ts`

```
import { z } from "zod";

const singlePhaseKva = [5, 10, 15, 25, 37.5, 50, 75, 100, 167];
const threePhaseKva = [50, 100, 150, 200, 250, 300, 350, 500, 1000];

export const createTransformerSchema = z
  .object({
    manufacturerId: z.string().uuid(),
    serial: z.string().trim().min(1).max(100),
    kva: z.number().positive(),
    phase: z.enum(["SINGLE_PHASE", "THREE_PHASE"]),
    manufactureYear: z
      .number()
      .int()
      .min(1900)
      .max(new Date().getFullYear()),
  })
  .superRefine((data, context) => {
    const allowedKva =
      data.phase === "SINGLE_PHASE" ? singlePhaseKva : threePhaseKva;

    if (!allowedKva.includes(data.kva)) {
      context.addIssue({
        code: z.ZodIssueCode.custom,
        path: ["kva"],
        message: `Invalid KVA for ${data.phase}. Allowed values: ${allowedKva.join(
          ", ",
        )}`,
      });
    }
  });

export const transformerIdSchema = z.object({
  id: z.string().uuid(),
});
```

# Prisma Client

`src/lib/prisma.ts`

```
import { PrismaClient } from "@prisma/client";

export const prisma = new PrismaClient();
```

# Transformer Service

`src/modules/transformers/transformer.service.ts`

```
import { Prisma } from "@prisma/client";
import { prisma } from "../../lib/prisma";

interface CreateTransformerInput {
  manufacturerId: string;
  serial: string;
  kva: number;
  phase: "SINGLE_PHASE" | "THREE_PHASE";
  manufactureYear: number;
}

export async function createTransformer(
  input: CreateTransformerInput,
) {
  const manufacturer = await prisma.manufacturer.findUnique({
    where: {
      id: input.manufacturerId,
    },
  });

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
```

# Transformer Controller

`src/modules/transformers/transformer.controller.ts`

```
import { Request, Response, NextFunction } from "express";
import {
  createTransformerSchema,
  transformerIdSchema,
} from "./transformer.validation";
import * as transformerService from "./transformer.service";

export async function create(
  req: Request,
  res: Response,
  next: NextFunction,
) {
  try {
    const input = createTransformerSchema.parse(req.body);

    const transformer = await transformerService.createTransformer(input);

    res.status(201).json({
      success: true,
      message: "Transformer created successfully",
      data: transformer,
    });
  } catch (error) {
    next(error);
  }
}

export async function list(
  _req: Request,
  res: Response,
  next: NextFunction,
) {
  try {
    const transformers = await transformerService.getTransformers();

    res.status(200).json({
      success: true,
      message: "Transformers fetched successfully",
      data: transformers,
    });
  } catch (error) {
    next(error);
  }
}

export async function getById(
  req: Request,
  res: Response,
  next: NextFunction,
) {
  try {
    const { id } = transformerIdSchema.parse(req.params);

    const transformer = await transformerService.getTransformerById(id);

    if (!transformer) {
      return res.status(404).json({
        success: false,
        message: "Transformer not found",
      });
    }

    return res.status(200).json({
      success: true,
      message: "Transformer fetched successfully",
      data: transformer,
    });
  } catch (error) {
    next(error);
  }
}
```

# Transformer Controller

`src/modules/transformers/transformer.routes.ts`

```
import { Router } from "express";
import * as controller from "./transformer.controller";

const router = Router();

router.post("/", controller.create);
router.get("/", controller.list);
router.get("/:id", controller.getById);

export default router;
```

# Error Middleware

`src/middlewares/error.middlewares.ts`

```
import { NextFunction, Request, Response } from "express";
import { Prisma } from "@prisma/client";
import { ZodError } from "zod";

export function errorMiddleware(
  error: unknown,
  _req: Request,
  res: Response,
  _next: NextFunction,
) {
  if (error instanceof ZodError) {
    return res.status(400).json({
      success: false,
      message: "Validation failed",
      error: error.flatten(),
    });
  }

  if (
    error instanceof Prisma.PrismaClientKnownRequestError &&
    error.code === "P2002"
  ) {
    return res.status(409).json({
      success: false,
      message: "Transformer with this manufacturer and serial already exists",
    });
  }

  if (error instanceof Error && error.message === "MANUFACTURER_NOT_FOUND") {
    return res.status(404).json({
      success: false,
      message: "Manufacturer not found",
    });
  }

  console.error(error);

  return res.status(500).json({
    success: false,
    message: "Internal server error",
  });
}
```

# Express App

`src/app.ts`

```
import express from "express";
import cors from "cors";
import helmet from "helmet";

import transformerRoutes from "./modules/transformers/transformer.routes";
import { errorMiddleware } from "./middlewares/error.middleware";

const app = express();

app.use(helmet());
app.use(cors());
app.use(express.json());

app.get("/health", (_req, res) => {
  res.status(200).json({
    success: true,
    message: "Workshop API is running",
  });
});

app.use("/api/v1/transformers", transformerRoutes);

app.use(errorMiddleware);

export default app;
```

`src/server.ts`

```
import "dotenv/config";
import app from "./app";

const port = Number(process.env.PORT || 5000);

app.listen(port, () => {
  console.log(`API server running on port ${port}`);
});
```

# Package Scripts

`package.json`

```
{
  "scripts": {
    "dev": "tsx watch src/server.ts",
    "build": "tsc",
    "start": "node dist/server.js",
    "prisma:generate": "prisma generate",
    "prisma:migrate": "prisma migrate dev",
    "prisma:studio": "prisma studio",
     "prisma:seed": "tsx --env-file=.env prisma/seed.ts"
  }
}
```

# Docker Compose File

`docker-compose.yml`

```
services:
  postgres:
    image: postgres:16-alpine
    container_name: workshop-postgres
    restart: unless-stopped

    environment:
      POSTGRES_USER: workshop_user
      POSTGRES_PASSWORD: workshop_password
      POSTGRES_DB: workshop_db

    ports:
      - "5432:5432"

    volumes:
      - workshop_postgres_data:/var/lib/postgresql/data

    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U workshop_user -d workshop_db"]
      interval: 5s
      timeout: 5s
      retries: 10

volumes:
  workshop_postgres_data:
```

### PostgreSQL Container চালু
```
docker compose up -d
```
### PostgreSQL Container-এর Log
```
docker compose logs postgres
```

# Database Migration চালান
RUN Terminal 
```
npm run prisma:migrate
```

# Seed Data Insert
```prisma/seed.ts```
```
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
```
Run
```
npm run prisma:seed
```

# Express API
```
npm run dev
```

# Seed করা Manufacturer দিয়ে Transformer তৈরি

**Bash**
```
curl -X POST http://localhost:5000/api/v1/transformers \
  -H "Content-Type: application/json" \
  -d '{
    "manufacturerId": "078ac1fa-28b3-4d88-8f32-e011874e6b55",
    "serial": "TR-001",
    "kva": 100,
    "phase": "THREE_PHASE",
    "manufactureYear": 2020
  }'
```
**Powershell**
```
$body = @{
  manufacturerId = "4fb34f6b-4ad6-4444-8184-6b03519730b4"
  serial = "TR-001"
  kva = 100
  phase = "SINGLE_PHASE"
  manufactureYear = 2025
} | ConvertTo-Json

Invoke-RestMethod `
  -Uri "http://localhost:5000/api/v1/transformers" `
  -Method Post `
  -ContentType "application/json" `
  -Body $body
```