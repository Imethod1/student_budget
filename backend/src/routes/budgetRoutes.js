const express = require('express');
const router = express.Router();
const { verifyToken } = require('../middleware/auth');
const budgetController = require('../controllers/budgetController');

// All budget routes require authentication
router.use(verifyToken);

// Budget CRUD
router.post('/', budgetController.createBudget);
router.get('/current', budgetController.getCurrentBudget);
router.post(
	'/:budgetId/emergency-withdrawal',
	budgetController.recordEmergencyWithdrawal
);
router.get(
	'/:budgetId/emergency-withdrawals',
	budgetController.getEmergencyWithdrawals
);
router.put('/:budgetId', budgetController.updateBudget);
router.get('/', budgetController.getBudgetHistory);

// Budget calculations & checks
router.post('/calculate', budgetController.calculateBudget);
router.post('/feasibility-check', budgetController.feasibilityCheck);
router.post('/apply-solution', budgetController.applySolution);

module.exports = router;
