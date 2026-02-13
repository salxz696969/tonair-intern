import { Router } from "express";
import { forgetPassword, login, resetPassword, signp } from "../controllers/auth.controller";

const router = Router();
router.post("/signup", signp);
router.post("/login", login);
router.post("/forget-password", forgetPassword);
router.post("/reset-password", resetPassword);

export default router;