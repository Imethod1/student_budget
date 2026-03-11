const requestValidator = require('./requestValidator');

describe('requestValidator middleware', () => {
  let consoleSpy;

  beforeEach(() => {
    consoleSpy = jest.spyOn(console, 'log').mockImplementation(() => {});
  });

  afterEach(() => {
    consoleSpy.mockRestore();
  });

  test('adds a request id and logs the request path', () => {
    const req = {
      method: 'GET',
      path: '/health',
    };
    const res = {};
    const next = jest.fn();

    requestValidator(req, res, next);

    expect(req.id).toEqual(expect.any(String));
    expect(req.id.length).toBeGreaterThan(5);
    expect(consoleSpy).toHaveBeenCalledTimes(1);
    expect(consoleSpy.mock.calls[0][0]).toContain(req.id);
    expect(consoleSpy.mock.calls[0][0]).toContain('GET /health');
    expect(next).toHaveBeenCalledTimes(1);
  });
});
