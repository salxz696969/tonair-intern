# Product Management API

Simple REST API built with Node.js, Express, TypeScript, and MSSQL.

## Features
- JWT authentication (signup / login)
- Forgot password with OTP (email)
- Category CRUD
- Product CRUD
- Image upload (stored locally)
- Search, filter, pagination

## Image Storage
Product images are stored locally in:

```
src/upload/images
```

Only the image filename is saved in the database.

## Environment Variables (.env)
```
PORT=5000

DB_SERVER=localhost
DB_NAME=your_database
DB_USER=sa
DB_PASSWORD=your_password
DB_PORT=1433

JWT_SECRET=your_secret_key

EMAIL_ADDRESS=your_gmail@gmail.com
EMAIL_PASSWORD=your_app_password
```

## Install and Run
```
npm install
npm run dev
```

## Authentication
Protected routes require:

```
Authorization: Bearer <token>
```

## Main Routes

### Auth
- POST /auth/signup
- POST /auth/login
- POST /auth/forget-password
- POST /auth/reset-password

### Categories
- GET /categories
- POST /categories (Protected)
- PUT /categories/:id (Protected)
- DELETE /categories/:id (Protected)

### Products
- GET /products
- POST /products (Protected, multipart/form-data with image)
- PUT /products/:id (Protected)
- DELETE /products/:id (Protected)