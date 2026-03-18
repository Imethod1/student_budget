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

  test('createBudget applies carryover metadata and closes previous active budget', async () => {
    db.query
      .mockResolvedValueOnce({
        rows: [
          {
            id: 9,
            savings_fund: 120,
            emergency_fund: 180,
          },
        ],
      })
      .mockResolvedValueOnce({
        rows: [{ withdrawn_total: 40 }],
      })
      .mockResolvedValueOnce({
        rows: [{ id: 11, user_id: 5 }],
      })
      .mockResolvedValueOnce({ rowCount: 1, rows: [] });

    const req = {
      user: { id: 5 },
      body: {
        total_money: 1000,
        duration_weeks: 4,
        breakfast_cost: 50,
        lunch_cost: 50,
        dinner_cost: 50,
        transport_cost_per_trip: 10,
        transport_trips_per_day: 2,
        campus_days_per_week: 2,
        academic_weekly_cost: 50,
        savings_fund: 100,
        emergency_fund: 100,
        apply_carryover_to_total: true,
      },
    };
    const res = createRes();
    const next = jest.fn();

    await budgetController.createBudget(req, res, next);

    expect(db.query).toHaveBeenNthCalledWith(
      3,
      expect.stringContaining('INSERT INTO budgets'),
      expect.arrayContaining([1260, 220, 240, 9, 120, 140, 40])
    );
    expect(db.query).toHaveBeenNthCalledWith(
      4,
      expect.stringContaining("SET status = 'completed'"),
      [9, 5]
    );
    expect(res.status).toHaveBeenCalledWith(201);
    expect(res.json).toHaveBeenCalledWith(
      expect.objectContaining({
        success: true,
        carryover: expect.objectContaining({
          applied: true,
          applied_to_total: true,
          input_total_money: 1000,
          adjusted_total_money: 1260,
          adjusted_savings_fund: 220,
          adjusted_emergency_fund: 240,
          previous_budget_id: 9,
          savings_carried_forward: 120,
          emergency_carried_forward: 140,
          total_emergency_withdrawals: 40,
        }),
      })
    );
    expect(next).not.toHaveBeenCalled();
  });

  test('createBudget can skip carryover but still closes previous active budget', async () => {
    db.query
      .mockResolvedValueOnce({
        rows: [
          {
            id: 9,
            savings_fund: 120,
            emergency_fund: 180,
          },
        ],
      })
      .mockResolvedValueOnce({ rows: [{ id: 12, user_id: 5 }] })
      .mockResolvedValueOnce({ rowCount: 1, rows: [] });

    const req = {
      user: { id: 5 },
      body: {
        total_money: 1200,
        duration_weeks: 6,
        breakfast_cost: 60,
        lunch_cost: 60,
        dinner_cost: 60,
        transport_cost_per_trip: 12,
        transport_trips_per_day: 2,
        campus_days_per_week: 3,
        academic_weekly_cost: 80,
        savings_fund: 150,
        emergency_fund: 180,
        include_carryover: false,
      },
    };
    const res = createRes();
    const next = jest.fn();

    await budgetController.createBudget(req, res, next);

    expect(db.query).toHaveBeenCalledTimes(3);
    expect(db.query).toHaveBeenNthCalledWith(
      2,
      expect.stringContaining('INSERT INTO budgets'),
      expect.arrayContaining([1200, 150, 180, 9, 0, 0, 0])
    );
    expect(db.query).toHaveBeenNthCalledWith(
      3,
      expect.stringContaining("SET status = 'completed'"),
      [9, 5]
    );
    expect(res.status).toHaveBeenCalledWith(201);
    expect(res.json).toHaveBeenCalledWith(
      expect.objectContaining({
        success: true,
        carryover: expect.objectContaining({
          applied: false,
          applied_to_total: false,
          input_total_money: 1200,
          adjusted_total_money: 1200,
          adjusted_savings_fund: 150,
          adjusted_emergency_fund: 180,
          previous_budget_id: 9,
          savings_carried_forward: 0,
          emergency_carried_forward: 0,
          total_emergency_withdrawals: 0,
        }),
      })
    );
    expect(next).not.toHaveBeenCalled();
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

  test('getBudgetHistory returns budgets ordered by created_at desc', async () => {
    const historyRows = [
      {
        id: 11,
        user_id: 5,
        status: 'active',
      },
      {
        id: 9,
        user_id: 5,
        status: 'completed',
      },
    ];

    db.query.mockResolvedValueOnce({ rows: historyRows });

    const req = { user: { id: 5 } };
    const res = createRes();
    const next = jest.fn();

    await budgetController.getBudgetHistory(req, res, next);

    expect(db.query).toHaveBeenCalledWith(
      expect.stringContaining('FROM budgets'),
      [5]
    );
    expect(res.json).toHaveBeenCalledWith({
      success: true,
      count: 2,
      budgets: historyRows,
    });
    expect(next).not.toHaveBeenCalled();
  });

  test('calculateBudget returns 400 when required fields are missing', async () => {
    const req = {
      body: {
        total_money: 1000,
        duration_weeks: 4,
      },
    };
    const res = createRes();
    const next = jest.fn();

    await budgetController.calculateBudget(req, res, next);

    expect(res.status).toHaveBeenCalledWith(400);
    expect(res.json).toHaveBeenCalledWith({
      success: false,
      message: 'Missing required budget inputs',
    });
    expect(next).not.toHaveBeenCalled();
  });

  test('calculateBudget returns 400 when protection totals exceed total money', async () => {
    const req = {
      body: {
        total_money: 100,
        duration_weeks: 4,
        breakfast_cost: 20,
        lunch_cost: 20,
        dinner_cost: 20,
        transport_cost_per_trip: 5,
        transport_trips_per_day: 2,
        campus_days_per_week: 3,
        academic_weekly_cost: 20,
        savings_fund: 70,
        emergency_fund: 40,
      },
    };
    const res = createRes();
    const next = jest.fn();

    await budgetController.calculateBudget(req, res, next);

    expect(res.status).toHaveBeenCalledWith(400);
    expect(res.json).toHaveBeenCalledWith({
      success: false,
      message: 'Savings and emergency funds cannot exceed total money',
    });
    expect(next).not.toHaveBeenCalled();
  });

  test('calculateBudget returns calculation preview for valid inputs', async () => {
    const req = {
      body: {
        total_money: 1000,
        duration_weeks: 4,
        breakfast_cost: 50,
        lunch_cost: 50,
        dinner_cost: 50,
        transport_cost_per_trip: 10,
        transport_trips_per_day: 2,
        campus_days_per_week: 2,
        academic_weekly_cost: 50,
        savings_fund: 100,
        emergency_fund: 100,
      },
    };
    const res = createRes();
    const next = jest.fn();

    await budgetController.calculateBudget(req, res, next);

    expect(res.json).toHaveBeenCalledWith(
      expect.objectContaining({
        success: true,
        inputs: expect.objectContaining({
          total_money: 1000,
          duration_weeks: 4,
          savings_fund: 100,
          emergency_fund: 100,
        }),
        calculation: expect.objectContaining({
          safeWeekly: 200,
          weeklyRequired: 240,
          feasible: false,
          allocations: expect.objectContaining({
            food_allocation: 600,
            transport_allocation: 160,
            academic_allocation: 200,
            personal_allocation: 0,
            buffer_allocation: 0,
          }),
        }),
      })
    );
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

  test('recordEmergencyWithdrawal rejects amount above available headroom', async () => {
    db.query.mockResolvedValueOnce({
      rows: [
        {
          id: 10,
          emergency_fund: 100,
          emergency_floor: 80,
          withdrawn_total: 15,
        },
      ],
    });

    const req = {
      user: { id: 5 },
      params: { budgetId: 10 },
      body: {
        amount: 10,
        reason: 'studentExpense',
      },
    };
    const res = createRes();
    const next = jest.fn();

    await budgetController.recordEmergencyWithdrawal(req, res, next);

    expect(res.status).toHaveBeenCalledWith(400);
    expect(res.json).toHaveBeenCalledWith(
      expect.objectContaining({
        success: false,
        message: expect.stringContaining('Withdrawal exceeds available headroom'),
      })
    );
    expect(next).not.toHaveBeenCalled();
  });

  test('recordEmergencyWithdrawal inserts audit record when request is valid', async () => {
    db.query
      .mockResolvedValueOnce({
        rows: [
          {
            id: 10,
            emergency_fund: 500,
            emergency_floor: 200,
            withdrawn_total: 50,
          },
        ],
      })
      .mockResolvedValueOnce({
        rows: [
          {
            id: 1,
            budget_id: 10,
            user_id: 5,
            amount: 100,
            reason: 'medicalEmergency',
            notes: 'Urgent clinic bill',
          },
        ],
      });

    const req = {
      user: { id: 5 },
      params: { budgetId: 10 },
      body: {
        amount: 100,
        reason: 'medicalEmergency',
        notes: '  Urgent clinic bill  ',
      },
    };
    const res = createRes();
    const next = jest.fn();

    await budgetController.recordEmergencyWithdrawal(req, res, next);

    expect(db.query).toHaveBeenNthCalledWith(
      2,
      expect.stringContaining('INSERT INTO emergency_withdrawals'),
      [10, 5, 100, 'medicalEmergency', 'Urgent clinic bill']
    );
    expect(res.status).toHaveBeenCalledWith(201);
    expect(res.json).toHaveBeenCalledWith(
      expect.objectContaining({
        success: true,
        message: 'Emergency withdrawal recorded',
      })
    );
    expect(next).not.toHaveBeenCalled();
  });

  test('getEmergencyWithdrawals returns list for owned budget', async () => {
    db.query
      .mockResolvedValueOnce({ rows: [{ id: 10 }] })
      .mockResolvedValueOnce({
        rows: [
          {
            id: 2,
            budget_id: 10,
            user_id: 5,
            amount: 40,
            reason: 'other',
          },
        ],
      });

    const req = {
      user: { id: 5 },
      params: { budgetId: 10 },
    };
    const res = createRes();
    const next = jest.fn();

    await budgetController.getEmergencyWithdrawals(req, res, next);

    expect(res.json).toHaveBeenCalledWith({
      success: true,
      withdrawals: [
        {
          id: 2,
          budget_id: 10,
          user_id: 5,
          amount: 40,
          reason: 'other',
        },
      ],
    });
    expect(next).not.toHaveBeenCalled();
  });

  test('getEmergencyWithdrawals returns 404 for budget not owned by user', async () => {
    db.query.mockResolvedValueOnce({ rows: [] });

    const req = {
      user: { id: 5 },
      params: { budgetId: 999 },
    };
    const res = createRes();
    const next = jest.fn();

    await budgetController.getEmergencyWithdrawals(req, res, next);

    expect(res.status).toHaveBeenCalledWith(404);
    expect(res.json).toHaveBeenCalledWith({
      success: false,
      message: 'Budget not found',
    });
    expect(next).not.toHaveBeenCalled();
  });
});
