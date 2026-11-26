class LoginRequest {
  const LoginRequest({
    required this.email,
    required this.password,
    this.remember = false,
  });

  final String email;
  final String password;
  final bool remember;
}