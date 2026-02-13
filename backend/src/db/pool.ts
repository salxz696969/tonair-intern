import sql from "mssql";
import { config } from "../config";
const configDB = {
    user: config.DB_USER as string,
    password: config.DB_PASSWORD as string,
    server: config.DB_SERVER as string,
    database: config.DB_NAME as string,
    port: Number(config.DB_PORT),
    options: {
        encrypt: false,
        trustServerCertificate: true
    },
    pool: {
        max: 10,
        min: 0,
        idleTimeoutMillis: 30000
    }
};

export const connectDB = async () => {
    try {
        const pool = await sql.connect(configDB);
        return pool;
    } catch (err) {
        console.error("Database connection failed:", err);
    }
}
