class AuthResult {
  final bool success;
  final String message;

  const AuthResult({required this.success, required this.message});
}

class AuthService {
  // Baad mein yahan FirebaseAuth ya API call lagayi ja sakti hai
  Future<AuthResult> login({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    final cleanEmail = email.trim();

    if (cleanEmail.isEmpty || !cleanEmail.contains('@')) {
      return const AuthResult(
        success: false,
        message: 'Barah-e-karam durust email address likhein.',
      );
    }

    if (password.length < 6) {
      return const AuthResult(
        success: false,
        message: 'Password kam az kam 6 characters ka hona chahiye.',
      );
    }

    // Thora sa loading delay taake UI state test ho sake
    await Future.delayed(const Duration(milliseconds: 600));

    return AuthResult(
      success: true,
      message: 'Login kamyab raha ($cleanEmail).',
    );
  }
}
