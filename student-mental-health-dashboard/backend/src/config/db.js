const mysql = require('mysql2/promise');

const dbHost = process.env.DB_HOST || 'localhost';
const isLocalHost = dbHost === '127.0.0.1' || dbHost === 'localhost';

const pool = mysql.createPool({
  host: dbHost,
  port: Number(process.env.DB_PORT) || 3306,
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  database: process.env.DB_NAME || 'student_mental_health_db',
  waitForConnections: true,
  connectionLimit: 10,
  queueLimit: 0,
  decimalNumbers: true,
  allowPublicKeyRetrieval: isLocalHost,
});

module.exports = pool;
