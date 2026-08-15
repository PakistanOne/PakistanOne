class RegisterResponseModel {
  final String message;
  final Map<String, dynamic>? user;
  final String? token; // In case the backend returns it

  RegisterResponseModel({
    required this.message,
    this.user,
    this.token,
  });

  factory RegisterResponseModel.fromJson(Map<String, dynamic> json) {
    return RegisterResponseModel(
      message: json['message'] ?? 'Registration successful',
      user: json['user'],
      token: json['token'],
    );
  }
}
