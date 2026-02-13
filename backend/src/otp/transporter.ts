import nodemailer from "nodemailer";
import { config } from "../config";
export const transporter = nodemailer.createTransport({
    service: "gmail",
    auth: {
        user: config.EMAIL_ADDRESS as string,
        pass: config.EMAIL_PASSWORD as string,
    },
});
