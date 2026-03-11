const express = require('express');
const router = express.Router();
const { verifyToken, verifyAdmin } = require('../middleware/auth');
const adminController = require('../controllers/adminController');
const {
  validateCreateAdmin,
  validateUpdateRole,
  validateUserListQuery,
  validateLogQuery
} = require('../middleware/validateAdmin');

// All admin routes require authentication AND admin role
router.use(verifyToken);
router.use(verifyAdmin);

// Admin Dashboard
router.get('/dashboard', adminController.getDashboard);
router.get('/metrics', adminController.getMetrics);

// User Management
router.get('/users', validateUserListQuery, adminController.listUsers);
router.get('/users/:userId', adminController.getUserDetails);
router.post('/users/:userId/suspend', adminController.suspendUser);
router.post('/users/:userId/activate', adminController.activateUser);
router.post('/users/:userId/delete', adminController.deleteUser);

// System Management
router.get('/alerts', validateLogQuery, adminController.getSystemAlerts);
router.get('/logs', validateLogQuery, adminController.getSystemLogs);
router.post('/backup/run', adminController.runManualBackup);
router.get('/backup/history', adminController.getBackupHistory);

// Admin User Management
router.get('/admins', adminController.listAdminUsers);
router.post('/admins', validateCreateAdmin, adminController.createAdminUser);
router.put('/admins/:adminId/role', validateUpdateRole, adminController.updateAdminRole);
router.post('/admins/:adminId/deactivate', adminController.deactivateAdmin);

module.exports = router;
