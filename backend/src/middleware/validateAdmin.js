const { body, query, param, validationResult } = require('express-validator');
const bcrypt = require('bcryptjs');

const rejectInvalid = (req, res, next) => {
  const errors = validationResult(req);
  if (!errors.isEmpty()) {
    return res.status(422).json({ success: false, errors: errors.array() });
  }
  next();
};

const ADMIN_ROLES = ['super_admin', 'support_admin'];

// POST /admin/admins — create admin user
const validateCreateAdmin = [
  body('name').trim().notEmpty().withMessage('name is required'),
  body('email').isEmail().normalizeEmail().withMessage('valid email is required'),
  body('password').isLength({ min: 8 }).withMessage('password must be at least 8 characters'),
  body('role').isIn(ADMIN_ROLES).withMessage(`role must be one of: ${ADMIN_ROLES.join(', ')}`),
  rejectInvalid
];

// PUT /admin/admins/:adminId/role
const validateUpdateRole = [
  param('adminId').isInt({ min: 1 }).withMessage('adminId must be a positive integer'),
  body('role').isIn(ADMIN_ROLES).withMessage(`role must be one of: ${ADMIN_ROLES.join(', ')}`),
  rejectInvalid
];

// GET /admin/users — pagination
const validateUserListQuery = [
  query('page').optional().isInt({ min: 1 }).withMessage('page must be a positive integer'),
  query('limit').optional().isInt({ min: 1, max: 100 }).withMessage('limit must be between 1 and 100'),
  query('status').optional().isIn(['active', 'suspended', 'deleted']).withMessage('status must be active, suspended, or deleted'),
  query('search').optional().isString().isLength({ max: 100 }),
  rejectInvalid
];

// GET /admin/logs and /admin/alerts
const validateLogQuery = [
  query('page').optional().isInt({ min: 1 }).withMessage('page must be a positive integer'),
  query('limit').optional().isInt({ min: 1, max: 200 }).withMessage('limit must be between 1 and 200'),
  query('level').optional().isIn(['info', 'warn', 'error']).withMessage('level must be info, warn, or error'),
  query('severity').optional().isIn(['low', 'medium', 'high', 'critical']).withMessage('invalid severity'),
  rejectInvalid
];

module.exports = { validateCreateAdmin, validateUpdateRole, validateUserListQuery, validateLogQuery };
