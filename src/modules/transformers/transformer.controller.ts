import type { NextFunction, Request, Response } from "express";

import * as transformerService from "./transformer.service.js";
import {
  createTransformerSchema,
  transformerIdSchema,
} from "./transformer.validation.js";

export async function create(req: Request, res: Response, next: NextFunction) {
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

export async function list(_req: Request, res: Response, next: NextFunction) {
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

export async function getById(req: Request, res: Response, next: NextFunction) {
  try {
    const { id } = transformerIdSchema.parse(req.params);

    const transform = await transformerService.getTransformerById(id);

    if (!transform) {
      return res.status(404).json({
        success: false,
        message: "Transformer not found",
      });
    }

    return res.status(200).json({
      success: true,
      message: "Transformer fetch successfully",
      data: transform,
    });
  } catch (error) {
    next(error);
  }
}
