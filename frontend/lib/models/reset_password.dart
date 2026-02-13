class ResetPassword {
  String email;
  String otp;
  DateTime expireTime;

  ResetPassword({
    required this.email,
    required this.otp,
    required this.expireTime,
  });

  factory ResetPassword.fromJson(Map<String, dynamic> json) {
    return ResetPassword(
      email: json['email'],
      otp: json['otp'],
      expireTime: DateTime.parse(json['expireTime']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'otp': otp,
      'expireTime': expireTime.toIso8601String(),
    };
  }
}
