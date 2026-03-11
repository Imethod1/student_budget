jest.mock('../config/database', () => ({
  query: jest.fn(),
}));

const db = require('../config/database');
const expenseController = require('./expenseController');

function createRes() {
  return {
    status: jest.fn().mockReturnThis(),
    json: jest.fn().mockReturnThis(),
  };
}

describe('expenseController', () => {
  beforeEach(() => {
    jest.clearAllMocks();
  });

  test('addExpense returns 404 when active budget is missing', async () => {
    db.query.mockResolvedValueOnce({ rows: [] });

    const req = {
      user: { id: 5 },
      body: {
        budgetId: 99,
        amount: 2500,
        category: 'food',
        expense_date: '2026-01-10',
      },
    };
    const res = createRes();
    const next = jest.fn();

    await expenseController.addExpense(req, res, next);

    expect(res.status).toHaveBeenCalledWith(404);
    expect(res.json).toHaveBeenCalledWith({
      success: false,
      message: 'Active budget not found',
    });
    expect(next).not.toHaveBeenCalled();
  });

  test('addExpense derives week number from budget start date', async () => {
    db.query
      .mockResolvedValueOnce({
        rows: [{ id: 10, start_date: '2026-01-01' }],
      })
      .mockResolvedValueOnce({
        rows: [{ id: 1, budget_id: 10, week_number: 2 }],
      });

    const req = {
      user: { id: 5 },
      body: {
        budgetId: 10,
        amount: 2500,
        category: 'food',
        note: 'Lunch',
        expense_date: '2026-01-10',
        expense_time: '12:30:00',
      },
    };
    const res = createRes();
    const next = jest.fn();

    await expenseController.addExpense(req, res, next);

    expect(db.query).toHaveBeenNthCalledWith(
      2,
      expect.stringContaining('INSERT INTO expenses'),
      [10, 5, 2500, 'food', 'Lunch', '2026-01-10', '12:30:00', 2]
    );
    expect(res.status).toHaveBeenCalledWith(201);
    expect(res.json).toHaveBeenCalledWith({
      success: true,
      expense: { id: 1, budget_id: 10, week_number: 2 },
    });
    expect(next).not.toHaveBeenCalled();
  });

  test('updateExpense recalculates week number when date changes', async () => {
    db.query
      .mockResolvedValueOnce({
        rows: [
          {
            id: 22,
            budget_id: 10,
            amount: 2500,
            category: 'food',
            note: 'Old',
            expense_date: '2026-01-03',
            expense_time: '10:00:00',
            week_number: 1,
          },
        ],
      })
      .mockResolvedValueOnce({
        rows: [{ start_date: '2026-01-01' }],
      })
      .mockResolvedValueOnce({
        rows: [{ id: 22, week_number: 3 }],
      });

    const req = {
      user: { id: 5 },
      params: { expenseId: 22 },
      body: {
        expense_date: '2026-01-18',
      },
    };
    const res = createRes();
    const next = jest.fn();

    await expenseController.updateExpense(req, res, next);

    expect(db.query).toHaveBeenNthCalledWith(
      3,
      expect.stringContaining('UPDATE expenses'),
      [2500, 'food', 'Old', '2026-01-18', '10:00:00', 3, 22, 5]
    );
    expect(res.json).toHaveBeenCalledWith({
      success: true,
      expense: { id: 22, week_number: 3 },
    });
    expect(next).not.toHaveBeenCalled();
  });

  test('getWeeklySummary groups weekly totals and budget status', async () => {
    db.query
      .mockResolvedValueOnce({
        rows: [
          {
            id: 10,
            total_money: 1200,
            savings_fund: 200,
            emergency_fund: 200,
            duration_weeks: 4,
          },
        ],
      })
      .mockResolvedValueOnce({
        rows: [
          { week_number: 1, category: 'food', total_spent: '120', transactions: '2' },
          { week_number: 1, category: 'transport', total_spent: '50', transactions: '1' },
          { week_number: 2, category: 'food', total_spent: '250', transactions: '3' },
        ],
      });

    const req = {
      user: { id: 5 },
      query: { budgetId: '10' },
    };
    const res = createRes();
    const next = jest.fn();

    await expenseController.getWeeklySummary(req, res, next);

    expect(res.json).toHaveBeenCalledWith({
      success: true,
      budgetId: 10,
      safeWeeklyBudget: 200,
      weeks: [
        {
          week_number: 1,
          total_spent: 170,
          categories: [
            { category: 'food', total_spent: 120, transactions: 2 },
            { category: 'transport', total_spent: 50, transactions: 1 },
          ],
          safe_weekly_budget: 200,
          status: 'on_track',
        },
        {
          week_number: 2,
          total_spent: 250,
          categories: [
            { category: 'food', total_spent: 250, transactions: 3 },
          ],
          safe_weekly_budget: 200,
          status: 'over_budget',
        },
      ],
    });
    expect(next).not.toHaveBeenCalled();
  });

  test('deleteExpense returns 404 when expense does not exist', async () => {
    db.query.mockResolvedValueOnce({ rows: [] });

    const req = {
      user: { id: 5 },
      params: { expenseId: 99 },
    };
    const res = createRes();
    const next = jest.fn();

    await expenseController.deleteExpense(req, res, next);

    expect(res.status).toHaveBeenCalledWith(404);
    expect(res.json).toHaveBeenCalledWith({
      success: false,
      message: 'Expense not found',
    });
    expect(next).not.toHaveBeenCalled();
  });
});
