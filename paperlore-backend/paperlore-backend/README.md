# PAPERLORE Backend (Node.js + Express + MySQL)

## 1. Requirements
- Node.js 18+
- MySQL 8+
- MySQL Workbench (recommended)

## 2. Install
Open this folder in VS Code, then run:
```bash
npm install
```
Copy `.env.example` to `.env`, then set your MySQL password and a long JWT secret.

## 3. Import database
In MySQL Workbench:
1. Open a connection to your local MySQL server.
2. Select **Server > Data Import** or open `database/paperlore_db.sql`.
3. Execute the whole SQL script.
4. Confirm that schema `paperlore_db` and its five tables exist.

The SQL script drops and recreates the five PAPERLORE tables. Do not run it against a database containing data you need to keep.

## 4. Create admin
Set these optional values in `.env` before running the command:
```env
ADMIN_USERNAME=admin
ADMIN_EMAIL=admin@paperlore.local
ADMIN_PASSWORD=ChangeThisPassword123!
```
Then run:
```bash
npm run admin
```
If not configured, the script creates `admin` with password `Admin123!`. Change it immediately after first login.

## 5. Start API
```bash
npm run dev
```
Health check: `http://localhost:3000/api/health`

## 6. Cloudinary (optional for cover uploads)
Fill `CLOUDINARY_CLOUD_NAME`, `CLOUDINARY_API_KEY`, and `CLOUDINARY_API_SECRET` in `.env`. The book cover upload endpoint is `POST /api/books/:id/cover` using multipart field `cover`, admin token required, JPG/PNG/WEBP, max 5 MB.

## API overview
- `POST /api/auth/register`, `POST /api/auth/login`, `GET /api/auth/me`
- `GET /api/books`, `GET /api/books/:id`
- Admin: `POST /api/books`, `PUT /api/books/:id`, `DELETE /api/books/:id`
- `GET /api/categories`; admin CRUD `/api/categories`
- `POST /api/orders`, `GET /api/orders/my-orders`, `GET /api/orders/:id`, `PATCH /api/orders/:id/cancel`
- Admin: `GET /api/orders`, `PATCH /api/orders/:id/status`, `GET /api/users`

All protected endpoints use `Authorization: Bearer <JWT>`.
Order totals and book prices are calculated on the server. Checkout uses a MySQL transaction, checks stock, and reduces stock atomically. Cancelling a pending order restores stock.
