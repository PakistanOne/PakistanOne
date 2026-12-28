const nodemailer = require('nodemailer');

const port = Number(process.env.EMAIL_PORT || 465);
const transporter = nodemailer.createTransport({
  host: process.env.EMAIL_HOST || 'smtp.gmail.com',
  port,
  secure: port === 465,
  requireTLS: port !== 465,
  auth: {
    user: process.env.EMAIL_USER,
    pass: process.env.EMAIL_PASS,
  },
});

const sendEmail = async (to, subject, text, html) => {
  try {
    const mailOptions = {
      from: process.env.EMAIL_USER,
      to,
      subject,
      text,
      html, // Support for HTML content
    };

    await transporter.sendMail(mailOptions);
    return true;
  } catch (error) {
    console.error('Email delivery failed:', error.code || error.name);
    return false;
  }
};

module.exports = { sendEmail };
