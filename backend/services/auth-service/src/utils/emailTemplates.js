class EmailTemplates {
  getPasswordResetTemplate(otpCode) {
    return `
  <!DOCTYPE html>
  <html lang="en">
  <head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <style>
      body {
        margin: 0;
        padding: 0;
        font-family: 'Segoe UI', Inter, Arial, sans-serif;
        background-color: #f4f7f6;
        color: #333333;
      }
      .container {
        max-width: 600px;
        margin: 40px auto;
        background-color: #ffffff;
        border-radius: 12px;
        box-shadow: 0 8px 24px rgba(0, 0, 0, 0.05);
        overflow: hidden;
      }
      .header {
        background-color: #0F5A31;
        padding: 30px 20px;
        text-align: center;
        color: #ffffff;
      }
      .header h1 {
        margin: 0;
        font-size: 24px;
        font-weight: 600;
        letter-spacing: 0.5px;
      }
      .content {
        padding: 40px 30px;
      }
      .content p {
        font-size: 16px;
        line-height: 1.6;
        margin-bottom: 24px;
      }
      .otp-box {
        background-color: #f8faf9;
        border: 2px dashed #0F5A31;
        border-radius: 8px;
        padding: 24px;
        text-align: center;
        margin: 32px 0;
      }
      .otp-code {
        font-size: 42px;
        font-weight: 700;
        color: #0F5A31;
        letter-spacing: 8px;
        margin: 0;
      }
      .expiry-text {
        font-size: 14px;
        color: #666666;
        text-align: center;
        margin-top: -12px;
        margin-bottom: 32px;
      }
      .footer {
        background-color: #f9faf9;
        padding: 20px 30px;
        text-align: center;
        border-top: 1px solid #eeeeee;
      }
      .footer p {
        font-size: 14px;
        color: #888888;
        margin: 4px 0;
      }
      .brand-name {
        color: #0F5A31;
        font-weight: 600;
      }
      @media only screen and (max-width: 600px) {
        .container {
          margin: 20px 15px;
          width: auto;
        }
        .content {
          padding: 30px 20px;
        }
        .otp-code {
          font-size: 32px;
          letter-spacing: 6px;
        }
      }
    </style>
  </head>
  <body>
    <div class="container">
      <div class="header">
        <h1>Password Reset Request</h1>
      </div>
      <div class="content">
        <p>Hello,</p>
        <p>We received a request to reset the password for your <span class="brand-name">PakistanOne</span> account.</p>
        <p>Use the verification code below to continue:</p>
        
        <div class="otp-box">
          <p class="otp-code">${otpCode}</p>
        </div>
        
        <p class="expiry-text">This verification code will expire in <strong>5 minutes</strong>.</p>
        
        <p>If you did not request a password reset, you can safely ignore this email. Your password will remain unchanged.</p>
      </div>
      <div class="footer">
        <p>Thank you,</p>
        <p class="brand-name">PakistanOne Team</p>
        <br/>
        <p style="font-size: 12px;">This is an automated email. Please do not reply.</p>
      </div>
    </div>
  </body>
  </html>
  `;
  }
}

const emailTemplates = new EmailTemplates();

module.exports = {
  getPasswordResetTemplate: emailTemplates.getPasswordResetTemplate.bind(emailTemplates),
  EmailTemplates,
  emailTemplates,
};
