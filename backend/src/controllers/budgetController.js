const db = require('../config/database');

// Helper: Calculate allocations
function calculateAllocations(inputs) {
  // Step 1: Convert duration to weeks
  const weeks = inputs.duration_weeks;
  // Step 2: Protect savings first
  const savings = Number(inputs.savings_fund);
  // Step 3: Protect emergency reserve
  const emergency = Number(inputs.emergency_fund);
  // Step 4: Compute spendable money
  const spendable = Number(inputs.total_money) - savings - emergency;
  // Step 5: Calculate safe weekly budget
  const safeWeekly = spendable / weeks;
  // Step 6: Calculate living costs
  const weeklyRequired =
    Number(inputs.breakfast_cost) +
    Number(inputs.lunch_cost) +
    Number(inputs.dinner_cost) +
    Number(inputs.transport_cost_per_trip) * Number(inputs.transport_trips_per_day) * Number(inputs.campus_days_per_week) +
    Number(inputs.academic_weekly_cost);
  // Step 7: Feasibility
  const feasible = safeWeekly >= weeklyRequired;
  return {
    safeWeekly,
    weeklyRequired,
    feasible,
    allocations: {
      food_allocation: (Number(inputs.breakfast_cost) + Number(inputs.lunch_cost) + Number(inputs.dinner_cost)) * weeks,
      transport_allocation: Number(inputs.transport_cost_per_trip) * Number(inputs.transport_trips_per_day) * Number(inputs.campus_days_per_week) * weeks,
      academic_allocation: Number(inputs.academic_weekly_cost) * weeks,
      personal_allocation: feasible ? spendable - weeklyRequired * weeks : 0,
      buffer_allocation: feasible ? safeWeekly - weeklyRequired : 0,
      other_allocation: 0
    }
  };
}

const REQUIRED_BUDGET_INPUT_FIELDS = [
  'total_money',
  'duration_weeks',
  'breakfast_cost',
  'lunch_cost',
  'dinner_cost',
  'transport_cost_per_trip',
  'transport_trips_per_day',
  'campus_days_per_week',
  'academic_weekly_cost',
  'savings_fund',
  'emergency_fund'
];

function hasMissingBudgetInputs(payload) {
  return REQUIRED_BUDGET_INPUT_FIELDS.some(
    (key) => payload[key] === undefined || payload[key] === null || payload[key] === ''
  );
}

function normalizeBudgetInputs(rawInputs) {
  return {
    total_money: Number(rawInputs.total_money),
    duration_weeks: Number(rawInputs.duration_weeks),
    breakfast_cost: Number(rawInputs.breakfast_cost),
    lunch_cost: Number(rawInputs.lunch_cost),
    dinner_cost: Number(rawInputs.dinner_cost),
    transport_cost_per_trip: Number(rawInputs.transport_cost_per_trip),
    transport_trips_per_day: Number(rawInputs.transport_trips_per_day),
    campus_days_per_week: Number(rawInputs.campus_days_per_week),
    academic_weekly_cost: Number(rawInputs.academic_weekly_cost),
    savings_fund: Number(rawInputs.savings_fund),
    emergency_fund: Number(rawInputs.emergency_fund)
  };
}

function validateBudgetInputs(inputs) {
  if (
    Object.values(inputs).some((value) => !Number.isFinite(value)) ||
    !Number.isInteger(inputs.duration_weeks) ||
    !Number.isInteger(inputs.transport_trips_per_day) ||
    !Number.isInteger(inputs.campus_days_per_week)
  ) {
    return { valid: false, message: 'Invalid numeric value in budget inputs' };
  }

  if (
    inputs.total_money <= 0 ||
    inputs.duration_weeks <= 0 ||
    inputs.breakfast_cost < 0 ||
    inputs.lunch_cost < 0 ||
    inputs.dinner_cost < 0 ||
    inputs.transport_cost_per_trip < 0 ||
    inputs.transport_trips_per_day < 0 ||
    inputs.campus_days_per_week < 0 ||
    inputs.academic_weekly_cost < 0 ||
    inputs.savings_fund < 0 ||
    inputs.emergency_fund < 0
  ) {
    return {
      valid: false,
      message: 'Budget values must be non-negative and duration must be positive'
    };
  }

  if (inputs.savings_fund + inputs.emergency_fund > inputs.total_money) {
    return {
      valid: false,
      message: 'Savings and emergency funds cannot exceed total money'
    };
  }

  return { valid: true };
}

// Create a new budget
const createBudget = async (req, res, next) => {
  try {
    const userId = req.user.id;
    const inputs = req.body;

    // Basic validation
    if (hasMissingBudgetInputs(inputs)) {
      return res.status(400).json({ success: false, message: 'Missing required budget inputs' });
    }

    const includeCarryover = !(
      inputs.include_carryover === false ||
      inputs.include_carryover === 'false'
    );
    const applyCarryoverToTotal =
      inputs.apply_carryover_to_total === true ||
      inputs.apply_carryover_to_total === 'true';

    let previousBudgetId = null;
    let savingsCarriedForward = 0;
    let emergencyCarriedForward = 0;
    let totalEmergencyWithdrawals = 0;

    const previousBudgetResult = await db.query(
      `SELECT
         id,
         savings_fund,
         emergency_fund
       FROM budgets
       WHERE user_id = $1 AND status = 'active'
       ORDER BY created_at DESC
       LIMIT 1`,
      [userId]
    );

    if (previousBudgetResult.rows.length > 0) {
      const previousBudget = previousBudgetResult.rows[0];
      previousBudgetId = previousBudget.id;

      if (includeCarryover) {
        const withdrawalsResult = await db.query(
          `SELECT COALESCE(SUM(amount), 0) AS withdrawn_total
           FROM emergency_withdrawals
           WHERE budget_id = $1 AND user_id = $2`,
          [previousBudgetId, userId]
        );

        totalEmergencyWithdrawals = Number(withdrawalsResult.rows[0]?.withdrawn_total || 0);
        savingsCarriedForward = Math.max(0, Number(previousBudget.savings_fund || 0));
        emergencyCarriedForward = Math.max(
          0,
          Number(previousBudget.emergency_fund || 0) - totalEmergencyWithdrawals
        );
      }
    }

    let adjustedTotalMoney = Number(inputs.total_money);
    if (!Number.isFinite(adjustedTotalMoney) || adjustedTotalMoney <= 0) {
      return res.status(400).json({ success: false, message: 'total_money must be a positive number' });
    }

    let adjustedSavingsFund = Number(inputs.savings_fund);
    let adjustedEmergencyFund = Number(inputs.emergency_fund);

    if (!Number.isFinite(adjustedSavingsFund) || adjustedSavingsFund < 0) {
      return res.status(400).json({ success: false, message: 'savings_fund must be a non-negative number' });
    }

    if (!Number.isFinite(adjustedEmergencyFund) || adjustedEmergencyFund < 0) {
      return res.status(400).json({ success: false, message: 'emergency_fund must be a non-negative number' });
    }

    if (includeCarryover && applyCarryoverToTotal && previousBudgetId !== null) {
      adjustedTotalMoney += savingsCarriedForward + emergencyCarriedForward;
      adjustedSavingsFund += savingsCarriedForward;
      adjustedEmergencyFund += emergencyCarriedForward;
    }

    const normalizedInputs = {
      ...inputs,
      total_money: adjustedTotalMoney,
      savings_fund: adjustedSavingsFund,
      emergency_fund: adjustedEmergencyFund
    };

    if (
      Number(normalizedInputs.savings_fund) + Number(normalizedInputs.emergency_fund) >
      Number(normalizedInputs.total_money)
    ) {
      return res.status(400).json({
        success: false,
        message: 'Savings and emergency funds cannot exceed total money'
      });
    }

    // Calculate allocations
    const calc = calculateAllocations(normalizedInputs);
    // Save budget
    const result = await db.query(
      `INSERT INTO budgets (
        user_id, total_money, duration_weeks, start_date, end_date,
        breakfast_cost, lunch_cost, dinner_cost, transport_cost_per_trip, transport_trips_per_day, campus_days_per_week, academic_weekly_cost,
        emergency_fund, savings_fund,
        food_allocation, transport_allocation, academic_allocation, personal_allocation, buffer_allocation, other_allocation,
        is_feasible, feasibility_solution_applied,
        previous_budget_id, savings_carried_forward, emergency_carried_forward, total_emergency_withdrawals,
        status, created_at, updated_at
      ) VALUES (
        $1, $2, $3, CURRENT_DATE, CURRENT_DATE + ($3::int * INTERVAL '1 week'),
        $4, $5, $6, $7, $8, $9, $10,
        $11, $12,
        $13, $14, $15, $16, $17, $18,
        $19, $20,
        $21, $22, $23, $24,
        'active', NOW(), NOW()
      ) RETURNING *`,
      [
        userId,
        normalizedInputs.total_money,
        normalizedInputs.duration_weeks,
        normalizedInputs.breakfast_cost,
        normalizedInputs.lunch_cost,
        normalizedInputs.dinner_cost,
        normalizedInputs.transport_cost_per_trip,
        normalizedInputs.transport_trips_per_day,
        normalizedInputs.campus_days_per_week,
        normalizedInputs.academic_weekly_cost,
        normalizedInputs.emergency_fund,
        normalizedInputs.savings_fund,
        calc.allocations.food_allocation,
        calc.allocations.transport_allocation,
        calc.allocations.academic_allocation,
        calc.allocations.personal_allocation,
        calc.allocations.buffer_allocation,
        calc.allocations.other_allocation,
        calc.feasible,
        calc.feasible ? null : 'infeasible',
        previousBudgetId,
        savingsCarriedForward,
        emergencyCarriedForward,
        totalEmergencyWithdrawals
      ]
    );

    if (previousBudgetId) {
      await db.query(
        `UPDATE budgets
         SET status = 'completed', updated_at = NOW()
         WHERE id = $1 AND user_id = $2`,
        [previousBudgetId, userId]
      );
    }

    res.status(201).json({
      success: true,
      budget: result.rows[0],
      calculation: calc,
      carryover: {
        applied: includeCarryover && previousBudgetId !== null,
        applied_to_total:
          includeCarryover && applyCarryoverToTotal && previousBudgetId !== null,
        input_total_money: Number(inputs.total_money),
        adjusted_total_money: adjustedTotalMoney,
        adjusted_savings_fund: adjustedSavingsFund,
        adjusted_emergency_fund: adjustedEmergencyFund,
        previous_budget_id: previousBudgetId,
        savings_carried_forward: savingsCarriedForward,
        emergency_carried_forward: emergencyCarriedForward,
        total_emergency_withdrawals: totalEmergencyWithdrawals,
      }
    });
  } catch (err) {
    next(err);
  }
};

// Get current active budget
const getCurrentBudget = async (req, res, next) => {
  try {
    const userId = req.user.id;
    const result = await db.query(
      'SELECT * FROM budgets WHERE user_id = $1 AND status = $2 ORDER BY created_at DESC LIMIT 1',
      [userId, 'active']
    );
    if (result.rows.length === 0) {
      return res.status(404).json({ success: false, message: 'No active budget found' });
    }
    res.json({ success: true, budget: result.rows[0] });
  } catch (err) {
    next(err);
  }
};

// Update budget
const updateBudget = async (req, res, next) => {
  try {
    const userId = req.user.id;
    const { budgetId } = req.params;

    if (!budgetId) {
      return res
        .status(400)
        .json({ success: false, message: 'Missing budgetId param' });
    }

    const existingResult = await db.query(
      'SELECT * FROM budgets WHERE id = $1 AND user_id = $2',
      [budgetId, userId]
    );

    if (existingResult.rows.length === 0) {
      return res.status(404).json({ success: false, message: 'Budget not found' });
    }

    const existing = existingResult.rows[0];

    const readNumber = (key, fallback, { allowNull = false } = {}) => {
      const raw = req.body[key];
      if (raw === undefined) return Number(fallback);
      if (raw === null || raw === '') {
        return allowNull ? null : Number(fallback);
      }
      const value = Number(raw);
      if (!Number.isFinite(value)) return NaN;
      return value;
    };

    const readInteger = (key, fallback, { allowNull = false } = {}) => {
      const raw = req.body[key];
      if (raw === undefined) return Number(fallback);
      if (raw === null || raw === '') {
        return allowNull ? null : Number(fallback);
      }
      const value = Number(raw);
      if (!Number.isInteger(value)) return NaN;
      return value;
    };

    const inputs = {
      total_money: readNumber('total_money', existing.total_money),
      duration_weeks: readInteger('duration_weeks', existing.duration_weeks),
      breakfast_cost: readNumber('breakfast_cost', existing.breakfast_cost),
      lunch_cost: readNumber('lunch_cost', existing.lunch_cost),
      dinner_cost: readNumber('dinner_cost', existing.dinner_cost),
      transport_cost_per_trip: readNumber(
        'transport_cost_per_trip',
        existing.transport_cost_per_trip
      ),
      transport_trips_per_day: readInteger(
        'transport_trips_per_day',
        existing.transport_trips_per_day
      ),
      campus_days_per_week: readInteger(
        'campus_days_per_week',
        existing.campus_days_per_week
      ),
      academic_weekly_cost: readNumber(
        'academic_weekly_cost',
        existing.academic_weekly_cost
      ),
      emergency_fund: readNumber('emergency_fund', existing.emergency_fund),
      savings_fund: readNumber('savings_fund', existing.savings_fund)
    };

    const minEmergencyFund = readNumber(
      'min_emergency_fund',
      existing.min_emergency_fund,
      { allowNull: true }
    );
    const minSavings = readNumber('min_savings', existing.min_savings, {
      allowNull: true
    });
    const futureIncome = readNumber('future_income', existing.future_income, {
      allowNull: true
    });
    const futureIncomeWeek = readInteger(
      'future_income_week',
      existing.future_income_week,
      { allowNull: true }
    );
    const futureIncomeCertainty = Object.prototype.hasOwnProperty.call(
      req.body,
      'future_income_certainty'
    )
      ? req.body.future_income_certainty
      : existing.future_income_certainty;

    if (
      Object.values(inputs).some((value) => Number.isNaN(value)) ||
      Number.isNaN(minEmergencyFund) ||
      Number.isNaN(minSavings) ||
      Number.isNaN(futureIncome) ||
      Number.isNaN(futureIncomeWeek)
    ) {
      return res
        .status(400)
        .json({ success: false, message: 'Invalid numeric value in update payload' });
    }

    if (
      inputs.total_money <= 0 ||
      inputs.duration_weeks <= 0 ||
      inputs.breakfast_cost < 0 ||
      inputs.lunch_cost < 0 ||
      inputs.dinner_cost < 0 ||
      inputs.transport_cost_per_trip < 0 ||
      inputs.transport_trips_per_day < 0 ||
      inputs.campus_days_per_week < 0 ||
      inputs.academic_weekly_cost < 0 ||
      inputs.emergency_fund < 0 ||
      inputs.savings_fund < 0
    ) {
      return res
        .status(400)
        .json({ success: false, message: 'Budget values must be non-negative and duration must be positive' });
    }

    if (inputs.savings_fund + inputs.emergency_fund > inputs.total_money) {
      return res.status(400).json({
        success: false,
        message: 'Savings and emergency funds cannot exceed total money'
      });
    }

    const calc = calculateAllocations(inputs);
    const solutionStatus = calc.feasible
      ? null
      : existing.feasibility_solution_applied || 'infeasible';

    const updated = await db.query(
      `UPDATE budgets SET
         total_money                 = $1,
         duration_weeks              = $2,
         end_date                    = start_date + ($2::int * INTERVAL '1 week'),
         breakfast_cost              = $3,
         lunch_cost                  = $4,
         dinner_cost                 = $5,
         transport_cost_per_trip     = $6,
         transport_trips_per_day     = $7,
         campus_days_per_week        = $8,
         academic_weekly_cost        = $9,
         emergency_fund              = $10,
         savings_fund                = $11,
         min_emergency_fund          = $12,
         min_savings                 = $13,
         future_income               = $14,
         future_income_week          = $15,
         future_income_certainty     = $16,
         food_allocation             = $17,
         transport_allocation        = $18,
         academic_allocation         = $19,
         personal_allocation         = $20,
         buffer_allocation           = $21,
         other_allocation            = $22,
         is_feasible                 = $23,
         feasibility_solution_applied= $24,
         updated_at                  = NOW()
       WHERE id = $25 AND user_id = $26
       RETURNING *`,
      [
        inputs.total_money,
        inputs.duration_weeks,
        inputs.breakfast_cost,
        inputs.lunch_cost,
        inputs.dinner_cost,
        inputs.transport_cost_per_trip,
        inputs.transport_trips_per_day,
        inputs.campus_days_per_week,
        inputs.academic_weekly_cost,
        inputs.emergency_fund,
        inputs.savings_fund,
        minEmergencyFund,
        minSavings,
        futureIncome,
        futureIncomeWeek,
        futureIncomeCertainty,
        calc.allocations.food_allocation,
        calc.allocations.transport_allocation,
        calc.allocations.academic_allocation,
        calc.allocations.personal_allocation,
        calc.allocations.buffer_allocation,
        calc.allocations.other_allocation,
        calc.feasible,
        solutionStatus,
        budgetId,
        userId
      ]
    );

    res.json({
      success: true,
      message: 'Budget updated successfully',
      budget: updated.rows[0],
      calculation: calc
    });
  } catch (err) {
    next(err);
  }
};

const ALLOWED_WITHDRAWAL_REASONS = new Set([
  'studentExpense',
  'medicalEmergency',
  'transportationEmergency',
  'other'
]);

// Record emergency withdrawal with floor-protected headroom checks.
const recordEmergencyWithdrawal = async (req, res, next) => {
  try {
    const userId = req.user.id;
    const { budgetId } = req.params;
    const { amount, reason, notes } = req.body;

    if (!budgetId) {
      return res.status(400).json({ success: false, message: 'Missing budgetId param' });
    }

    const parsedAmount = Number(amount);
    if (!Number.isFinite(parsedAmount) || parsedAmount <= 0) {
      return res.status(400).json({
        success: false,
        message: 'Withdrawal amount must be a positive number'
      });
    }

    if (!ALLOWED_WITHDRAWAL_REASONS.has(reason)) {
      return res.status(400).json({
        success: false,
        message: 'Invalid withdrawal reason'
      });
    }

    const budgetResult = await db.query(
      `SELECT
         b.id,
         b.emergency_fund,
         COALESCE(b.min_emergency_fund, b.emergency_fund) AS emergency_floor,
         COALESCE(SUM(w.amount), 0) AS withdrawn_total
       FROM budgets b
       LEFT JOIN emergency_withdrawals w ON w.budget_id = b.id
       WHERE b.id = $1 AND b.user_id = $2
       GROUP BY b.id`,
      [budgetId, userId]
    );

    if (budgetResult.rows.length === 0) {
      return res.status(404).json({ success: false, message: 'Budget not found' });
    }

    const budget = budgetResult.rows[0];
    const emergencyFund = Number(budget.emergency_fund);
    const emergencyFloor = Number(budget.emergency_floor);
    const withdrawnTotal = Number(budget.withdrawn_total);
    const maxWithdrawable = Math.max(0, emergencyFund - emergencyFloor - withdrawnTotal);

    if (maxWithdrawable <= 0) {
      return res.status(400).json({
        success: false,
        message: 'No emergency headroom available above floor'
      });
    }

    if (parsedAmount > maxWithdrawable) {
      return res.status(400).json({
        success: false,
        message: `Withdrawal exceeds available headroom (${maxWithdrawable.toFixed(2)} TZS)`
      });
    }

    const insertResult = await db.query(
      `INSERT INTO emergency_withdrawals (
         budget_id,
         user_id,
         amount,
         reason,
         notes,
         withdrawn_at,
         is_approved,
         approved_by,
         created_at,
         updated_at
       ) VALUES ($1, $2, $3, $4, $5, NOW(), true, NULL, NOW(), NOW())
       RETURNING *`,
      [
        budgetId,
        userId,
        parsedAmount,
        reason,
        notes ? String(notes).trim() : null
      ]
    );

    res.status(201).json({
      success: true,
      message: 'Emergency withdrawal recorded',
      withdrawal: insertResult.rows[0]
    });
  } catch (err) {
    next(err);
  }
};

// List emergency withdrawals for a budget.
const getEmergencyWithdrawals = async (req, res, next) => {
  try {
    const userId = req.user.id;
    const { budgetId } = req.params;

    if (!budgetId) {
      return res.status(400).json({ success: false, message: 'Missing budgetId param' });
    }

    const budgetExists = await db.query(
      'SELECT id FROM budgets WHERE id = $1 AND user_id = $2',
      [budgetId, userId]
    );

    if (budgetExists.rows.length === 0) {
      return res.status(404).json({ success: false, message: 'Budget not found' });
    }

    const result = await db.query(
      `SELECT *
       FROM emergency_withdrawals
       WHERE budget_id = $1 AND user_id = $2
       ORDER BY withdrawn_at DESC, created_at DESC`,
      [budgetId, userId]
    );

    res.json({
      success: true,
      withdrawals: result.rows
    });
  } catch (err) {
    next(err);
  }
};

// Get budget history
const getBudgetHistory = async (req, res, next) => {
  try {
    const userId = req.user.id;

    const result = await db.query(
      `SELECT *
       FROM budgets
       WHERE user_id = $1
       ORDER BY created_at DESC`,
      [userId]
    );

    const budgets = result.rows;
    res.json({
      success: true,
      count: budgets.length,
      budgets
    });
  } catch (err) {
    next(err);
  }
};

// Calculate budget
const calculateBudget = async (req, res, next) => {
  try {
    const inputs = req.body;

    if (hasMissingBudgetInputs(inputs)) {
      return res.status(400).json({
        success: false,
        message: 'Missing required budget inputs'
      });
    }

    const normalizedInputs = normalizeBudgetInputs(inputs);
    const validation = validateBudgetInputs(normalizedInputs);
    if (!validation.valid) {
      return res.status(400).json({
        success: false,
        message: validation.message
      });
    }

    const calculation = calculateAllocations(normalizedInputs);

    return res.json({
      success: true,
      calculation,
      inputs: normalizedInputs
    });
  } catch (err) {
    next(err);
  }
};

// Helper: build weeklyRequired from budget row
function weeklyRequiredFromBudget(b) {
  return (
    Number(b.breakfast_cost) +
    Number(b.lunch_cost) +
    Number(b.dinner_cost) +
    Number(b.transport_cost_per_trip) * Number(b.transport_trips_per_day) * Number(b.campus_days_per_week) +
    Number(b.academic_weekly_cost)
  );
}

// Helper: simulate a single solution and return whether it resolves the deficit
function simulateSolution(budget, solutionType) {
  const weeks = Number(budget.duration_weeks);
  const total = Number(budget.total_money);
  const savings = Number(budget.savings_fund);
  const emergency = Number(budget.emergency_fund);
  const weeklyRequired = weeklyRequiredFromBudget(budget);

  switch (solutionType) {
    case 'essential_cost_reduction': {
      // Reduce each meal/transport/academic cost by 20%
      const reduced = weeklyRequired * 0.8;
      const spendable = total - savings - emergency;
      const safeWeekly = spendable / weeks;
      return { resolves: safeWeekly >= reduced, projectedWeeklyRequired: reduced, projectedSafeWeekly: safeWeekly };
    }
    case 'protection_reduction': {
      // Release half of emergency fund into spendable
      const newEmergency = emergency * 0.5;
      const spendable = total - savings - newEmergency;
      const safeWeekly = spendable / weeks;
      return { resolves: safeWeekly >= weeklyRequired, projectedWeeklyRequired: weeklyRequired, projectedSafeWeekly: safeWeekly };
    }
    case 'duration_extension': {
      // No change to money — user needs more income or fewer weeks; flag as manual
      return { resolves: false, projectedWeeklyRequired: weeklyRequired, projectedSafeWeekly: (total - savings - emergency) / weeks, requiresManualAction: true };
    }
    case 'bare_essentials_mode': {
      // Absolute minimum: cut meals to 50%, no transport, no academic extras
      const bare = weeklyRequired * 0.5;
      const spendable = total - savings - emergency;
      const safeWeekly = spendable / weeks;
      return { resolves: safeWeekly >= bare, projectedWeeklyRequired: bare, projectedSafeWeekly: safeWeekly };
    }
    default:
      return { resolves: false };
  }
}

// Feasibility check — solutions are presented progressively:
// only include solution N+1 if solution N alone does not resolve the deficit.
const feasibilityCheck = async (req, res, next) => {
  try {
    const userId = req.user.id;
    const { budgetId } = req.body;
    if (!budgetId) {
      return res.status(400).json({ success: false, message: 'Missing budgetId' });
    }
    const result = await db.query('SELECT * FROM budgets WHERE id = $1 AND user_id = $2', [budgetId, userId]);
    if (result.rows.length === 0) {
      return res.status(404).json({ success: false, message: 'Budget not found' });
    }
    const budget = result.rows[0];

    const weeks = Number(budget.duration_weeks);
    const spendable = Number(budget.total_money) - Number(budget.savings_fund) - Number(budget.emergency_fund);
    const safeWeekly = spendable / weeks;
    const weeklyRequired = weeklyRequiredFromBudget(budget);
    const feasible = safeWeekly >= weeklyRequired;

    if (feasible) {
      return res.json({ success: true, feasible: true, safeWeekly, weeklyRequired, solutions: [] });
    }

    // Progressive: try each solution in order; stop as soon as one resolves
    const solutionOrder = [
      'essential_cost_reduction',
      'protection_reduction',
      'duration_extension',
      'bare_essentials_mode'
    ];
    const descriptions = {
      essential_cost_reduction: 'Reduce meal, transport, or academic costs by ~20%.',
      protection_reduction: 'Release half of emergency fund into spendable budget.',
      duration_extension: 'Extend budget duration to lower weekly spend requirement (manual action required).',
      bare_essentials_mode: 'Switch to bare-minimum survival costs (~50% of current).'
    };

    const solutions = [];
    for (const type of solutionOrder) {
      const sim = simulateSolution(budget, type);
      solutions.push({
        type,
        description: descriptions[type],
        projection: sim,
        recommended: solutions.length === 0  // first solution is always recommended first
      });
      if (sim.resolves) break; // stop: this solution alone is sufficient
    }

    res.json({ success: true, feasible: false, safeWeekly, weeklyRequired, solutions });
  } catch (err) {
    next(err);
  }
};

// Apply solution — mutates budget row then recalculates all allocations
const applySolution = async (req, res, next) => {
  try {
    const userId = req.user.id;
    const { budgetId, solutionType } = req.body;
    if (!budgetId || !solutionType) {
      return res.status(400).json({ success: false, message: 'Missing budgetId or solutionType' });
    }

    const result = await db.query('SELECT * FROM budgets WHERE id = $1 AND user_id = $2', [budgetId, userId]);
    if (result.rows.length === 0) {
      return res.status(404).json({ success: false, message: 'Budget not found' });
    }
    const budget = result.rows[0];

    // Build a mutable inputs object from the current budget row
    const inputs = {
      total_money:              Number(budget.total_money),
      duration_weeks:           Number(budget.duration_weeks),
      savings_fund:             Number(budget.savings_fund),
      emergency_fund:           Number(budget.emergency_fund),
      breakfast_cost:           Number(budget.breakfast_cost),
      lunch_cost:               Number(budget.lunch_cost),
      dinner_cost:              Number(budget.dinner_cost),
      transport_cost_per_trip:  Number(budget.transport_cost_per_trip),
      transport_trips_per_day:  Number(budget.transport_trips_per_day),
      campus_days_per_week:     Number(budget.campus_days_per_week),
      academic_weekly_cost:     Number(budget.academic_weekly_cost)
    };

    // Mutate inputs according to the chosen solution
    switch (solutionType) {
      case 'essential_cost_reduction':
        inputs.breakfast_cost          *= 0.8;
        inputs.lunch_cost              *= 0.8;
        inputs.dinner_cost             *= 0.8;
        inputs.transport_cost_per_trip *= 0.8;
        inputs.academic_weekly_cost    *= 0.8;
        break;
      case 'protection_reduction':
        inputs.emergency_fund *= 0.5;
        break;
      case 'duration_extension':
        // No automatic mutation — user must top up income externally.
        // We keep values unchanged but flag the solution type.
        break;
      case 'bare_essentials_mode':
        inputs.breakfast_cost          *= 0.5;
        inputs.lunch_cost              *= 0.5;
        inputs.dinner_cost             *= 0.5;
        inputs.transport_cost_per_trip *= 0.5;
        inputs.academic_weekly_cost    *= 0.5;
        break;
      default:
        return res.status(400).json({ success: false, message: 'Unknown solutionType' });
    }

    // Recalculate all allocations from the mutated inputs
    const calc = calculateAllocations(inputs);

    // Persist every allocation column plus updated cost inputs
    const updated = await db.query(
      `UPDATE budgets SET
         breakfast_cost           = $1,
         lunch_cost               = $2,
         dinner_cost              = $3,
         transport_cost_per_trip  = $4,
         academic_weekly_cost     = $5,
         emergency_fund           = $6,
         savings_fund             = $7,
         food_allocation          = $8,
         transport_allocation     = $9,
         academic_allocation      = $10,
         personal_allocation      = $11,
         buffer_allocation        = $12,
         other_allocation         = $13,
         is_feasible              = $14,
         feasibility_solution_applied = $15,
         updated_at               = NOW()
       WHERE id = $16 AND user_id = $17
       RETURNING *`,
      [
        inputs.breakfast_cost,
        inputs.lunch_cost,
        inputs.dinner_cost,
        inputs.transport_cost_per_trip,
        inputs.academic_weekly_cost,
        inputs.emergency_fund,
        inputs.savings_fund,
        calc.allocations.food_allocation,
        calc.allocations.transport_allocation,
        calc.allocations.academic_allocation,
        calc.allocations.personal_allocation,
        calc.allocations.buffer_allocation,
        calc.allocations.other_allocation,
        calc.feasible,
        solutionType,
        budgetId,
        userId
      ]
    );

    res.json({
      success: true,
      message: 'Solution applied and allocations recalculated',
      solutionType,
      budget: updated.rows[0],
      calculation: calc
    });
  } catch (err) {
    next(err);
  }
};

module.exports = {
  createBudget,
  getCurrentBudget,
  updateBudget,
  recordEmergencyWithdrawal,
  getEmergencyWithdrawals,
  getBudgetHistory,
  calculateBudget,
  feasibilityCheck,
  applySolution
};
