import express from "express";
import cors from "cors";
import { config } from "./config";
import authRoutes from "./routes/auth.route";
import categoryRoutes from "./routes/category.route";
import productRoutes from "./routes/product.route";
import path from "path";

const app = express();
const PORT = config.PORT || 3000;

app.use(express.json());
app.use(cors());
app.use("/auth", authRoutes);
app.use("/categories", categoryRoutes);
app.use("/products", productRoutes);
app.use("/images", express.static(path.join(__dirname, "./upload/images")));

app.listen(PORT, () => {
    console.log(`Server is running on http://localhost:${PORT}`);
});