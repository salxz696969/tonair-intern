import { Router } from "express";
import { authMiddleware } from "../middlewares/auth";
import { createCategory, deleteCategory, getCategories, updateCategory } from "../controllers/category.controller";

const router = Router();
router.get("/", getCategories);
router.post("/", authMiddleware, createCategory);
router.put("/", authMiddleware, updateCategory);
router.delete("/", authMiddleware, deleteCategory);

export default router;