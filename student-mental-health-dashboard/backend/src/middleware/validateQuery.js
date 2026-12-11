const ALLOWED_GENDERS = new Set(['Female', 'Male']);

function createValidationError(message) {
  const error = new Error(message);
  error.statusCode = 400;
  return error;
}

/**
 * Validates optional analytics query parameters against known schema values
 * and attaches sanitized filter values to req.filters.
 */
function validateAnalyticsQuery(req, res, next) {
  try {
    const { gender, study_year, cgpa_band_id, discipline_group, minStudents } = req.query;
    const filters = {};

    if (gender !== undefined && gender !== '') {
      if (!ALLOWED_GENDERS.has(gender)) {
        throw createValidationError("Invalid 'gender' parameter. Allowed values: Female, Male.");
      }
      filters.gender = gender;
    }

    if (study_year !== undefined && study_year !== '') {
      const yearNum = Number(study_year);
      if (!Number.isInteger(yearNum) || yearNum < 1 || yearNum > 4) {
        throw createValidationError("Invalid 'study_year' parameter. Allowed values: 1, 2, 3, 4.");
      }
      filters.studyYear = yearNum;
    }

    if (cgpa_band_id !== undefined && cgpa_band_id !== '') {
      const bandId = Number(cgpa_band_id);
      if (!Number.isInteger(bandId) || bandId < 1 || bandId > 5) {
        throw createValidationError("Invalid 'cgpa_band_id' parameter. Allowed values: 1 to 5.");
      }
      filters.cgpaBandId = bandId;
    }

    if (discipline_group !== undefined && discipline_group !== '') {
      const trimmed = String(discipline_group).trim();
      if (trimmed.length > 60) {
        throw createValidationError("Invalid 'discipline_group' parameter.");
      }
      filters.disciplineGroup = trimmed;
    }

    if (minStudents !== undefined && minStudents !== '') {
      const minNum = Number(minStudents);
      if (!Number.isInteger(minNum) || minNum < 1 || minNum > 101) {
        throw createValidationError("Invalid 'minStudents' parameter. Allowed values: 1 to 101.");
      }
      filters.minStudents = minNum;
    } else {
      filters.minStudents = 1;
    }

    req.filters = filters;
    next();
  } catch (err) {
    next(err);
  }
}

module.exports = { validateAnalyticsQuery };
