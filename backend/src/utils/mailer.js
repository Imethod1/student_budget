const nodemailer = require('nodemailer');

let cachedTransporter;

function getTransporter() {
  if (cachedTransporter !== undefined) {
    return cachedTransporter;
  }

  const host = process.env.SMTP_HOST;
  const port = Number(process.env.SMTP_PORT || 587);
  const user = process.env.SMTP_USER;
  const password = process.env.SMTP_PASSWORD;

  if (!host || !user || !password) {
    cachedTransporter = null;
    return cachedTransporter;
  }

  cachedTransporter = nodemailer.createTransport({
    host,
    port,
    secure: port === 465,
    auth: {
      user,
      pass: password,
    },
  });

  return cachedTransporter;
}

function buildResetLink(resetToken) {
  const rawBase =
    process.env.RESET_PASSWORD_URL || 'http://localhost:5173/reset-password';
  const separator = rawBase.includes('?') ? '&' : '?';
  return `${rawBase}${separator}token=${encodeURIComponent(resetToken)}`;
}

async function sendPasswordResetEmail({ toEmail, resetToken }) {
  const transporter = getTransporter();
  if (!transporter) {
    return false;
  }

  const from = process.env.SMTP_FROM || process.env.SMTP_USER;
  if (!from) {
    return false;
  }

  const resetLink = buildResetLink(resetToken);

  await transporter.sendMail({
    from,
    to: toEmail,
    subject: 'Student Budget Manager password reset',
    text:
      'You requested a password reset for Student Budget Manager.\n\n' +
      `Reset link: ${resetLink}\n` +
      `Reset token: ${resetToken}\n\n` +
      'This link expires in 15 minutes. If you did not request this, ignore this email.',
    html:
      '<p>You requested a password reset for Student Budget Manager.</p>' +
      `<p><a href="${resetLink}">Reset your password</a></p>` +
      `<p>Reset token: <code>${resetToken}</code></p>` +
      '<p>This link expires in 15 minutes. If you did not request this, ignore this email.</p>',
  });

  return true;
}

module.exports = {
  sendPasswordResetEmail,
};
