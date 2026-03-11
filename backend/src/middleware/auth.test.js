const jwt = require('jsonwebtoken');
const { verifyToken, verifyAdmin } = require('./auth');

function createRes() {
  return {
    status: jest.fn().mockReturnThis(),
    json: jest.fn().mockReturnThis(),
  };
}

describe('auth middleware', () => {
  beforeEach(() => {
    process.env.JWT_SECRET = 'test-secret';
  });

  test('verifyToken rejects missing tokens', () => {
    const req = { headers: {} };
    const res = createRes();
    const next = jest.fn();

    verifyToken(req, res, next);

    expect(res.status).toHaveBeenCalledWith(401);
    expect(res.json).toHaveBeenCalledWith({
      success: false,
      message: 'No token provided',
    });
    expect(next).not.toHaveBeenCalled();
  });

  test('verifyToken rejects invalid tokens', () => {
    const req = {
      headers: { authorization: 'Bearer invalid-token' },
    };
    const res = createRes();
    const next = jest.fn();

    verifyToken(req, res, next);

    expect(res.status).toHaveBeenCalledWith(401);
    expect(res.json).toHaveBeenCalledWith({
      success: false,
      message: 'Invalid or expired token',
    });
    expect(next).not.toHaveBeenCalled();
  });

  test('verifyToken attaches decoded user and calls next for valid tokens', () => {
    const token = jwt.sign(
      { id: 5, email: 'ada@example.com', role: 'student' },
      process.env.JWT_SECRET
    );
    const req = {
      headers: { authorization: `Bearer ${token}` },
    };
    const res = createRes();
    const next = jest.fn();

    verifyToken(req, res, next);

    expect(req.user).toEqual(
      expect.objectContaining({
        id: 5,
        email: 'ada@example.com',
        role: 'student',
      })
    );
    expect(next).toHaveBeenCalledTimes(1);
    expect(res.status).not.toHaveBeenCalled();
  });

  test('verifyAdmin rejects non-admin users', () => {
    const req = { user: { id: 5, role: 'student' } };
    const res = createRes();
    const next = jest.fn();

    verifyAdmin(req, res, next);

    expect(res.status).toHaveBeenCalledWith(403);
    expect(res.json).toHaveBeenCalledWith({
      success: false,
      message: 'Admin access required',
    });
    expect(next).not.toHaveBeenCalled();
  });

  test('verifyAdmin allows support admin users', () => {
    const req = { user: { id: 1, role: 'support_admin' } };
    const res = createRes();
    const next = jest.fn();

    verifyAdmin(req, res, next);

    expect(next).toHaveBeenCalledTimes(1);
    expect(res.status).not.toHaveBeenCalled();
  });
});
