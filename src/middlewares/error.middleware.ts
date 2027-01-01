import { ZodError } from "zod";
import { Prisma } from "../../prisma/generator/client.js";
import type { NextFunction, Request, Response } from "express";

export function errorMiddleware(error: unknown, _req: Request, res: Response, _next:NextFunction) {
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

  console.log(error);

  return res.status(500).json({
    success: false,
    message: "Internal server error",
  });
}
