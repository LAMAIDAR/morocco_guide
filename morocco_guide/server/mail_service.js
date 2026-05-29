const crypto = require('node:crypto');
const nodemailer = require('nodemailer');

function buildTransport() {
  const host = process.env.SMTP_HOST;
  const port = Number(process.env.SMTP_PORT || 587);
  const secure = String(process.env.SMTP_SECURE || '').toLowerCase() === 'true' || port === 465;
  const user = process.env.SMTP_USER;
  const pass = process.env.SMTP_PASS;

  if (!host || !user || !pass) {
    return null;
  }

  return nodemailer.createTransport({
    host,
    port,
    secure,
    auth: { user, pass },
  });
}

function getFromAddress() {
  return process.env.SMTP_FROM || process.env.SMTP_USER || 'no-reply@morocco.guide';
}

function hasPlaceholderValue(value = '') {
  const text = String(value).toLowerCase();
  return text.includes('tonadresse') ||
    text.includes('mot_de_passe') ||
    text.includes('example.com') ||
    text.includes('change-me') ||
    text.includes('placeholder');
}

async function sendMail({ to, subject, text, html }) {
  const transport = buildTransport();
  if (!transport) {
    throw new Error('SMTP not configured. Set SMTP_HOST, SMTP_PORT, SMTP_USER and SMTP_PASS in server/.env');
  }

  const smtpUser = process.env.SMTP_USER || '';
  const smtpPass = process.env.SMTP_PASS || '';
  const smtpHost = process.env.SMTP_HOST || '';
  if (hasPlaceholderValue(smtpUser) || hasPlaceholderValue(smtpPass) || hasPlaceholderValue(smtpHost)) {
    throw new Error('SMTP placeholders detected in server/.env. Replace SMTP_HOST, SMTP_USER and SMTP_PASS with real provider values before testing password reset.');
  }

  await transport.sendMail({
    from: getFromAddress(),
    to,
    subject,
    text,
    html,
  });
}

function randomPassword(length = 12) {
  const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz23456789!@#$%';
  let out = '';
  for (let i = 0; i < length; i += 1) {
    out += chars[crypto.randomInt(0, chars.length)];
  }
  return out;
}

module.exports = { sendMail, randomPassword };