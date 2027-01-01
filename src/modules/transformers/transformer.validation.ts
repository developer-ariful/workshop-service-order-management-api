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