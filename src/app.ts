import express from "express";
import cors from "cors";

import transformerRoutes from "./modules/transformers/transformer.routes.js";
import { errorMiddleware } from "./middlewares/error.middleware.js";

const app = express();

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
