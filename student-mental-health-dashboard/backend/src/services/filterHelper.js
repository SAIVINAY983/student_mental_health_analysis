/**
 * Builds a parameterized SQL WHERE clause and parameter array from validated filters.
 */
function buildFilterClause(filters = {}, { studentAlias = 's', courseAlias = 'c' } = {}) {
  const conditions = [];
  const params = [];

  if (filters.gender) {
    conditions.push(`${studentAlias}.gender = ?`);
    params.push(filters.gender);
  }
  if (filters.studyYear) {
    conditions.push(`${studentAlias}.study_year = ?`);
    params.push(filters.studyYear);
  }
  if (filters.cgpaBandId) {
    conditions.push(`${studentAlias}.cgpa_band_id = ?`);
    params.push(filters.cgpaBandId);
  }
  if (filters.disciplineGroup) {
    conditions.push(`${courseAlias}.discipline_group = ?`);
    params.push(filters.disciplineGroup);
  }

  return {
    whereSql: conditions.length > 0 ? `WHERE ${conditions.join(' AND ')}` : '',
    params,
  };
}

module.exports = { buildFilterClause };
