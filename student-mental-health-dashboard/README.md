# Student Mental Health Analytics Dashboard

Full-stack web application extending **Student Mental Health Analysis Using MySQL** with a read-only **Node.js + Express + mysql2** REST API and a **React + Vite + Tailwind CSS + Recharts** analytics dashboard.

---

## Architecture

- **Database:** Existing MySQL 8.0+ database `student_mental_health_db` (5-table 3NF schema, `n = 101` respondents). All application queries are **read-only `SELECT`** statements.
- **Backend (`backend/`):** Express.js REST API with `mysql2/promise` connection pooling, parameterized queries, input validation, CORS, and centralized error handling.
- **Frontend (`frontend/`):** React + Vite SPA with React Router (`/`, `/analytics`, `/about`), Tailwind CSS, Recharts visualizations, responsive sidebar navigation, and loading/empty/error states.

---

## Project Structure

```text
student-mental-health-dashboard/
├── .gitignore
├── README.md
├── backend/
│   ├── .env.example
│   ├── package.json
│   └── src/
│       ├── app.js
│       ├── server.js
│       ├── config/db.js
│       ├── controllers/
│       ├── middleware/
│       ├── routes/
│       └── services/
└── frontend/
    ├── index.html
    ├── package.json
    ├── tailwind.config.js
    ├── vite.config.js
    └── src/
        ├── App.jsx
        ├── main.jsx
        ├── components/
        ├── hooks/
        ├── pages/
        └── services/api.js
```

---

## Setup & Local Execution

### 1. Backend Setup
```bash
cd backend
npm install
cp .env.example .env
```
Edit `backend/.env` with your MySQL credentials (`DB_HOST`, `DB_PORT`, `DB_USER`, `DB_PASSWORD`, `DB_NAME=student_mental_health_db`).

*(Recommended for production/least privilege)* Create a read-only MySQL user:
```sql
CREATE USER 'smh_readonly'@'localhost' IDENTIFIED BY 'strong_password';
GRANT SELECT ON student_mental_health_db.* TO 'smh_readonly'@'localhost';
FLUSH PRIVILEGES;
```

Start the backend server:
```bash
npm run dev
```
The API runs on `http://localhost:5000`. Verify health at `GET http://localhost:5000/api/health`.

### 2. Frontend Setup
```bash
cd frontend
npm install
npm run dev
```
Open `http://localhost:5173` in your browser. Vite proxies `/api/*` requests to `http://localhost:5000`.

---

## REST API Endpoints

| Endpoint | Description |
|---|---|
| `GET /api/health` | Database & API health check |
| `GET /api/dashboard/summary` | Overall KPI counts and percentages |
| `GET /api/analytics/gender` | Gender and gender × marital status breakdowns |
| `GET /api/analytics/courses` | Discipline group and course-level breakdowns |
| `GET /api/analytics/age` | Age group (`18-19`, `20-21`, `22-24`, `Unknown`) & study year (`1`–`4`) |
| `GET /api/analytics/cgpa` | Ordered CGPA band breakdown (`0 - 1.99` to `3.50 - 4.00`) |
| `GET /api/analytics/mental-health` | Indicator burden (`0`–`3`) and 8-row co-occurrence matrix |
| `GET /api/analytics/treatment` | Specialist treatment-seeking breakdown |

All endpoints support optional validated query filters: `gender`, `study_year`, `cgpa_band_id`, `discipline_group`.
