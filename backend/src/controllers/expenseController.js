const db = require('../config/database');

// Helper: derive week_number from budget start_date and an expense date
function deriveWeekNumber(startDate, expenseDate) {
  const start = new Date(startDate);
  const exp   = new Date(expenseDate);
  return Math.max(1, Math.floor((exp - start) / (7 * 24 * 60 * 60 * 1000)) + 1);
}

// Add expense
const addExpense = async (req, res, next) => {
  try {
    const userId = req.user.id;
    const { budgetId, amount, category, note, expense_date, expense_time } = req.body;

    const budgetResult = await db.query(
      'SELECT id, start_date FROM budgets WHERE id = $1 AND user_id = $2 AND status = $3',
      [budgetId, userId, 'active']
    );
    if (budgetResult.rows.length === 0) {
      return res.status(404).json({ success: false, message: 'Active budget not found' });
    }

    const week_number = deriveWeekNumber(budgetResult.rows[0].start_date, expense_date);

    const result = await db.query(
      `INSERT INTO expenses
         (budget_id, user_id, amount, category, note, expense_date, expense_time, week_number, created_at, updated_at)
       VALUES ($1, $2, $3, $4, $5, $6, $7, $8, NOW(), NOW())
       RETURNING *`,
      [budgetId, userId, amount, category, note || null, expense_date, expense_time || null, week_number]
    );

    res.status(201).json({ success: true, expense: result.rows[0] });
  } catch (err) {
    next(err);
  }
};

// Get expenses (with optional filters)
const getExpenses = async (req, res, next) => {
  try {
    const userId = req.user.id;
    const { budgetId, category, startDate, endDate, page = 1, limit = 50 } = req.query;

    let query = 'SELECT * FROM expenses WHERE user_id = $1';
    const params = [userId];

    if (budgetId) { params.push(budgetId);   query += ` AND budget_id    = $${params.length}`; }
    if (category)  { params.push(category);   query += ` AND category     = $${params.length}`; }
    if (startDate) { params.push(startDate);  query += ` AND expense_date >= $${params.length}`; }
    if (endDate)   { params.push(endDate);    query += ` AND expense_date <= $${params.length}`; }

    query += ' ORDER BY expense_date DESC, created_at DESC';

    params.push(parseInt(limit));                           query += ` LIMIT $${params.length}`;
    params.push((parseInt(page) - 1) * parseInt(limit));   query += ` OFFSET $${params.length}`;

    const result = await db.query(query, params);
    res.json({ success: true, expenses: result.rows, count: result.rows.length });
  } catch (err) {
    next(err);
  }
};

// Get expense by ID
const getExpenseById = async (req, res, next) => {
  try {
    const userId = req.user.id;
    const { expenseId } = req.params;

    const result = await db.query(
      'SELECT * FROM expenses WHERE id = $1 AND user_id = $2',
      [expenseId, userId]
    );
    if (result.rows.length === 0) {
      return res.status(404).json({ success: false, message: 'Expense not found' });
    }
    res.json({ success: true, expense: result.rows[0] });
  } catch (err) {
    next(err);
  }
};

// Update expense
const updateExpense = async (req, res, next) => {
  try {
    const userId = req.user.id;
    const { expenseId } = req.params;
    const { amount, category, note, expense_date, expense_time } = req.body;

    const existing = await db.query(
      'SELECT * FROM expenses WHERE id = $1 AND user_id = $2',
      [expenseId, userId]
    );
    if (existing.rows.length === 0) {
      return res.status(404).json({ success: false, message: 'Expense not found' });
    }
    const old = existing.rows[0];

    let week_number = old.week_number;
    if (expense_date) {
      const budgetResult = await db.query(
        'SELECT start_date FROM budgets WHERE id = $1',
        [old.budget_id]
      );
      if (budgetResult.rows.length > 0) {
        week_number = deriveWeekNumber(budgetResult.rows[0].start_date, expense_date);
      }
    }

    const result = await db.query(
      `UPDATE expenses
         SET amount       = $1,
             category     = $2,
             note         = $3,
             expense_date = $4,
             expense_time = $5,
             week_number  = $6,
             updated_at   = NOW()
       WHERE id = $7 AND user_id = $8
       RETURNING *`,
      [
        amount       ?? old.amount,
        category     ?? old.category,
        note         !== undefined ? note         : old.note,
        expense_date ?? old.expense_date,
        expense_time !== undefined ? expense_time : old.expense_time,
        week_number,
        expenseId,
        userId
      ]
    );
    res.json({ success: true, expense: result.rows[0] });
  } catch (err) {
    next(err);
  }
};

// Delete expense
const deleteExpense = async (req, res, next) => {
  try {
    const userId = req.user.id;
    const { expenseId } = req.params;

    const result = await db.query(
      'DELETE FROM expenses WHERE id = $1 AND user_id = $2 RETURNING id',
      [expenseId, userId]
    );
    if (result.rows.length === 0) {
      return res.status(404).json({ success: false, message: 'Expense not found' });
    }
    res.json({ success: true, message: 'Expense deleted successfully' });
  } catch (err) {
    next(err);
  }
};

// Get weekly summary — spending per week vs safe weekly budget
const getWeeklySummary = async (req, res, next) => {
  try {
    const userId = req.user.id;
    const { budgetId } = req.query;

    if (!budgetId) {
      return res.status(400).json({ success: false, message: 'budgetId query parameter is required' });
    }

    const budgetResult = await db.query(
      'SELECT * FROM budgets WHERE id = $1 AND user_id = $2',
      [budgetId, userId]
    );
    if (budgetResult.rows.length === 0) {
      return res.status(404).json({ success: false, message: 'Budget not found' });
    }
    const budget = budgetResult.rows[0];

    const safeWeekly =
      budget.duration_weeks > 0
        ? (Number(budget.total_money) - Number(budget.savings_fund) - Number(budget.emergency_fund)) / Number(budget.duration_weeks)
        : 0;

    const rows = await db.query(
      `SELECT week_number,
              category,
              SUM(amount)  AS total_spent,
              COUNT(*)     AS transactions
         FROM expenses
        WHERE budget_id = $1
        GROUP BY week_number, category
        ORDER BY week_number, category`,
      [budgetId]
    );

    // Group by week
    const weekMap = {};
    for (const row of rows.rows) {
      const w = String(row.week_number);
      if (!weekMap[w]) weekMap[w] = { week_number: Number(row.week_number), total_spent: 0, categories: [] };
      const spent = parseFloat(row.total_spent);
      weekMap[w].total_spent += spent;
      weekMap[w].categories.push({
        category: row.category,
        total_spent: spent,
        transactions: parseInt(row.transactions)
      });
    }

    // Annotate each week with status vs safe budget
    const weeks = Object.values(weekMap).map(w => ({
      ...w,
      safe_weekly_budget: safeWeekly,
      status: w.total_spent <= safeWeekly ? 'on_track' : 'over_budget'
    }));

    res.json({ success: true, budgetId: parseInt(budgetId), safeWeeklyBudget: safeWeekly, weeks });
  } catch (err) {
    next(err);
  }
};

// Get summary by category
const getByCategorySummary = async (req, res, next) => {
  try {
    const userId = req.user.id;
    const { budgetId } = req.query;

    if (!budgetId) {
      return res.status(400).json({ success: false, message: 'budgetId query parameter is required' });
    }

    const budgetResult = await db.query(
      'SELECT id FROM budgets WHERE id = $1 AND user_id = $2',
      [budgetId, userId]
    );
    if (budgetResult.rows.length === 0) {
      return res.status(404).json({ success: false, message: 'Budget not found' });
    }

    const result = await db.query(
      `SELECT category,
              SUM(amount)  AS total_spent,
              COUNT(*)     AS transactions,
              AVG(amount)  AS avg_amount
         FROM expenses
        WHERE budget_id = $1
        GROUP BY category
        ORDER BY total_spent DESC`,
      [budgetId]
    );

    const totalSpent = result.rows.reduce((sum, r) => sum + parseFloat(r.total_spent), 0);
    const categories = result.rows.map(r => ({
      category:     r.category,
      total_spent:  parseFloat(r.total_spent),
      transactions: parseInt(r.transactions),
      avg_amount:   parseFloat(r.avg_amount).toFixed(2),
      percentage:   totalSpent > 0
        ? ((parseFloat(r.total_spent) / totalSpent) * 100).toFixed(1)
        : '0.0'
    }));

    res.json({ success: true, budgetId: parseInt(budgetId), totalSpent, categories });
  } catch (err) {
    next(err);
  }
};

// Get spending history — total spent per budget period
const getSpendingHistory = async (req, res, next) => {
  try {
    const userId = req.user.id;

    const result = await db.query(
      `SELECT
           b.id            AS budget_id,
           b.start_date,
           b.end_date,
           b.duration_weeks,
           b.total_money,
           b.savings_fund,
           b.emergency_fund,
           b.is_feasible,
           b.status,
           COALESCE(SUM(e.amount), 0) AS total_spent,
           COUNT(e.id)                AS expense_count
         FROM budgets b
         LEFT JOIN expenses e ON b.id = e.budget_id
        WHERE b.user_id = $1
        GROUP BY b.id
        ORDER BY b.created_at DESC`,
      [userId]
    );

    res.json({ success: true, history: result.rows });
  } catch (err) {
    next(err);
  }
};

module.exports = {
  addExpense,
  getExpenses,
  getExpenseById,
  updateExpense,
  deleteExpense,
  getWeeklySummary,
  getByCategorySummary,
  getSpendingHistory
};
