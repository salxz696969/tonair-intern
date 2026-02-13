import { Router } from "express";
import { createProduct, deleteProduct, getProducts, updateProduct } from "../controllers/product.controller";
import { authMiddleware } from "../middlewares/auth";
import { upload } from "../multer";

const router = Router();
router.get("/", getProducts);
router.post("/", authMiddleware, upload.single("image"), createProduct);
router.put("/", authMiddleware, upload.single("image"), updateProduct);
router.delete("/", authMiddleware, deleteProduct);

export default router;