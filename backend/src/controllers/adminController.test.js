jest.mock('../config/database', () => ({
  query: jest.fn(),
}));

jest.mock('bcryptjs', () => ({
  hash: jest.fn(),
}));

const db = require('../config/database');
const bcrypt = require('bcryptjs');
const adminController = require('./adminController');

function createRes() {
  return {
    status: jest.fn().mockReturnThis(),
    json: jest.fn().mockReturnThis(),
  };
}

describe('adminController', () => {
  beforeEach(() => {
    jest.clearAllMocks();
  });

  test('getDashboard returns aggregated dashboard payload', async () => {
    db.query
      .mockResolvedValueOnce({
        rows: [
          {
            total_users: '12',
            active_users: '9',
            suspended_users: '2',
            new_this_week: '3',
          },
        ],
      })
      .mockResolvedValueOnce({
        rows: [
          {
            total_budgets: '8',
            active_budgets: '6',
            feasible_budgets: '5',
            avg_budget_amount: '250000.50',
          },
        ],
      })
      .mockResolvedValueOnce({
        rows: [
          {
            total_expenses: '40',
            total_spent: '100000',
            avg_expense: '2500',
            expenses_this_week: '7',
          },
        ],
      })
      .mockResolvedValueOnce({
        rows: [
          {
            action_type: 'user_suspended',
            description: 'User 5 suspended',
            created_at: '2026-03-11T00:00:00.000Z',
            admin_name: 'Root Admin',
            target_user_name: 'Ada',
          },
        ],
      });

    const req = {};
    const res = createRes();
    const next = jest.fn();

    await adminController.getDashboard(req, res, next);

    expect(res.json).toHaveBeenCalledWith({
      success: true,
      dashboard: {
        users: {
          total_users: '12',
          active_users: '9',
          suspended_users: '2',
          new_this_week: '3',
        },
        budgets: {
          total_budgets: '8',
          active_budgets: '6',
          feasible_budgets: '5',
          avg_budget_amount: '250000.50',
        },
        expenses: {
          total_expenses: '40',
          total_spent: '100000',
          avg_expense: '2500',
          expenses_this_week: '7',
        },
        recentActivity: [
          {
            action_type: 'user_suspended',
            description: 'User 5 suspended',
            created_at: '2026-03-11T00:00:00.000Z',
            admin_name: 'Root Admin',
            target_user_name: 'Ada',
          },
        ],
      },
    });
    expect(next).not.toHaveBeenCalled();
  });

  test('getUserDetails returns 404 for missing users', async () => {
    db.query.mockResolvedValueOnce({ rows: [] });

    const req = { params: { userId: '44' } };
    const res = createRes();
    const next = jest.fn();

    await adminController.getUserDetails(req, res, next);

    expect(res.status).toHaveBeenCalledWith(404);
    expect(res.json).toHaveBeenCalledWith({
      success: false,
      message: 'User not found',
    });
    expect(next).not.toHaveBeenCalled();
  });

  test('suspendUser updates user and logs admin activity', async () => {
    db.query
      .mockResolvedValueOnce({
        rows: [{ id: 44, name: 'Ada', email: 'ada@example.com' }],
      })
      .mockResolvedValueOnce({ rows: [] });

    const req = {
      user: { id: 1 },
      params: { userId: '44' },
      body: { reason: 'Repeated abuse' },
    };
    const res = createRes();
    const next = jest.fn();

    await adminController.suspendUser(req, res, next);

    expect(db.query).toHaveBeenNthCalledWith(
      1,
      expect.stringContaining("UPDATE users SET status = 'suspended'"),
      ['44']
    );
    expect(db.query).toHaveBeenNthCalledWith(
      2,
      expect.stringContaining('INSERT INTO activity_logs'),
      [1, 'user_suspended', '44', 'Repeated abuse']
    );
    expect(res.json).toHaveBeenCalledWith({
      success: true,
      message: 'User suspended',
      user: { id: 44, name: 'Ada', email: 'ada@example.com' },
    });
    expect(next).not.toHaveBeenCalled();
  });

  test('createAdminUser rejects duplicate emails', async () => {
    db.query.mockResolvedValueOnce({ rows: [{ id: 2 }] });

    const req = {
      user: { id: 1 },
      body: {
        name: 'Ops Admin',
        email: 'ops@example.com',
        password: 'Password123',
        role: 'support_admin',
      },
    };
    const res = createRes();
    const next = jest.fn();

    await adminController.createAdminUser(req, res, next);

    expect(res.status).toHaveBeenCalledWith(409);
    expect(res.json).toHaveBeenCalledWith({
      success: false,
      message: 'An admin with that email already exists',
    });
    expect(next).not.toHaveBeenCalled();
  });

  test('createAdminUser creates admin record and logs activity', async () => {
    db.query
      .mockResolvedValueOnce({ rows: [] })
      .mockResolvedValueOnce({
        rows: [
          {
            id: 9,
            name: 'Ops Admin',
            email: 'ops@example.com',
            role: 'support_admin',
            status: 'active',
            created_at: '2026-03-11T00:00:00.000Z',
          },
        ],
      })
      .mockResolvedValueOnce({ rows: [] });
    bcrypt.hash.mockResolvedValue('hashed-secret');

    const req = {
      user: { id: 1 },
      body: {
        name: ' Ops Admin ',
        email: 'OPS@EXAMPLE.COM ',
        password: 'Password123',
        role: 'support_admin',
      },
    };
    const res = createRes();
    const next = jest.fn();

    await adminController.createAdminUser(req, res, next);

    expect(bcrypt.hash).toHaveBeenCalledWith('Password123', 12);
    expect(db.query).toHaveBeenNthCalledWith(
      2,
      expect.stringContaining('INSERT INTO admin_users'),
      ['Ops Admin', 'ops@example.com', 'hashed-secret', 'support_admin']
    );
    expect(db.query).toHaveBeenNthCalledWith(
      3,
      expect.stringContaining('INSERT INTO activity_logs'),
      [1, 'admin_created', null, 'Admin user OPS@EXAMPLE.COM  created with role support_admin']
    );
    expect(res.status).toHaveBeenCalledWith(201);
    expect(res.json).toHaveBeenCalledWith({
      success: true,
      admin: {
        id: 9,
        name: 'Ops Admin',
        email: 'ops@example.com',
        role: 'support_admin',
        status: 'active',
        created_at: '2026-03-11T00:00:00.000Z',
      },
    });
    expect(next).not.toHaveBeenCalled();
  });

  test('updateAdminRole blocks changing your own role', async () => {
    const req = {
      user: { id: 7 },
      params: { adminId: '7' },
      body: { role: 'support_admin' },
    };
    const res = createRes();
    const next = jest.fn();

    await adminController.updateAdminRole(req, res, next);

    expect(res.status).toHaveBeenCalledWith(400);
    expect(res.json).toHaveBeenCalledWith({
      success: false,
      message: 'Cannot change your own role',
    });
    expect(next).not.toHaveBeenCalled();
  });

  test('deactivateAdmin blocks deactivating your own account', async () => {
    const req = {
      user: { id: 7 },
      params: { adminId: '7' },
    };
    const res = createRes();
    const next = jest.fn();

    await adminController.deactivateAdmin(req, res, next);

    expect(res.status).toHaveBeenCalledWith(400);
    expect(res.json).toHaveBeenCalledWith({
      success: false,
      message: 'Cannot deactivate your own account',
    });
    expect(next).not.toHaveBeenCalled();
  });
});
