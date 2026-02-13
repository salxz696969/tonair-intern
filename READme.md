# Intern Project

Full-stack product management app with a Node.js/Express/TypeScript backend and a Flutter frontend.

## What is included
- Auth: signup, login, forgot password (OTP)
- Category management (CRUD)
- Product management (CRUD) with image upload
- Search, filter, and pagination in the product list

## Setup and Run

### Backend
1. Install dependencies:

```
cd backend
npm install
```

2. Create a `.env` file in [backend/.env](backend/.env) (example):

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

3. Run the server:

```
npm run dev
```

### Frontend
1. Install dependencies:

```
cd frontend
flutter pub get
```

2. Run the app:

```
flutter run
```

## API Base URL
The frontend base URL is set in [frontend/lib/api/api.dart](frontend/lib/api/api.dart).

- Android emulator: `http://10.0.2.2:4000`
- Other platforms: `http://localhost:4000`

Make sure the backend server runs on the same port as the frontend base URL (update the URL or `PORT` as needed).

## Optional Screenshots / Demo
- Add screenshots to a `docs/` folder and list them here.
- Example: `docs/demo.gif`
