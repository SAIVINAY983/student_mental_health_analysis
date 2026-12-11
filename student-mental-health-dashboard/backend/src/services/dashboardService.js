const pool = require('../config/db');
const { buildFilterClause } = require('./filterHelper');

async function getDashboardSummary(filters) {
  const { whereSql, params } = buildFilterClause(filters);

  const sql = `
    SELECT
      COUNT(*) AS totalStudents,
      SUM(m.has_depression) AS depressionCount,
      COALESCE(ROUND(100.0 * SUM(m.has_depression) / NULLIF(COUNT(*), 0), 2), 0) AS depressionPct,
      SUM(m.has_anxiety) AS anxietyCount,
      COALESCE(ROUND(100.0 * SUM(m.has_anxiety) / NULLIF(COUNT(*), 0), 2), 0) AS anxietyPct,
      SUM(m.has_panic_attack) AS panicAttackCount,
      COALESCE(ROUND(100.0 * SUM(m.has_panic_attack) / NULLIF(COUNT(*), 0), 2), 0) AS panicAttackPct,
      SUM(CASE WHEN m.has_depression = 1 OR m.has_anxiety = 1 OR m.has_panic_attack = 1 THEN 1 ELSE 0 END) AS anyIndicatorCount,
      COALESCE(ROUND(100.0 * SUM(CASE WHEN m.has_depression = 1 OR m.has_anxiety = 1 OR m.has_panic_attack = 1 THEN 1 ELSE 0 END) / NULLIF(COUNT(*), 0), 2), 0) AS anyIndicatorPct,
      SUM(m.sought_specialist_treatment) AS specialistTreatmentCount,
      COALESCE(ROUND(100.0 * SUM(m.sought_specialist_treatment) / NULLIF(COUNT(*), 0), 2), 0) AS specialistTreatmentPct,
      SUM(CASE WHEN s.age IS NULL THEN 1 ELSE 0 END) AS missingAgeCount
    FROM students s
    INNER JOIN courses c ON s.course_id = c.course_id
    INNER JOIN mental_health_responses m ON s.student_id = m.student_id
    ${whereSql}
  `;

  const [rows] = await pool.query(sql, params);
  return rows[0];
}

module.exports = { getDashboardSummary };
