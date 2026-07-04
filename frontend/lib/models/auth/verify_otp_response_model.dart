class VerifyOtpResponseModel {
  final String message;
  final String? token; // In case the backend returns a token required for resetting the password

  VerifyOtpResponseModel({required this.message, this.token});

  factory VerifyOtpResponseModel.fromJson(Map<String, dynamic> json) {
    return VerifyOtpResponseModel(
      message: json['message'] ?? 'OTP verified successfully',
      token: json['token'],
    );
  }
}
