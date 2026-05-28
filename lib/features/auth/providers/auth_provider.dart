import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

class AuthState {
  final String? name;
  final String? email;
  final bool isLoggedIn;

  const AuthState({
    this.name,
    this.email,
    this.isLoggedIn = false,
  });

  AuthState copyWith({
    String? name,
    String? email,
    bool? isLoggedIn,
  }) {
    return AuthState(
      name: name ?? this.name,
      email: email ?? this.email,
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(const AuthState());

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    await Future.delayed(const Duration(seconds: 1));

    if (email.isNotEmpty && password.isNotEmpty) {
      state = AuthState(
        name: 'Arjun Menon',
        email: email,
        isLoggedIn: true,
      );

      return true;
    }

    return false;
  }

  Future<void> logout() async {
    state = const AuthState();
  }
}

final authProvider =
    StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});