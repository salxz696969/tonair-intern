import { Request, Response } from "express";
import bcrypt from "bcrypt";
import crypto from "crypto";
import { transporter } from "../otp/transporter";
import { connectDB } from "../db/pool";
import jwt from "jsonwebtoken";

export const signp = async (req: Request, res: Response) => {
    try {
        const { username, email, password } = req.body;
        const pool = await connectDB();
        if (!pool) {
            return res.status(500).json({ message: "Database connection failed" });
        }
        const existingUser = await pool
            .request()
            .input("email", email)
            .query("SELECT * FROM users WHERE email = @email");

        if (existingUser.recordset.length > 0) {
            return res.status(400).json({ message: "Email already exists" });
        }
        const hashedPassword = await bcrypt.hash(password, 10);
        const newUser = await pool
            .request()
            .input("username", username)
            .input("email", email)
            .input("password", hashedPassword)
            .query("INSERT INTO users (username, email, password) OUTPUT INSERTED.* VALUES (@username, @email, @password)");
        const token = jwt.sign(
            { id: newUser.recordset[0].id, email: newUser.recordset[0].email },
            process.env.JWT_SECRET!,
            { expiresIn: "1h" }
        );
        res.status(201).json({ ...newUser.recordset[0], token });
    } catch (error) {
        console.error("Error signing up:", error);
        res.status(500).json({ message: "Internal server error" });
    }
}

export const login = async (req: Request, res: Response) => {
    try {
        const pool = await connectDB();
        if (!pool) {
            return res.status(500).json({ message: "Database connection failed" });
        }
        const { email, password } = req.body;
        const user = await pool.request().input("email", email)
            .query(
                "SELECT * FROM users WHERE email = @email"
            );
        if (user.recordset.length === 0) {
            return res.status(400).json({ message: "Invalid email or password" });
        }
        const validPassword = await bcrypt.compare(password, user.recordset[0].password);
        if (!validPassword) {
            return res.status(400).json({ message: "Invalid email or password" });
        }
        const token = jwt.sign(
            { id: user.recordset[0].id, email: user.recordset[0].email },
            process.env.JWT_SECRET!,
            { expiresIn: "1h" }
        );
        res.json({ ...user.recordset[0], token }).status(200);
    } catch (error) {
        console.error("Error logging in:", error);
        res.status(500).json({ message: "Internal server error" });
    }
}

export const forgetPassword = async (req: Request, res: Response) => {
    try {
        const { email } = req.body;
        const pool = await connectDB();
        if (!pool) {
            return res.status(500).json({ message: "Database connection failed" });
        }
        const user = await pool.request().input("email", email)
            .query("SELECT * FROM users WHERE email = @email");
        if (user.recordset.length === 0) {
            return res.status(400).json({ message: "Email not found" });
        }
        const otp = crypto.randomInt(100000, 999999).toString();
        const expireTime = new Date(Date.now() + 15 * 60 * 1000);
        await pool.request()
            .input("email", email)
            .input("otp", otp)
            .input("expireTime", expireTime)
            .query("INSERT INTO reset_password (email, otp, expire_time, created_at, updated_at) VALUES (@email, @otp, @expireTime, GETDATE(), GETDATE())");

        await transporter.sendMail({
            from: process.env.EMAIL_ADDRESS,
            to: email,
            subject: "Password Reset OTP",
            text: `Your OTP for password reset is: ${otp}. It will expire in 15 minutes.`
        });

        res.json({ message: "OTP sent to email" }).status(200);
    } catch (error) {
        console.error("Error in forget password:", error);
        res.status(500).json({ message: "Internal server error" });
    }
}

export const resetPassword = async (req: Request, res: Response) => {
    try {
        const { email, otp, newPassword } = req.body;
        const pool = await connectDB();
        if (!pool) {
            return res.status(500).json({ message: "Database connection failed" });
        }
        const record = await pool.request().input("email", email)
            .input("otp", otp)
            .query(
                "SELECT * FROM reset_password WHERE email = @email AND otp = @otp"
            );
        if (record.recordset.length === 0) {
            return res.status(400).json({ message: "Invalid OTP" });
        }
        const hashedPassword = await bcrypt.hash(newPassword, 10);
        await pool.request()
            .input("email", email)
            .input("password", hashedPassword)
            .query("UPDATE users SET password = @password WHERE email = @email");

        const token = jwt.sign(
            { id: record.recordset[0].id, email: record.recordset[0].email },
            process.env.JWT_SECRET!,
            { expiresIn: "1h" }
        );

        res.json({ message: "Password reset successful", token }).status(200);
    } catch (error) {
        console.error("Error resetting password:", error);
        res.status(500).json({ message: "Internal server error" });
    }
}