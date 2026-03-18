jest.mock('../config/database', () => ({
  query: jest.fn(),
}));

jest.mock('bcryptjs', () => ({
  hash: jest.fn(),
  compare: jest.fn(),
}));

jest.mock('../utils/mailer', () => ({
  sendPasswordResetEmail: jest.fn(),
}));

const jwt = require('jsonwebtoken');
const bcrypt = require('bcryptjs');
const db = require('../config/database');
const authController = require('./authController');
const { sendPasswordResetEmail } = require('../utils/mailer');

function createRes() {
  return {
    status: jest.fn().mockReturnThis(),
    json: jest.fn().mockReturnThis(),
  };
}

describe('authController', () => {
  beforeEach(() => {
    jest.clearAllMocks();
    process.env.JWT_SECRET = 'test-secret';
    process.env.NODE_ENV = 'development';
  });

  test('register rejects mismatched passwords', async () => {
    const req = {
      body: {
        name: 'Ada',
        email: 'ada@example.com',
        password: 'Password123',
        confirmPassword: 'Mismatch123',
      },
    };
    const res = createRes();
    const next = jest.fn();

    await authController.register(req, res, next);

    expect(res.status).toHaveBeenCalledWith(400);
    expect(res.json).toHaveBeenCalledWith({
      success: false,
      message: 'Passwords do not match',
    });
    expect(db.query).not.toHaveBeenCalled();
    expect(next).not.toHaveBeenCalled();
  });

  test('register rejects duplicate email', async () => {
    db.query.mockResolvedValueOnce({ rows: [{ id: 1 }] });

    const req = {
      body: {
        name: 'Ada',
        email: 'ada@example.com',
        password: 'Password123',
        confirmPassword: 'Password123',
      },
    };
    const res = createRes();
    const next = jest.fn();

    await authController.register(req, res, next);

    expect(res.status).toHaveBeenCalledWith(409);
    expect(res.json).toHaveBeenCalledWith({
      success: false,
      message: 'An account with this email already exists',
    });
    expect(next).not.toHaveBeenCalled();
  });

  test('register creates a user and returns a token', async () => {
    db.query
      .mockResolvedValueOnce({ rows: [] })
      .mockResolvedValueOnce({
        rows: [
          {
            id: 7,
            name: 'Ada',
            email: 'ada@example.com',
            status: 'active',
          },
        ],
      });
    bcrypt.hash.mockResolvedValue('hashed-password');

    const req = {
      body: {
        name: ' Ada ',
        email: 'ADA@EXAMPLE.COM ',
        password: 'Password123',
        confirmPassword: 'Password123',
      },
    };
    const res = createRes();
    const next = jest.fn();

    await authController.register(req, res, next);

    expect(bcrypt.hash).toHaveBeenCalledWith('Password123', 12);
    expect(db.query).toHaveBeenNthCalledWith(
      2,
      expect.stringContaining('INSERT INTO users'),
      ['Ada', 'ada@example.com', 'hashed-password']
    );
    expect(res.status).toHaveBeenCalledWith(201);
    expect(res.json).toHaveBeenCalledWith(
      expect.objectContaining({
        success: true,
        message: 'Account created successfully',
        token: expect.any(String),
        user: expect.objectContaining({
          id: 7,
          name: 'Ada',
          email: 'ada@example.com',
          status: 'active',
          role: 'student',
          is_admin: false,
        }),
      })
    );
    expect(next).not.toHaveBeenCalled();
  });

  test('login rejects suspended user accounts', async () => {
    db.query.mockResolvedValueOnce({
      rows: [
        {
          id: 7,
          name: 'Ada',
          email: 'ada@example.com',
          password_hash: 'hash',
          status: 'suspended',
        },
      ],
    });

    const req = {
      body: {
        email: 'ada@example.com',
        password: 'Password123',
      },
    };
    const res = createRes();
    const next = jest.fn();

    await authController.login(req, res, next);

    expect(res.status).toHaveBeenCalledWith(403);
    expect(res.json).toHaveBeenCalledWith({
      success: false,
      message: 'Your account has been suspended. Please contact support.',
    });
    expect(bcrypt.compare).not.toHaveBeenCalled();
    expect(next).not.toHaveBeenCalled();
  });

  test('forgotPassword returns generic response and dev reset token', async () => {
    db.query.mockResolvedValueOnce({
      rows: [{ id: 7, email: 'ada@example.com' }],
    });

    const req = {
      body: {
        email: 'ada@example.com',
      },
    };
    const res = createRes();
    const next = jest.fn();

    await authController.forgotPassword(req, res, next);

    const payload = res.json.mock.calls[0][0];
    expect(payload.success).toBe(true);
    expect(payload.message).toContain('If an account with that email exists');
    expect(payload.resetToken).toEqual(expect.any(String));

    const decoded = jwt.verify(payload.resetToken, process.env.JWT_SECRET);
    expect(decoded).toEqual(
      expect.objectContaining({
        id: 7,
        email: 'ada@example.com',
        purpose: 'password_reset',
      })
    );
    expect(sendPasswordResetEmail).not.toHaveBeenCalled();
    expect(next).not.toHaveBeenCalled();
  });

  test('forgotPassword sends reset email in production and omits resetToken', async () => {
    process.env.NODE_ENV = 'production';
    sendPasswordResetEmail.mockResolvedValue(true);
    db.query.mockResolvedValueOnce({
      rows: [{ id: 7, email: 'ada@example.com' }],
    });

    const req = {
      body: {
        email: 'ada@example.com',
      },
    };
    const res = createRes();
    const next = jest.fn();

    await authController.forgotPassword(req, res, next);

    expect(sendPasswordResetEmail).toHaveBeenCalledWith({
      toEmail: 'ada@example.com',
      resetToken: expect.any(String),
    });

    const payload = res.json.mock.calls[0][0];
    expect(payload.success).toBe(true);
    expect(payload.message).toContain('If an account with that email exists');
    expect(payload.resetToken).toBeUndefined();
    expect(next).not.toHaveBeenCalled();
  });

  test('resetPassword rejects invalid tokens', async () => {
    const req = {
      body: {
        token: 'invalid-token',
        newPassword: 'Password123',
      },
    };
    const res = createRes();
    const next = jest.fn();

    await authController.resetPassword(req, res, next);

    expect(res.status).toHaveBeenCalledWith(400);
    expect(res.json).toHaveBeenCalledWith({
      success: false,
      message: 'Invalid or expired reset token',
    });
    expect(db.query).not.toHaveBeenCalled();
    expect(next).not.toHaveBeenCalled();
  });
});
