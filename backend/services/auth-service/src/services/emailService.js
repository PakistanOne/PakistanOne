const nodemailer = require('nodemailer');

class EmailService {
  constructor({ mailer = nodemailer, environment = process.env } = {}) {
    this.mailer = mailer;
    this.environment = environment;
    this.transporter = this.createTransporter();
    this.sendEmail = this.sendEmail.bind(this);
  }

  createTransporter() {
    return this.mailer.createTransport({
      host: this.environment.EMAIL_HOST || 'smtp.gmail.com',
      port: this.environment.EMAIL_PORT || 465,
      secure: this.environment.EMAIL_PORT == 465,
      auth: { user: this.environment.EMAIL_USER, pass: this.environment.EMAIL_PASS },
    });
  }

  async sendEmail(to, subject, text, html) {
    try {
      const mailOptions = {
        from: this.environment.EMAIL_USER,
        to,
        subject,
        text,
        html,
      };
      const info = await this.transporter.sendMail(mailOptions);
      console.log(`Email sent successfully to ${to}: ${info.response}`);
      return true;
    } catch (error) {
      console.error(`Error sending email to ${to}:`, error);
      return false;
    }
  }
}

const emailService = new EmailService();

module.exports = {
  sendEmail: emailService.sendEmail,
  EmailService,
  emailService,
};
