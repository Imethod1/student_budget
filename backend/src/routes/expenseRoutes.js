const express = require('express');
const router = express.Router();
const { verifyToken } = require('../middleware/auth');
const expenseController = require('../controllers/expenseController');
const {
  validateAddExpense,
  validateUpdateExpense,
  validateExpenseQuery
} = require('../middleware/validateExpense');

// All expense routes require authentication
router.use(verifyToken);

// ── Summary routes MUST come before /:expenseId ──────────────────────────────
// (Express matches top-to-bottom; "weekly", "by-category", "history" would
//  otherwise be caught by /:expenseId as the param string "summary".)
router.get('/summary/weekly',      validateExpenseQuery, expenseController.getWeeklySummary);
router.get('/summary/by-category', validateExpenseQuery, expenseController.getByCategorySummary);
router.get('/summary/history',                           expenseController.getSpendingHistory);

// ── Expense CRUD ──────────────────────────────────────────────────────────────
router.post('/',             validateAddExpense,    expenseController.addExpense);
router.get('/',              validateExpenseQuery,  expenseController.getExpenses);
router.get('/:expenseId',                           expenseController.getExpenseById);
router.put('/:expenseId',    validateUpdateExpense, expenseController.updateExpense);
router.delete('/:expenseId',                        expenseController.deleteExpense);

module.exports = router;
