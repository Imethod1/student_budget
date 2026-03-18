/**
 * Unit tests for mailer.js
 *
 * The module caches the nodemailer transporter at module scope, so each test
 * uses jest.resetModules() + re-require to get a fresh instance.
 */

let mailer;
let mockSendMail;
let mockCreateTransport;

beforeEach(() => {
  jest.resetModules();

  mockSendMail = jest.fn().mockResolvedValue({ messageId: '<test@example.com>' });
  mockCreateTransport = jest.fn(() => ({ sendMail: mockSendMail }));

  jest.mock('nodemailer', () => ({
    createTransport: mockCreateTransport,
  }));

  // Clear SMTP env vars before each test so cache starts clean
  delete process.env.SMTP_HOST;
  delete process.env.SMTP_PORT;
  delete process.env.SMTP_USER;
  delete process.env.SMTP_PASSWORD;
  delete process.env.SMTP_FROM;
  delete process.env.RESET_PASSWORD_URL;

  mailer = require('./mailer');
});

afterEach(() => {
  jest.restoreAllMocks();
});

describe('mailer — sendPasswordResetEmail', () => {
  test('returns false when SMTP_HOST is not set', async () => {
    process.env.SMTP_USER = 'user@example.com';
    process.env.SMTP_PASSWORD = 'secret';
    // SMTP_HOST deliberately absent

    const result = await mailer.sendPasswordResetEmail({
      toEmail: 'student@example.com',
      resetToken: 'abc123',
    });

    expect(result).toBe(false);
    expect(mockSendMail).not.toHaveBeenCalled();
  });

  test('returns false when SMTP_USER is not set', async () => {
    process.env.SMTP_HOST = 'smtp.example.com';
    process.env.SMTP_PASSWORD = 'secret';

    const result = await mailer.sendPasswordResetEmail({
      toEmail: 'student@example.com',
      resetToken: 'abc123',
    });

    expect(result).toBe(false);
    expect(mockSendMail).not.toHaveBeenCalled();
  });

  test('returns false when SMTP_PASSWORD is not set', async () => {
    process.env.SMTP_HOST = 'smtp.example.com';
    process.env.SMTP_USER = 'user@example.com';

    const result = await mailer.sendPasswordResetEmail({
      toEmail: 'student@example.com',
      resetToken: 'abc123',
    });

    expect(result).toBe(false);
    expect(mockSendMail).not.toHaveBeenCalled();
  });

  test('returns true and calls sendMail with correct fields', async () => {
    process.env.SMTP_HOST = 'smtp.example.com';
    process.env.SMTP_USER = 'no-reply@example.com';
    process.env.SMTP_PASSWORD = 'secret';
    process.env.SMTP_FROM = 'Budget App <no-reply@example.com>';

    const result = await mailer.sendPasswordResetEmail({
      toEmail: 'student@example.com',
      resetToken: 'tok_xyz',
    });

    expect(result).toBe(true);
    expect(mockSendMail).toHaveBeenCalledTimes(1);

    const mailOptions = mockSendMail.mock.calls[0][0];
    expect(mailOptions.from).toBe('Budget App <no-reply@example.com>');
    expect(mailOptions.to).toBe('student@example.com');
    expect(mailOptions.subject).toMatch(/password reset/i);
    expect(mailOptions.html).toContain('tok_xyz');
    expect(mailOptions.text).toContain('tok_xyz');
  });

  test('uses nodemailer.createTransport with SMTP config', async () => {
    process.env.SMTP_HOST = 'smtp.mailprovider.com';
    process.env.SMTP_PORT = '465';
    process.env.SMTP_USER = 'user@mailprovider.com';
    process.env.SMTP_PASSWORD = 'p@ssw0rd';
    process.env.SMTP_FROM = 'user@mailprovider.com';

    await mailer.sendPasswordResetEmail({
      toEmail: 'student@example.com',
      resetToken: 'tok_abc',
    });

    expect(mockCreateTransport).toHaveBeenCalledWith(
      expect.objectContaining({
        host: 'smtp.mailprovider.com',
        port: 465,
        secure: true, // port 465 → secure: true
        auth: {
          user: 'user@mailprovider.com',
          pass: 'p@ssw0rd',
        },
      }),
    );
  });

  test('uses RESET_PASSWORD_URL env var in the email link', async () => {
    process.env.SMTP_HOST = 'smtp.example.com';
    process.env.SMTP_USER = 'no-reply@example.com';
    process.env.SMTP_PASSWORD = 'secret';
    process.env.SMTP_FROM = 'no-reply@example.com';
    process.env.RESET_PASSWORD_URL = 'https://myapp.example.com/reset-password';

    await mailer.sendPasswordResetEmail({
      toEmail: 'student@example.com',
      resetToken: 'mytoken',
    });

    const mailOptions = mockSendMail.mock.calls[0][0];
    expect(mailOptions.html).toContain('https://myapp.example.com/reset-password');
    expect(mailOptions.html).toContain('mytoken');
    expect(mailOptions.text).toContain('https://myapp.example.com/reset-password');
  });

  test('falls back to SMTP_USER when SMTP_FROM is not set', async () => {
    process.env.SMTP_HOST = 'smtp.example.com';
    process.env.SMTP_USER = 'no-reply@fallback.com';
    process.env.SMTP_PASSWORD = 'secret';
    // SMTP_FROM deliberately absent

    await mailer.sendPasswordResetEmail({
      toEmail: 'student@example.com',
      resetToken: 'tok_fallback',
    });

    const mailOptions = mockSendMail.mock.calls[0][0];
    expect(mailOptions.from).toBe('no-reply@fallback.com');
  });

  test('caches transporter across multiple calls', async () => {
    process.env.SMTP_HOST = 'smtp.example.com';
    process.env.SMTP_USER = 'no-reply@example.com';
    process.env.SMTP_PASSWORD = 'secret';
    process.env.SMTP_FROM = 'no-reply@example.com';

    await mailer.sendPasswordResetEmail({ toEmail: 'a@b.com', resetToken: 'tok1' });
    await mailer.sendPasswordResetEmail({ toEmail: 'c@d.com', resetToken: 'tok2' });

    // createTransport should only have been called once despite two sends
    expect(mockCreateTransport).toHaveBeenCalledTimes(1);
    expect(mockSendMail).toHaveBeenCalledTimes(2);
  });
});
