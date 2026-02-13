import { Request, Response } from "express";
import { connectDB } from "../db/pool";
import fs from "fs-extra";
import path from "path";

export const createProduct = async (req: Request, res: Response) => {
    try {
        const pool = await connectDB();
        if (!pool) {
            return res.status(500).json({ message: "Database connection failed" });
        }
        if (!req.user) {
            return res.status(401).json({ message: "Unauthorized" });
        }
        if (!req.file) {
            return res.status(400).json({ message: "Image file is required" });
        }
        const { name, price, description, category_id } = req.body;
        const image_url = path.basename(req.file.path);
        const newProduct = await pool.request()
            .input("name", name)
            .input("price", price)
            .input("description", description)
            .input("category_id", category_id)
            .input("image_url", image_url)
            .query("INSERT INTO products (name, price, description, category_id, image_url, created_at, updated_at) OUTPUT INSERTED.* VALUES (@name, @price, @description, @category_id, @image_url, GETDATE(), GETDATE())");
        res.status(201).json(newProduct.recordset[0]);
    } catch (error) {
        console.error("Error creating product:", error);
        res.status(500).json({ message: "Internal server error" });
    }
}

export const updateProduct = async (req: Request, res: Response) => {
    try {
        const pool = await connectDB();
        if (!pool) {
            return res.status(500).json({ message: "Database connection failed" });
        }
        if (!req.user) {
            return res.status(401).json({ message: "Unauthorized" });
        }
        const { id } = req.params;
        const { name, price, description, category_id } = req.body;
        const image_url = req.file ? path.basename(req.file.path) : undefined;
        if (!image_url) {
            const updatedWithoutImage = await pool.request().input("id", id)
                .input("name", name)
                .input("price", price)
                .input("description", description)
                .input("category_id", category_id)
                .query(
                    "UPDATE products SET name = @name, price = @price, description = @description, category_id = @category_id, updated_at = GETDATE() OUTPUT INSERTED.* WHERE id = @id"
                );
            if (updatedWithoutImage.recordset.length === 0) {
                return res.status(404).json({ message: "Product not found" });
            }
            return res.json(updatedWithoutImage.recordset[0]);
        }
        const updatedProduct = await pool.request()
            .input("id", id)
            .input("name", name)
            .input("price", price)
            .input("description", description)
            .input("category_id", category_id)
            .input("image_url", image_url)
            .query(
                "UPDATE products SET name = @name, price = @price, description = @description, category_id = @category_id, image_url = @image_url, updated_at = GETDATE() OUTPUT INSERTED.* WHERE id = @id"
            );
        if (updatedProduct.recordset.length === 0) {
            return res.status(404).json({ message: "Product not found" });
        }
        res.json(updatedProduct.recordset[0]);
    } catch (error) {
        console.error("Error updating product:", error);
        res.status(500).json({ message: "Internal server error" });
    }
}

export const deleteProduct = async (req: Request, res: Response) => {
    try {
        const pool = await connectDB();
        if (!pool) {
            return res.status(500).json({ message: "Database connection failed" });
        }
        if (!req.user) {
            return res.status(401).json({ message: "Unauthorized" });
        }
        const { id } = req.params;
        const deletedProduct = await pool.request()
            .input("id", id)
            .query("DELETE FROM products OUTPUT DELETED.* WHERE id = @id");
        if (deletedProduct.recordset.length === 0) {
            return res.status(404).json({ message: "Product not found" });
        }
        if (deletedProduct.recordset[0].image_url) {
            await fs.remove(path.join(__dirname, "../upload/images", deletedProduct.recordset[0].image_url));
        }
        res.json({ message: "Product deleted successfully" });
    } catch (error) {
        console.error("Error deleting product:", error);
        res.status(500).json({ message: "Internal server error" });
    }
}

export const getProducts = async (req: Request, res: Response) => {
    try {
        const pool = await connectDB();
        if (!pool) {
            return res.status(500).json({ message: "Database connection failed" });
        }
        const { search, name, price, page, limit, category_id } = req.query;
        const pageNum = page ? Number(page) : 1;
        const limitNum = limit ? Number(limit) : 10;
        const offset = (pageNum - 1) * limitNum;

        let query = "SELECT products.*, categories.name AS category_name FROM products JOIN categories ON products.category_id = categories.id";
        const conditions: string[] = [];
        const request = pool.request();

        if (search) {
            request.input("search", `%${String(search)}%`);
            conditions.push("(products.name LIKE @search OR products.description LIKE @search)");
        }

        if (name) {
            request.input("name", `%${String(name)}%`);
            conditions.push("products.name LIKE @name");
        }

        if (price) {
            request.input("price", Number(price));
            conditions.push("products.price <= @price");
        }

        if (category_id && category_id != "0") {
            request.input("category_id", Number(category_id));
            conditions.push("products.category_id = @category_id");
        }

        if (conditions.length > 0) {
            query += ` WHERE ${conditions.join(" AND ")}`;
        }

        query += " ORDER BY products.id OFFSET @offset ROWS FETCH NEXT @limit ROWS ONLY";

        request.input("offset", offset);
        request.input("limit", limitNum);

        const products = await request.query(query);
        res.json(products.recordset);
    } catch (error) {
        console.error("Error fetching products:", error);
        res.status(500).json({ message: "Internal server error" });
    }
}