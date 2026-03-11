const express = require('express');
const request = require('supertest');
const {
  validateCreateAdmin,
  validateUpdateRole,
  validateUserListQuery,
  validateLogQuery,
} = require('./validateAdmin');

function buildApp(method, path, middleware) {
  const app = express();
  app.use(express.json());
  app[method](path, middleware, (req, res) => {
    res.json({ success: true });
  });
  return app;
}

describe('validateAdmin middleware', () => {
  test('validateCreateAdmin rejects invalid payloads', async () => {
    const app = buildApp('post', '/admins', validateCreateAdmin);

    const response = await request(app).post('/admins').send({
      name: '',
      email: 'bad-email',
      password: 'short',
      role: 'viewer',
    });

    expect(response.status).toBe(422);
    expect(response.body.success).toBe(false);
    expect(response.body.errors.some((error) => error.msg === 'name is required')).toBe(true);
    expect(response.body.errors.some((error) => error.msg === 'valid email is required')).toBe(true);
    expect(
      response.body.errors.some(
        (error) => error.msg === 'password must be at least 8 characters'
      )
    ).toBe(true);
  });

  test('validateUpdateRole accepts valid role changes', async () => {
    const app = buildApp('put', '/admins/:adminId/role', validateUpdateRole);

    const response = await request(app)
      .put('/admins/4/role')
      .send({ role: 'support_admin' });

    expect(response.status).toBe(200);
    expect(response.body).toEqual({ success: true });
  });

  test('validateUserListQuery rejects unsupported user status filters', async () => {
    const app = buildApp('get', '/users', validateUserListQuery);

    const response = await request(app).get('/users?status=pending&page=0');

    expect(response.status).toBe(422);
    expect(response.body.success).toBe(false);
    expect(
      response.body.errors.some(
        (error) => error.msg === 'status must be active, suspended, or deleted'
      )
    ).toBe(true);
    expect(
      response.body.errors.some(
        (error) => error.msg === 'page must be a positive integer'
      )
    ).toBe(true);
  });

  test('validateLogQuery accepts valid severity filters', async () => {
    const app = buildApp('get', '/logs', validateLogQuery);

    const response = await request(app).get('/logs?severity=high&limit=50&page=2');

    expect(response.status).toBe(200);
    expect(response.body).toEqual({ success: true });
  });
});
