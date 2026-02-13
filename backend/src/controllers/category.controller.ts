import { Response, Request } from "express"
import { connectDB } from "../db/pool";

export const createCategory = async (req: Request, res: Response) => {
    try {
        const pool = await connectDB();
        if (!pool) {
            return res.status(500).json({ message: "Database connection failed" });
        }
        if (!req.user) {
            return res.status(401).json({ message: "Unauthorized" });
        }
        const { name, description } = req.body;
        const newCategory = await pool.request()
            .input("name", name)
            .input("description", description)
            .query("INSERT INTO categories (name, description, created_at, updated_at) OUTPUT INSERTED.* VALUES (@name, @description, GETDATE(), GETDATE())");
        res.status(201).json(newCategory.recordset[0]);
    } catch (error) {
        console.error("Error creating category:", error);
        res.status(500).json({ message: "Internal server error" });
    }
}

export const updateCategory = async (req: Request, res: Response) => {
    try {
        const pool = await connectDB();
        if (!pool) {
            return res.status(500).json({ message: "Database connection failed" });
        }
        if (!req.user) {
            return res.status(401).json({ message: "Unauthorized" });
        }
        const { id } = req.params;
        const { name, description } = req.body;
        const updatedCategory = await pool.request()
            .input("id", id)
            .input("name", name)
            .input("description", description)
            .query(
                "UPDATE categories SET name = @name, description = @description, updated_at = GETDATE() OUTPUT INSERTED.* WHERE id = @id"
            );
        if (updatedCategory.recordset.length === 0) {
            return res.status(404).json({ message: "Category not found" });
        }
        res.json(updatedCategory.recordset[0]);
    } catch (error) {
        console.error("Error updating category:", error);
        res.status(500).json({ message: "Internal server error" });
    }
}

export const deleteCategory = async (req: Request, res: Response) => {
    try {
        const pool = await connectDB();
        if (!pool) {
            return res.status(500).json({ message: "Database connection failed" });
        }
        if (!req.user) {
            return res.status(401).json({ message: "Unauthorized" });
        }
        const { id } = req.params;
        const deletedCategory = await pool.request()
            .input("id", id)
            .query("DELETE FROM categories OUTPUT DELETED.* WHERE id = @id");
        if (deletedCategory.recordset.length === 0) {
            return res.status(404).json({ message: "Category not found" });
        }
        res.json({ message: "Category deleted successfully" });
    } catch (error) {
        console.error("Error deleting category:", error);
        res.status(500).json({ message: "Internal server error" });
    }
}

export const getCategories = async (req: Request, res: Response) => {
    try {
        const pool = await connectDB();
        if (!pool) {
            return res.status(500).json({ message: "Database connection failed" });
        }
        const { search } = req.query;
        if (search) {
            const filteredCategories = await pool.request()
                .input("search", `%${String(search)}%`)
                .query("SELECT * FROM categories WHERE name LIKE @search OR description LIKE @search");
            return res.json(filteredCategories.recordset);
        }
        const allCategories = await pool.request().query("SELECT * FROM categories");
        res.json(allCategories.recordset);
    } catch (error) {
        console.error("Error fetching categories:", error);
        res.status(500).json({ message: "Internal server error" });
    }
}