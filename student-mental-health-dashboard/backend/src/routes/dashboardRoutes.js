const express = require('express');
const dashboardController = require('../controllers/dashboardController');
const { validateAnalyticsQuery } = require('../middleware/validateQuery');

const router = express.Router();

router.get('/summary', validateAnalyticsQuery, dashboardController.getSummary);

module.exports = router;
