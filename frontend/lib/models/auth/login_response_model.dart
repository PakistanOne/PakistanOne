class LoginResponseModel {
  final String token;
  final String? message;
  final Map<String, dynamic>? user;

  LoginResponseModel({
    required this.token,
    this.message,
    this.user,
  });

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) {
    return LoginResponseModel(
      token: json['token'] ?? '',
      message: json['message'],
      user: json['user'],
    );
  }
}
