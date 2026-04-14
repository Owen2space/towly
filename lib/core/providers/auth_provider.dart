import 'package:flutter_riverpod/flutter_riverpod.dart';

/// User roles
enum UserRole { customer, driver }

/// Auth state model
class AuthState {
  final bool isLoggedIn;
  final String? userId;
  final String? phone;
  final String? name;
  final UserRole? role;
  final bool isDriverRegistered;

  const AuthState({
    this.isLoggedIn = false,
    this.userId,
    this.phone,
    this.name,
    this.role,
    this.isDriverRegistered = false,
  });

  AuthState copyWith({
    bool? isLoggedIn,
    String? userId,
    String? phone,
    String? name,
    UserRole? role,
    bool? isDriverRegistered,
  }) {
    return AuthState(
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      userId: userId ?? this.userId,
      phone: phone ?? this.phone,
      name: name ?? this.name,
      role: role ?? this.role,
      isDriverRegistered: isDriverRegistered ?? this.isDriverRegistered,
    );
  }
}

/// Auth state notifier
class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(const AuthState());

  /// Simulate OTP verification and login
  Future<void> login({
    required String phone,
    required String role,
    String? name,
  }) async {
    // TODO: Replace with real Firebase Auth
    await Future.delayed(const Duration(milliseconds: 500));

    state = state.copyWith(
      isLoggedIn: true,
      userId: 'user_${DateTime.now().millisecondsSinceEpoch}',
      phone: phone,
      name: name ?? 'Towly User',
      role: role == 'driver' ? UserRole.driver : UserRole.customer,
      isDriverRegistered: role == 'driver' ? false : false,
    );
  }

  /// Mark driver as registered
  void completeDriverRegistration() {
    state = state.copyWith(isDriverRegistered: true);
  }

  /// Logout
  void logout() {
    state = const AuthState();
  }
}

final authStateProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});
