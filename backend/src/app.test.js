jest.mock('./config/database', () => ({
  query: jest.fn(),
}));

jest.mock('bcryptjs', () => ({
  hash: jest.fn(),
  compare: jest.fn(),
}));

jest.mock('morgan', () => () => (req, res, next) => next());

const jwt = require('jsonwebtoken');
const request = require('supertest');
const bcrypt = require('bcryptjs');
const db = require('./config/database');
const app = require('./app');

describe('backend app integration', () => {
  let consoleSpy;

  beforeEach(() => {
    jest.clearAllMocks();
    process.env.JWT_SECRET = 'test-secret';
    process.env.NODE_ENV = 'test';
    consoleSpy = jest.spyOn(console, 'log').mockImplementation(() => {});
  });

  afterEach(() => {
    consoleSpy.mockRestore();
  });

  test('GET /health returns OK payload', async () => {
    const response = await request(app).get('/health');

    expect(response.status).toBe(200);
    expect(response.body.status).toBe('OK');
    expect(response.body.timestamp).toEqual(expect.any(String));
  });

  test('POST /api/auth/register creates a user through the route stack', async () => {
    db.query
      .mockResolvedValueOnce({ rows: [] })
      .mockResolvedValueOnce({
        rows: [
          {
            id: 5,
            name: 'Ada',
            email: 'ada@example.com',
            status: 'active',
          },
        ],
      });
    bcrypt.hash.mockResolvedValue('hashed-password');

    const response = await request(app).post('/api/auth/register').send({
      name: 'Ada',
      email: 'ada@example.com',
      password: 'Password123',
      confirmPassword: 'Password123',
    });

    expect(response.status).toBe(201);
    expect(response.body).toEqual(
      expect.objectContaining({
        success: true,
        message: 'Account created successfully',
        token: expect.any(String),
      })
    );
  });

  test('GET /api/budget/current rejects unauthenticated requests', async () => {
    const response = await request(app).get('/api/budget/current');

    expect(response.status).toBe(401);
    expect(response.body).toEqual({
      success: false,
      message: 'No token provided',
    });
  });

  test('GET /api/admin/users rejects non-admin tokens', async () => {
    const token = jwt.sign(
      { id: 5, email: 'ada@example.com', role: 'student' },
      process.env.JWT_SECRET
    );

    const response = await request(app)
      .get('/api/admin/users')
      .set('Authorization', `Bearer ${token}`);

    expect(response.status).toBe(403);
    expect(response.body).toEqual({
      success: false,
      message: 'Admin access required',
    });
  });

  test('POST /api/admin/admins enforces validation for admin payloads', async () => {
    const token = jwt.sign(
      { id: 1, email: 'root@example.com', role: 'super_admin' },
      process.env.JWT_SECRET
    );

    const response = await request(app)
      .post('/api/admin/admins')
      .set('Authorization', `Bearer ${token}`)
      .send({
        email: 'bad-email',
        password: 'short',
        role: 'viewer',
      });

    expect(response.status).toBe(422);
    expect(response.body.success).toBe(false);
    expect(response.body.errors.length).toBeGreaterThan(0);
  });

  test('GET /api/admin/users returns paginated data for admin users', async () => {
    const token = jwt.sign(
      { id: 1, email: 'root@example.com', role: 'super_admin' },
      process.env.JWT_SECRET
    );
    db.query
      .mockResolvedValueOnce({ rows: [{ count: '3' }] })
      .mockResolvedValueOnce({
        rows: [
          {
            id: 9,
            name: 'Ada',
            email: 'ada@example.com',
            status: 'active',
            budget_count: '1',
            total_spent: '5000',
          },
        ],
      });

    const response = await request(app)
      .get('/api/admin/users?page=1&limit=2')
      .set('Authorization', `Bearer ${token}`);

    expect(response.status).toBe(200);
    expect(response.body).toEqual({
      success: true,
      users: [
        {
          id: 9,
          name: 'Ada',
          email: 'ada@example.com',
          status: 'active',
          budget_count: '1',
          total_spent: '5000',
        },
      ],
      pagination: {
        total: 3,
        page: 1,
        limit: 2,
        pages: 2,
      },
    });
  });
});