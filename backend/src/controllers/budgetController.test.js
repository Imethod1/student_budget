jest.mock('../config/database', () => ({
  query: jest.fn(),
}));

const db = require('../config/database');
const budgetController = require('./budgetController');

function createRes() {
  return {
    status: jest.fn().mockReturnThis(),
    json: jest.fn().mockReturnThis(),
  };
}

function baseBudget(overrides = {}) {
  return {
    id: 10,
    user_id: 5,
    total_money: 1000,
    duration_weeks: 4,
    breakfast_cost: 50,
    lunch_cost: 50,
    dinner_cost: 50,
    transport_cost_per_trip: 10,
    transport_trips_per_day: 2,
    campus_days_per_week: 2,
    academic_weekly_cost: 50,
    emergency_fund: 100,
    savings_fund: 100,
    min_emergency_fund: 50,
    min_savings: 50,
    future_income: null,
    future_income_week: null,
    future_income_certainty: null,
    feasibility_solution_applied: null,
    ...overrides,
  };
}

describe('budgetController', () => {
  beforeEach(() => {
    jest.clearAllMocks();
  });

  test('updateBudget rejects invalid numeric payloads', async () => {
    db.query.mockResolvedValueOnce({ rows: [baseBudget()] });

    const req = {
      user: { id: 5 },
      params: { budgetId: 10 },
      body: { total_money: 'abc' },
    };
    const res = createRes();
    const next = jest.fn();

    await budgetController.updateBudget(req, res, next);

    expect(res.status).toHaveBeenCalledWith(400);
    expect(res.json).toHaveBeenCalledWith({
      success: false,
      message: 'Invalid numeric value in update payload',
    });
    expect(next).not.toHaveBeenCalled();
  });

  test('updateBudget rejects protection totals above total money', async () => {
    db.query.mockResolvedValueOnce({ rows: [baseBudget()] });

    const req = {
      user: { id: 5 },
      params: { budgetId: 10 },
      body: {
        total_money: 100,
        savings_fund: 80,
        emergency_fund: 50,
      },
    };
    const res = createRes();
    const next = jest.fn();

    await budgetController.updateBudget(req, res, next);

    expect(res.status).toHaveBeenCalledWith(400);
    expect(res.json).toHaveBeenCalledWith({
      success: false,
      message: 'Savings and emergency funds cannot exceed total money',
    });
    expect(next).not.toHaveBeenCalled();
  });

  test('feasibilityCheck returns no solutions when budget is already feasible', async () => {
    db.query.mockResolvedValueOnce({
      rows: [
        baseBudget({
          breakfast_cost: 20,
          lunch_cost: 20,
          dinner_cost: 20,
          transport_cost_per_trip: 5,
          transport_trips_per_day: 2,
          campus_days_per_week: 2,
          academic_weekly_cost: 20,
        }),
      ],
    });

    const req = {
      user: { id: 5 },
      body: { budgetId: 10 },
    };
    const res = createRes();
    const next = jest.fn();

    await budgetController.feasibilityCheck(req, res, next);

    expect(res.json).toHaveBeenCalledWith({
      success: true,
      feasible: true,
      safeWeekly: 200,
      weeklyRequired: 100,
      solutions: [],
    });
    expect(next).not.toHaveBeenCalled();
  });

  test('feasibilityCheck returns progressive solutions and stops when one resolves', async () => {
    db.query.mockResolvedValueOnce({
      rows: [baseBudget()],
    });

    const req = {
      user: { id: 5 },
      body: { budgetId: 10 },
    };
    const res = createRes();
    const next = jest.fn();

    await budgetController.feasibilityCheck(req, res, next);

    const payload = res.json.mock.calls[0][0];
    expect(payload.success).toBe(true);
    expect(payload.feasible).toBe(false);
    expect(payload.safeWeekly).toBe(200);
    expect(payload.weeklyRequired).toBe(240);
    expect(payload.solutions).toHaveLength(1);
    expect(payload.solutions[0]).toEqual(
      expect.objectContaining({
        type: 'essential_cost_reduction',
        recommended: true,
      })
    );
    expect(payload.solutions[0].projection).toEqual(
      expect.objectContaining({
        resolves: true,
        projectedWeeklyRequired: 192,
        projectedSafeWeekly: 200,
      })
    );
    expect(next).not.toHaveBeenCalled();
  });

  test('applySolution rejects unknown solution types', async () => {
    db.query.mockResolvedValueOnce({ rows: [baseBudget()] });

    const req = {
      user: { id: 5 },
      body: {
        budgetId: 10,
        solutionType: 'unknown',
      },
    };
    const res = createRes();
    const next = jest.fn();

    await budgetController.applySolution(req, res, next);

    expect(res.status).toHaveBeenCalledWith(400);
    expect(res.json).toHaveBeenCalledWith({
      success: false,
      message: 'Unknown solutionType',
    });
    expect(next).not.toHaveBeenCalled();
  });

  test('applySolution halves emergency fund for protection reduction', async () => {
    db.query
      .mockResolvedValueOnce({ rows: [baseBudget()] })
      .mockResolvedValueOnce({ rows: [{ id: 10, emergency_fund: 50 }] });

    const req = {
      user: { id: 5 },
      body: {
        budgetId: 10,
        solutionType: 'protection_reduction',
      },
    };
    const res = createRes();
    const next = jest.fn();

    await budgetController.applySolution(req, res, next);

    expect(db.query).toHaveBeenNthCalledWith(
      2,
      expect.stringContaining('UPDATE budgets SET'),
      expect.arrayContaining([50, 'protection_reduction', 10, 5])
    );
    expect(res.json).toHaveBeenCalledWith(
      expect.objectContaining({
        success: true,
        message: 'Solution applied and allocations recalculated',
        solutionType: 'protection_reduction',
        budget: { id: 10, emergency_fund: 50 },
      })
    );
    expect(next).not.toHaveBeenCalled();
  });
});
