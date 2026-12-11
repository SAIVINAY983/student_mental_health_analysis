const analyticsService = require('../services/analyticsService');

async function getGender(req, res, next) {
  try {
    const data = await analyticsService.getGenderAnalytics(req.filters);
    res.json({ success: true, data });
  } catch (err) {
    next(err);
  }
}

async function getCourses(req, res, next) {
  try {
    const data = await analyticsService.getCourseAnalytics(req.filters);
    res.json({ success: true, data });
  } catch (err) {
    next(err);
  }
}

async function getAge(req, res, next) {
  try {
    const data = await analyticsService.getAgeAndYearAnalytics(req.filters);
    res.json({ success: true, data });
  } catch (err) {
    next(err);
  }
}

async function getCgpa(req, res, next) {
  try {
    const data = await analyticsService.getCgpaAnalytics(req.filters);
    res.json({ success: true, data });
  } catch (err) {
    next(err);
  }
}

async function getMentalHealth(req, res, next) {
  try {
    const data = await analyticsService.getMentalHealthAnalytics(req.filters);
    res.json({ success: true, data });
  } catch (err) {
    next(err);
  }
}

async function getTreatment(req, res, next) {
  try {
    const data = await analyticsService.getTreatmentAnalytics(req.filters);
    res.json({ success: true, data });
  } catch (err) {
    next(err);
  }
}

module.exports = {
  getGender,
  getCourses,
  getAge,
  getCgpa,
  getMentalHealth,
  getTreatment,
};
