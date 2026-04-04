const express = require('express');
const { getPrediction, submitClaim } = require('../controllers/api.controller');

const router = express.Router();

router.post('/predict', getPrediction);
router.post('/claim', submitClaim);

module.exports = router;
