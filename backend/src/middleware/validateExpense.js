const { body, query, param, validationResult } = require('express-validator');

// Shared: reject if express-validator found errors
const rejectInvalid = (req, res, next) => {
  const errors = validationResult(req);
  if (!errors.isEmpty()) {
    return res.status(422).json({ success: false, errors: errors.array() });
  }
  next();
};

const VALID_CATEGORIES = [
  'food', 'transport', 'academic', 'personal', 'health',
  'entertainment', 'clothing', 'utilities', 'other'
];

// POST /expenses
const validateAddExpense = [
  body('budgetId').isInt({ min: 1 }).withMessage('budgetId must be a positive integer'),
  body('amount').isFloat({ min: 0.01 }).withMessage('amount must be a positive number'),
  body('category').isIn(VALID_CATEGORIES).withMessage(`category must be one of: ${VALID_CATEGORIES.join(', ')}`),
  body('expense_date').isISO8601().toDate().withMessage('expense_date must be a valid date (YYYY-MM-DD)'),
  body('note').optional().isString().isLength({ max: 500 }).withMessage('note must be a string up to 500 characters'),
  body('expense_time').optional().matches(/^\d{2}:\d{2}(:\d{2})?$/).withMessage('expense_time must be HH:MM or HH:MM:SS'),
  rejectInvalid
];

// PUT /expenses/:expenseId
const validateUpdateExpense = [
  param('expenseId').isInt({ min: 1 }).withMessage('expenseId must be a positive integer'),
  body('amount').optional().isFloat({ min: 0.01 }).withMessage('amount must be a positive number'),
  body('category').optional().isIn(VALID_CATEGORIES).withMessage(`category must be one of: ${VALID_CATEGORIES.join(', ')}`),
  body('expense_date').optional().isISO8601().toDate().withMessage('expense_date must be a valid date (YYYY-MM-DD)'),
  body('note').optional().isString().isLength({ max: 500 }).withMessage('note must be a string up to 500 characters'),
  body('expense_time').optional().matches(/^\d{2}:\d{2}(:\d{2})?$/).withMessage('expense_time must be HH:MM or HH:MM:SS'),
  rejectInvalid
];

// GET /expenses (list + summary routes share these query param rules)
const validateExpenseQuery = [
  query('budgetId').optional().isInt({ min: 1 }).withMessage('budgetId must be a positive integer'),
  query('category').optional().isIn(VALID_CATEGORIES).withMessage(`category must be one of: ${VALID_CATEGORIES.join(', ')}`),
  query('startDate').optional().isISO8601().withMessage('startDate must be YYYY-MM-DD'),
  query('endDate').optional().isISO8601().withMessage('endDate must be YYYY-MM-DD'),
  query('page').optional().isInt({ min: 1 }).withMessage('page must be a positive integer'),
  query('limit').optional().isInt({ min: 1, max: 200 }).withMessage('limit must be between 1 and 200'),
  rejectInvalid
];

module.exports = { validateAddExpense, validateUpdateExpense, validateExpenseQuery };
