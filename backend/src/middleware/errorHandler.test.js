const errorHandler = require('./errorHandler');

function createRes() {
  return {
    status: jest.fn().mockReturnThis(),
    json: jest.fn().mockReturnThis(),
  };
}

describe('errorHandler middleware', () => {
  let consoleSpy;

  beforeEach(() => {
    consoleSpy = jest.spyOn(console, 'error').mockImplementation(() => {});
  });

  afterEach(() => {
    consoleSpy.mockRestore();
  });

  test('includes stack traces in development mode', () => {
    process.env.NODE_ENV = 'development';
    const err = new Error('Boom');
    const req = {};
    const res = createRes();
    const next = jest.fn();

    errorHandler(err, req, res, next);

    expect(res.status).toHaveBeenCalledWith(500);
    expect(res.json).toHaveBeenCalledWith(
      expect.objectContaining({
        success: false,
        status: 500,
        message: 'Boom',
        stack: expect.any(String),
      })
    );
  });

  test('omits stack traces outside development and respects custom status', () => {
    process.env.NODE_ENV = 'production';
    const err = new Error('Forbidden');
    err.statusCode = 403;
    const req = {};
    const res = createRes();
    const next = jest.fn();

    errorHandler(err, req, res, next);

    expect(res.status).toHaveBeenCalledWith(403);
    expect(res.json).toHaveBeenCalledWith({
      success: false,
      status: 403,
      message: 'Forbidden',
    });
  });
});
