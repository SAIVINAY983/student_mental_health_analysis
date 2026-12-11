const pool = require('../config/db');
const { buildFilterClause } = require('./filterHelper');

async function getGenderAnalytics(filters) {
  const { whereSql, params } = buildFilterClause(filters);

  const byGenderSql = `
    SELECT
      s.gender,
      COUNT(*) AS studentCount,
      SUM(m.has_depression) AS depressionCount,
      ROUND(100.0 * SUM(m.has_depression) / COUNT(*), 2) AS depressionPct,
      SUM(m.has_anxiety) AS anxietyCount,
      ROUND(100.0 * SUM(m.has_anxiety) / COUNT(*), 2) AS anxietyPct,
      SUM(m.has_panic_attack) AS panicAttackCount,
      ROUND(100.0 * SUM(m.has_panic_attack) / COUNT(*), 2) AS panicAttackPct,
      SUM(m.sought_specialist_treatment) AS specialistTreatmentCount
    FROM students s
    INNER JOIN courses c ON s.course_id = c.course_id
    INNER JOIN mental_health_responses m ON s.student_id = m.student_id
    ${whereSql}
    GROUP BY s.gender
    ORDER BY studentCount DESC
  `;

  const byGenderMaritalSql = `
    SELECT
      s.gender,
      CASE WHEN s.marital_status = 1 THEN 'Married' ELSE 'Single' END AS maritalStatus,
      COUNT(*) AS studentCount,
      SUM(m.has_depression) AS depressionCount,
      ROUND(100.0 * SUM(m.has_depression) / COUNT(*), 2) AS depressionPct,
      SUM(m.has_anxiety) AS anxietyCount,
      ROUND(100.0 * SUM(m.has_anxiety) / COUNT(*), 2) AS anxietyPct,
      SUM(m.has_panic_attack) AS panicAttackCount,
      ROUND(100.0 * SUM(m.has_panic_attack) / COUNT(*), 2) AS panicAttackPct,
      SUM(m.sought_specialist_treatment) AS specialistTreatmentCount
    FROM students s
    INNER JOIN courses c ON s.course_id = c.course_id
    INNER JOIN mental_health_responses m ON s.student_id = m.student_id
    ${whereSql}
    GROUP BY s.gender, s.marital_status
    ORDER BY s.gender ASC, maritalStatus ASC
  `;

  const [byGender] = await pool.query(byGenderSql, params);
  const [byGenderMarital] = await pool.query(byGenderMaritalSql, params);

  return { byGender, byGenderMarital };
}

async function getCourseAnalytics(filters) {
  const { whereSql, params } = buildFilterClause(filters);
  const minStudents = filters.minStudents || 1;

  const byDisciplineSql = `
    SELECT
      c.discipline_group AS disciplineGroup,
      COUNT(*) AS studentCount,
      SUM(m.has_depression) AS depressionCount,
      ROUND(100.0 * SUM(m.has_depression) / COUNT(*), 2) AS depressionPct,
      SUM(m.has_anxiety) AS anxietyCount,
      ROUND(100.0 * SUM(m.has_anxiety) / COUNT(*), 2) AS anxietyPct,
      SUM(m.has_panic_attack) AS panicAttackCount,
      ROUND(100.0 * SUM(m.has_panic_attack) / COUNT(*), 2) AS panicAttackPct,
      SUM(CASE WHEN m.has_depression = 1 OR m.has_anxiety = 1 OR m.has_panic_attack = 1 THEN 1 ELSE 0 END) AS anyIndicatorCount
    FROM students s
    INNER JOIN courses c ON s.course_id = c.course_id
    INNER JOIN mental_health_responses m ON s.student_id = m.student_id
    ${whereSql}
    GROUP BY c.discipline_group
    ORDER BY studentCount DESC, depressionPct DESC
  `;

  const byCourseSql = `
    SELECT
      c.course_name AS courseName,
      c.discipline_group AS disciplineGroup,
      COUNT(*) AS studentCount,
      SUM(m.has_depression) AS depressionCount,
      ROUND(100.0 * SUM(m.has_depression) / COUNT(*), 2) AS depressionPct,
      SUM(m.has_anxiety) AS anxietyCount,
      ROUND(100.0 * SUM(m.has_anxiety) / COUNT(*), 2) AS anxietyPct,
      SUM(m.has_panic_attack) AS panicAttackCount,
      ROUND(100.0 * SUM(m.has_panic_attack) / COUNT(*), 2) AS panicAttackPct
    FROM students s
    INNER JOIN courses c ON s.course_id = c.course_id
    INNER JOIN mental_health_responses m ON s.student_id = m.student_id
    ${whereSql}
    GROUP BY c.course_id, c.course_name, c.discipline_group
    HAVING COUNT(*) >= ?
    ORDER BY studentCount DESC, depressionPct DESC, c.course_name ASC
  `;

  const [byDiscipline] = await pool.query(byDisciplineSql, params);
  const [byCourse] = await pool.query(byCourseSql, [...params, minStudents]);

  return { byDiscipline, byCourse };
}

async function getAgeAndYearAnalytics(filters) {
  const { whereSql, params } = buildFilterClause(filters);

  const byAgeGroupSql = `
    SELECT
      CASE
        WHEN s.age IS NULL THEN 'Unknown'
        WHEN s.age BETWEEN 18 AND 19 THEN '18-19'
        WHEN s.age BETWEEN 20 AND 21 THEN '20-21'
        ELSE '22-24'
      END AS ageGroup,
      COUNT(*) AS studentCount,
      SUM(m.has_depression) AS depressionCount,
      ROUND(100.0 * SUM(m.has_depression) / COUNT(*), 2) AS depressionPct,
      SUM(m.has_anxiety) AS anxietyCount,
      ROUND(100.0 * SUM(m.has_anxiety) / COUNT(*), 2) AS anxietyPct,
      SUM(m.has_panic_attack) AS panicAttackCount,
      ROUND(100.0 * SUM(m.has_panic_attack) / COUNT(*), 2) AS panicAttackPct
    FROM students s
    INNER JOIN courses c ON s.course_id = c.course_id
    INNER JOIN mental_health_responses m ON s.student_id = m.student_id
    ${whereSql}
    GROUP BY ageGroup
    ORDER BY ageGroup ASC
  `;

  const byStudyYearSql = `
    SELECT
      s.study_year AS studyYear,
      COUNT(*) AS studentCount,
      MIN(s.age) AS minAge,
      MAX(s.age) AS maxAge,
      ROUND(AVG(s.age), 2) AS avgAge,
      SUM(m.has_depression) AS depressionCount,
      ROUND(100.0 * SUM(m.has_depression) / COUNT(*), 2) AS depressionPct,
      SUM(m.has_anxiety) AS anxietyCount,
      ROUND(100.0 * SUM(m.has_anxiety) / COUNT(*), 2) AS anxietyPct,
      SUM(m.has_panic_attack) AS panicAttackCount,
      ROUND(100.0 * SUM(m.has_panic_attack) / COUNT(*), 2) AS panicAttackPct
    FROM students s
    INNER JOIN courses c ON s.course_id = c.course_id
    INNER JOIN mental_health_responses m ON s.student_id = m.student_id
    ${whereSql}
    GROUP BY s.study_year
    ORDER BY s.study_year ASC
  `;

  const [byAgeGroup] = await pool.query(byAgeGroupSql, params);
  const [byStudyYear] = await pool.query(byStudyYearSql, params);

  return { byAgeGroup, byStudyYear };
}

async function getCgpaAnalytics(filters) {
  const { whereSql, params } = buildFilterClause(filters);

  const sql = `
    WITH filtered_students AS (
      SELECT
        s.student_id,
        s.cgpa_band_id,
        m.has_depression,
        m.has_anxiety,
        m.has_panic_attack,
        m.sought_specialist_treatment
      FROM students s
      INNER JOIN courses c ON s.course_id = c.course_id
      INNER JOIN mental_health_responses m ON s.student_id = m.student_id
      ${whereSql}
    )
    SELECT
      b.cgpa_band_id AS cgpaBandId,
      b.cgpa_range AS cgpaRange,
      b.band_order AS bandOrder,
      COUNT(fs.student_id) AS studentCount,
      COALESCE(SUM(fs.has_depression), 0) AS depressionCount,
      COALESCE(ROUND(100.0 * SUM(fs.has_depression) / NULLIF(COUNT(fs.student_id), 0), 2), 0) AS depressionPct,
      COALESCE(SUM(fs.has_anxiety), 0) AS anxietyCount,
      COALESCE(ROUND(100.0 * SUM(fs.has_anxiety) / NULLIF(COUNT(fs.student_id), 0), 2), 0) AS anxietyPct,
      COALESCE(SUM(fs.has_panic_attack), 0) AS panicAttackCount,
      COALESCE(ROUND(100.0 * SUM(fs.has_panic_attack) / NULLIF(COUNT(fs.student_id), 0), 2), 0) AS panicAttackPct,
      COALESCE(SUM(fs.sought_specialist_treatment), 0) AS specialistTreatmentCount
    FROM cgpa_bands b
    LEFT JOIN filtered_students fs ON b.cgpa_band_id = fs.cgpa_band_id
    GROUP BY b.cgpa_band_id, b.cgpa_range, b.band_order
    ORDER BY b.band_order ASC
  `;

  const [rows] = await pool.query(sql, params);
  return rows;
}

async function getMentalHealthAnalytics(filters) {
  const { whereSql, params } = buildFilterClause(filters);

  const burdenSql = `
    WITH student_indicators AS (
      SELECT
        s.student_id,
        m.sought_specialist_treatment,
        (m.has_depression + m.has_anxiety + m.has_panic_attack) AS indicatorCount
      FROM students s
      INNER JOIN courses c ON s.course_id = c.course_id
      INNER JOIN mental_health_responses m ON s.student_id = m.student_id
      ${whereSql}
    )
    SELECT
      indicatorCount,
      CASE
        WHEN indicatorCount = 0 THEN '0 - None Reported'
        WHEN indicatorCount = 1 THEN '1 - Single Indicator'
        WHEN indicatorCount = 2 THEN '2 - Dual Indicators'
        ELSE '3 - All Three Indicators'
      END AS indicatorProfile,
      COUNT(*) AS studentCount,
      ROUND(100.0 * COUNT(*) / NULLIF(SUM(COUNT(*)) OVER (), 0), 2) AS pctOfStudents,
      SUM(sought_specialist_treatment) AS soughtTreatmentCount,
      ROUND(100.0 * SUM(sought_specialist_treatment) / NULLIF(COUNT(*), 0), 2) AS treatmentRatePct
    FROM student_indicators
    GROUP BY indicatorCount, indicatorProfile
    ORDER BY indicatorCount ASC
  `;

  const matrixSql = `
    SELECT
      CASE WHEN m.has_depression = 1 THEN 'Yes' ELSE 'No' END AS depression,
      CASE WHEN m.has_anxiety = 1 THEN 'Yes' ELSE 'No' END AS anxiety,
      CASE WHEN m.has_panic_attack = 1 THEN 'Yes' ELSE 'No' END AS panicAttack,
      COUNT(*) AS studentCount,
      ROUND(100.0 * COUNT(*) / NULLIF(SUM(COUNT(*)) OVER (), 0), 2) AS pctOfTotal,
      SUM(m.sought_specialist_treatment) AS treatedCount
    FROM students s
    INNER JOIN courses c ON s.course_id = c.course_id
    INNER JOIN mental_health_responses m ON s.student_id = m.student_id
    ${whereSql}
    GROUP BY m.has_depression, m.has_anxiety, m.has_panic_attack
    ORDER BY studentCount DESC
  `;

  const [burden] = await pool.query(burdenSql, params);
  const [coOccurrenceMatrix] = await pool.query(matrixSql, params);

  return { burden, coOccurrenceMatrix };
}

async function getTreatmentAnalytics(filters) {
  const { whereSql, params } = buildFilterClause(filters);

  const byIndicatorCountSql = `
    SELECT
      (m.has_depression + m.has_anxiety + m.has_panic_attack) AS indicatorCount,
      COUNT(*) AS studentCount,
      SUM(m.sought_specialist_treatment) AS soughtTreatmentCount,
      ROUND(100.0 * SUM(m.sought_specialist_treatment) / COUNT(*), 2) AS treatmentRatePct
    FROM students s
    INNER JOIN courses c ON s.course_id = c.course_id
    INNER JOIN mental_health_responses m ON s.student_id = m.student_id
    ${whereSql}
    GROUP BY indicatorCount
    ORDER BY indicatorCount ASC
  `;

  const byMaritalStatusSql = `
    SELECT
      CASE WHEN s.marital_status = 1 THEN 'Married' ELSE 'Single' END AS maritalStatus,
      COUNT(*) AS studentCount,
      SUM(m.sought_specialist_treatment) AS soughtTreatmentCount,
      ROUND(100.0 * SUM(m.sought_specialist_treatment) / COUNT(*), 2) AS treatmentRatePct
    FROM students s
    INNER JOIN courses c ON s.course_id = c.course_id
    INNER JOIN mental_health_responses m ON s.student_id = m.student_id
    ${whereSql}
    GROUP BY s.marital_status
    ORDER BY studentCount DESC
  `;

  const [byIndicatorCount] = await pool.query(byIndicatorCountSql, params);
  const [byMaritalStatus] = await pool.query(byMaritalStatusSql, params);

  return { byIndicatorCount, byMaritalStatus };
}

module.exports = {
  getGenderAnalytics,
  getCourseAnalytics,
  getAgeAndYearAnalytics,
  getCgpaAnalytics,
  getMentalHealthAnalytics,
  getTreatmentAnalytics,
};
