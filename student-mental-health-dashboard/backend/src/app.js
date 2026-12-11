const express = require('express');
const cors = require('cors');
const pool = require('./config/db');
const dashboardRoutes = require('./routes/dashboardRoutes');
const analyticsRoutes = require('./routes/analyticsRoutes');
const { notFoundHandler, errorHandler } = require('./middleware/errorHandler');

const app = express();

app.use(
  cors({
    origin: process.env.CORS_ORIGIN || 'http://localhost:5173',
    methods: ['GET'],
  })
);
app.use(express.json());

app.get('/api/health', async (req, res, next) => {
  try {
    await pool.query('SELECT 1 AS ok');
    res.json({
      success: true,
      data: {
        status: 'ok',
        database: process.env.DB_NAME || 'student_mental_health_db',
      },
    });
  } catch (err) {
    next(err);
  }
});

app.use('/api/dashboard', dashboardRoutes);
app.use('/api/analytics', analyticsRoutes);

app.use(notFoundHandler);
app.use(errorHandler);

module.exports = app;
