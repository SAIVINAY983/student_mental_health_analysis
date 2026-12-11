const express = require('express');
const analyticsController = require('../controllers/analyticsController');
const { validateAnalyticsQuery } = require('../middleware/validateQuery');

const router = express.Router();

router.use(validateAnalyticsQuery);

router.get('/gender', analyticsController.getGender);
router.get('/courses', analyticsController.getCourses);
router.get('/age', analyticsController.getAge);
router.get('/cgpa', analyticsController.getCgpa);
router.get('/mental-health', analyticsController.getMentalHealth);
router.get('/treatment', analyticsController.getTreatment);

module.exports = router;
