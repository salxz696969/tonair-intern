import multer from "multer";
import path from "path";
const storage = multer.diskStorage({
    destination: (req, file, cb) => {
        cb(null, path.join(__dirname, "../upload/images"));
    },
    filename: (req, file, cb) => {
        const ext = path.extname(file.originalname);
        const productCode = req.body.productCode || Date.now().toString();
        cb(null, `${productCode}${ext}`);
    },
});

export const upload = multer({ storage });