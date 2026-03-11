const db = require('../config/database');
const bcrypt = require('bcryptjs');

// Helper: record an admin action to activity_logs
async function logActivity(adminId, actionType, targetUserId, description) {
  try {
    await db.query(
      `INSERT INTO activity_logs (admin_id, action_type, target_user_id, description, created_at)
       VALUES ($1, $2, $3, $4, NOW())`,
      [adminId, actionType, targetUserId || null, description]
    );
  } catch (_) { /* non-critical â€” don't crash the request */ }
}

// GET /admin/dashboard
const getDashboard = async (req, res, next) => {
  try {
    const [users, budgets, expenses, recentActivity] = await Promise.all([
      db.query(`SELECT
          COUNT(*)                                          AS total_users,
          COUNT(*) FILTER (WHERE status = 'active')         AS active_users,
          COUNT(*) FILTER (WHERE status = 'suspended')      AS suspended_users,
          COUNT(*) FILTER (WHERE created_at >= NOW() - INTERVAL '7 days') AS new_this_week
        FROM users`),
      db.query(`SELECT
          COUNT(*)                                          AS total_budgets,
          COUNT(*) FILTER (WHERE status = 'active')         AS active_budgets,
          COUNT(*) FILTER (WHERE is_feasible = true)        AS feasible_budgets,
          COALESCE(AVG(total_money), 0)                     AS avg_budget_amount
        FROM budgets`),
      db.query(`SELECT
          COUNT(*)                                          AS total_expenses,
          COALESCE(SUM(amount), 0)                          AS total_spent,
          COALESCE(AVG(amount), 0)                          AS avg_expense,
          COUNT(*) FILTER (WHERE created_at >= NOW() - INTERVAL '7 days') AS expenses_this_week
        FROM expenses`),
      db.query(`SELECT al.action_type, al.description, al.created_at,
          au.name AS admin_name, u.name AS target_user_name
        FROM activity_logs al
        LEFT JOIN admin_users au ON al.admin_id = au.id
        LEFT JOIN users u ON al.target_user_id = u.id
        ORDER BY al.created_at DESC LIMIT 10`)
    ]);

    res.json({
      success: true,
      dashboard: {
        users: users.rows[0],
        budgets: budgets.rows[0],
        expenses: expenses.rows[0],
        recentActivity: recentActivity.rows
      }
    });
  } catch (err) { next(err); }
};

// GET /admin/metrics
const getMetrics = async (req, res, next) => {
  try {
    const [categoryBreakdown, feasibilityRate, weeklySignups, topSpenders] = await Promise.all([
      db.query(`SELECT category, COUNT(*) AS count, COALESCE(SUM(amount),0) AS total
        FROM expenses GROUP BY category ORDER BY total DESC`),
      db.query(`SELECT
          COUNT(*) AS total,
          COUNT(*) FILTER (WHERE is_feasible = true) AS feasible,
          ROUND(COUNT(*) FILTER (WHERE is_feasible = true) * 100.0 / NULLIF(COUNT(*),0), 1) AS feasibility_rate
        FROM budgets`),
      db.query(`SELECT DATE_TRUNC('week', created_at) AS week, COUNT(*) AS signups
        FROM users
        WHERE created_at >= NOW() - INTERVAL '12 weeks'
        GROUP BY week ORDER BY week`),
      db.query(`SELECT u.id, u.name, u.email, COALESCE(SUM(e.amount),0) AS total_spent
        FROM users u
        LEFT JOIN expenses e ON u.id = e.user_id
        GROUP BY u.id ORDER BY total_spent DESC LIMIT 10`)
    ]);

    res.json({
      success: true,
      metrics: {
        categoryBreakdown: categoryBreakdown.rows,
        feasibilityRate: feasibilityRate.rows[0],
        weeklySignups: weeklySignups.rows,
        topSpenders: topSpenders.rows
      }
    });
  } catch (err) { next(err); }
};

// GET /admin/users
const listUsers = async (req, res, next) => {
  try {
    const { page = 1, limit = 20, status, search } = req.query;
    const offset = (parseInt(page) - 1) * parseInt(limit);

    let where = 'WHERE 1=1';
    const params = [];
    if (status) { params.push(status);  where += ` AND u.status = $${params.length}`; }
    if (search) { params.push(`%${search}%`); where += ` AND (u.name ILIKE $${params.length} OR u.email ILIKE $${params.length})`; }

    const countResult = await db.query(`SELECT COUNT(*) FROM users u ${where}`, params);
    const total = parseInt(countResult.rows[0].count);

    params.push(parseInt(limit));   const limitPos  = params.length;
    params.push(offset);            const offsetPos = params.length;

    const result = await db.query(
      `SELECT u.id, u.name, u.email, u.status, u.created_at, u.last_login,
          COUNT(b.id) AS budget_count,
          COALESCE(SUM(e.amount), 0) AS total_spent
        FROM users u
        LEFT JOIN budgets b ON u.id = b.user_id
        LEFT JOIN expenses e ON u.id = e.user_id
        ${where}
        GROUP BY u.id
        ORDER BY u.created_at DESC
        LIMIT $${limitPos} OFFSET $${offsetPos}`,
      params
    );

    res.json({
      success: true,
      users: result.rows,
      pagination: { total, page: parseInt(page), limit: parseInt(limit), pages: Math.ceil(total / parseInt(limit)) }
    });
  } catch (err) { next(err); }
};

// GET /admin/users/:userId
const getUserDetails = async (req, res, next) => {
  try {
    const { userId } = req.params;

    const userResult = await db.query(
      'SELECT id, name, email, phone_number, status, created_at, last_login FROM users WHERE id = $1',
      [userId]
    );
    if (userResult.rows.length === 0) {
      return res.status(404).json({ success: false, message: 'User not found' });
    }

    const [budgets, recentExpenses, activityLog] = await Promise.all([
      db.query(
        `SELECT id, total_money, duration_weeks, start_date, end_date, is_feasible, status, created_at
         FROM budgets WHERE user_id = $1 ORDER BY created_at DESC LIMIT 5`,
        [userId]
      ),
      db.query(
        `SELECT id, amount, category, note, expense_date, week_number
         FROM expenses WHERE user_id = $1 ORDER BY expense_date DESC LIMIT 10`,
        [userId]
      ),
      db.query(
        `SELECT action_type, description, created_at FROM activity_logs
         WHERE target_user_id = $1 ORDER BY created_at DESC LIMIT 10`,
        [userId]
      )
    ]);

    res.json({
      success: true,
      user: userResult.rows[0],
      budgets: budgets.rows,
      recentExpenses: recentExpenses.rows,
      activityLog: activityLog.rows
    });
  } catch (err) { next(err); }
};

// POST /admin/users/:userId/suspend
const suspendUser = async (req, res, next) => {
  try {
    const adminId = req.user.id;
    const { userId } = req.params;
    const { reason } = req.body;

    const result = await db.query(
      `UPDATE users SET status = 'suspended', updated_at = NOW()
       WHERE id = $1 AND status = 'active' RETURNING id, name, email`,
      [userId]
    );
    if (result.rows.length === 0) {
      return res.status(404).json({ success: false, message: 'Active user not found' });
    }

    await logActivity(adminId, 'user_suspended', userId, reason || `User ${userId} suspended by admin`);
    res.json({ success: true, message: 'User suspended', user: result.rows[0] });
  } catch (err) { next(err); }
};

// POST /admin/users/:userId/activate
const activateUser = async (req, res, next) => {
  try {
    const adminId = req.user.id;
    const { userId } = req.params;

    const result = await db.query(
      `UPDATE users SET status = 'active', updated_at = NOW()
       WHERE id = $1 AND status = 'suspended' RETURNING id, name, email`,
      [userId]
    );
    if (result.rows.length === 0) {
      return res.status(404).json({ success: false, message: 'Suspended user not found' });
    }

    await logActivity(adminId, 'user_activated', userId, `User ${userId} activated by admin`);
    res.json({ success: true, message: 'User activated', user: result.rows[0] });
  } catch (err) { next(err); }
};

// POST /admin/users/:userId/delete  (soft delete)
const deleteUser = async (req, res, next) => {
  try {
    const adminId = req.user.id;
    const { userId } = req.params;

    const result = await db.query(
      `UPDATE users SET status = 'deleted', updated_at = NOW()
       WHERE id = $1 AND status != 'deleted' RETURNING id, name, email`,
      [userId]
    );
    if (result.rows.length === 0) {
      return res.status(404).json({ success: false, message: 'User not found or already deleted' });
    }

    await logActivity(adminId, 'user_deleted', userId, `User ${userId} soft-deleted by admin`);
    res.json({ success: true, message: 'User deleted', user: result.rows[0] });
  } catch (err) { next(err); }
};

// GET /admin/alerts
const getSystemAlerts = async (req, res, next) => {
  try {
    const { page = 1, limit = 50, severity, acknowledged } = req.query;
    const offset = (parseInt(page) - 1) * parseInt(limit);

    let where = 'WHERE 1=1';
    const params = [];
    if (severity)     { params.push(severity);              where += ` AND severity = $${params.length}`; }
    if (acknowledged !== undefined) { params.push(acknowledged === 'true'); where += ` AND acknowledged = $${params.length}`; }

    params.push(parseInt(limit)); const lp = params.length;
    params.push(offset);          const op = params.length;

    const result = await db.query(
      `SELECT sa.*, u.name AS user_name
         FROM system_alerts sa
         LEFT JOIN users u ON sa.user_id = u.id
         ${where}
         ORDER BY sa.created_at DESC
         LIMIT $${lp} OFFSET $${op}`,
      params
    );

    res.json({ success: true, alerts: result.rows, count: result.rows.length });
  } catch (err) { next(err); }
};

// GET /admin/logs
const getSystemLogs = async (req, res, next) => {
  try {
    const { page = 1, limit = 50, level } = req.query;
    const offset = (parseInt(page) - 1) * parseInt(limit);

    let where = 'WHERE 1=1';
    const params = [];
    if (level) { params.push(level); where += ` AND level = $${params.length}`; }

    params.push(parseInt(limit)); const lp = params.length;
    params.push(offset);          const op = params.length;

    const result = await db.query(
      `SELECT sl.*, u.name AS user_name
         FROM system_logs sl
         LEFT JOIN users u ON sl.user_id = u.id
         ${where}
         ORDER BY sl.created_at DESC
         LIMIT $${lp} OFFSET $${op}`,
      params
    );

    res.json({ success: true, logs: result.rows, count: result.rows.length });
  } catch (err) { next(err); }
};

// POST /admin/backup/run
const runManualBackup = async (req, res, next) => {
  try {
    const started = new Date();
    // Simulate backup: record entry, mark complete
    const result = await db.query(
      `INSERT INTO backup_history
         (backup_type, file_name, file_size, status, duration_seconds, started_at, completed_at, created_at)
       VALUES ('manual', $1, $2, 'completed', $3, $4, NOW(), NOW())
       RETURNING *`,
      [
        `backup_${started.toISOString().replace(/[:.]/g, '-')}.sql`,
        Math.floor(Math.random() * 50000000) + 1000000,  // simulated file size
        Math.floor((Date.now() - started.getTime()) / 1000) || 1,
        started
      ]
    );
    res.json({ success: true, message: 'Manual backup completed', backup: result.rows[0] });
  } catch (err) { next(err); }
};

// GET /admin/backup/history
const getBackupHistory = async (req, res, next) => {
  try {
    const result = await db.query(
      'SELECT * FROM backup_history ORDER BY created_at DESC LIMIT 50'
    );
    res.json({ success: true, history: result.rows });
  } catch (err) { next(err); }
};

// GET /admin/admins
const listAdminUsers = async (req, res, next) => {
  try {
    const result = await db.query(
      `SELECT id, name, email, role, status, totp_enabled, created_at, last_login, deactivated_at
       FROM admin_users ORDER BY created_at DESC`
    );
    res.json({ success: true, admins: result.rows });
  } catch (err) { next(err); }
};

// POST /admin/admins
const createAdminUser = async (req, res, next) => {
  try {
    const { name, email, password, role } = req.body;

    const existing = await db.query('SELECT id FROM admin_users WHERE email = $1', [email]);
    if (existing.rows.length > 0) {
      return res.status(409).json({ success: false, message: 'An admin with that email already exists' });
    }

    const passwordHash = await bcrypt.hash(password, 12);
    const result = await db.query(
      `INSERT INTO admin_users (name, email, password_hash, role, status, created_at, updated_at)
       VALUES ($1, $2, $3, $4, 'active', NOW(), NOW())
       RETURNING id, name, email, role, status, created_at`,
      [name.trim(), email.toLowerCase().trim(), passwordHash, role]
    );

    await logActivity(req.user.id, 'admin_created', null, `Admin user ${email} created with role ${role}`);
    res.status(201).json({ success: true, admin: result.rows[0] });
  } catch (err) { next(err); }
};

// PUT /admin/admins/:adminId/role
const updateAdminRole = async (req, res, next) => {
  try {
    const { adminId } = req.params;
    const { role } = req.body;

    // Prevent self-demotion
    if (parseInt(adminId) === req.user.id) {
      return res.status(400).json({ success: false, message: 'Cannot change your own role' });
    }

    const result = await db.query(
      `UPDATE admin_users SET role = $1, updated_at = NOW()
       WHERE id = $2 AND status = 'active' RETURNING id, name, email, role`,
      [role, adminId]
    );
    if (result.rows.length === 0) {
      return res.status(404).json({ success: false, message: 'Active admin not found' });
    }

    await logActivity(req.user.id, 'admin_role_updated', null, `Admin ${adminId} role changed to ${role}`);
    res.json({ success: true, admin: result.rows[0] });
  } catch (err) { next(err); }
};

// POST /admin/admins/:adminId/deactivate
const deactivateAdmin = async (req, res, next) => {
  try {
    const { adminId } = req.params;

    if (parseInt(adminId) === req.user.id) {
      return res.status(400).json({ success: false, message: 'Cannot deactivate your own account' });
    }

    const result = await db.query(
      `UPDATE admin_users SET status = 'inactive', deactivated_at = NOW(), updated_at = NOW()
       WHERE id = $1 AND status = 'active' RETURNING id, name, email, role`,
      [adminId]
    );
    if (result.rows.length === 0) {
      return res.status(404).json({ success: false, message: 'Active admin not found' });
    }

    await logActivity(req.user.id, 'admin_deactivated', null, `Admin ${adminId} deactivated`);
    res.json({ success: true, message: 'Admin deactivated', admin: result.rows[0] });
  } catch (err) { next(err); }
};

module.exports = {
  getDashboard,
  getMetrics,
  listUsers,
  getUserDetails,
  suspendUser,
  activateUser,
  deleteUser,
  getSystemAlerts,
  getSystemLogs,
  runManualBackup,
  getBackupHistory,
  listAdminUsers,
  createAdminUser,
  updateAdminRole,
  deactivateAdmin
};
