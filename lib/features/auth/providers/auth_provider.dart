import 'package:flutter_riverpod/flutter_riverpod.dart';

class AuthState {
  final bool isAuthenticated;
  final bool isLoading;
  final String? userId;
  final String? userName;
  final String? userEmail;
  final String? avatarUrl;

  const AuthState({
    this.isAuthenticated = false,
    this.isLoading = false,
    this.userId,
    this.userName,
    this.userEmail,
    this.avatarUrl,
  });

  AuthState copyWith({
    bool? isAuthenticated,
    bool? isLoading,
    String? userId,
    String? userName,
    String? userEmail,
    String? avatarUrl,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isLoading: isLoading ?? this.isLoading,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userEmail: userEmail ?? this.userEmail,
      avatarUrl: avatarUrl ?? this.avatarUrl,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(const AuthState());

  Future<String?> signInWithEmail(String email, String password) async {
    state = state.copyWith(isLoading: true);
    try {
      // TODO: Integrate Supabase Auth
      // final response = await Supabase.instance.client.auth.signInWithPassword(
      //   email: email, password: password
      // );
      await Future.delayed(const Duration(seconds: 1)); // Simulate API
      state = state.copyWith(
        isLoading: false,
        isAuthenticated: true,
        userId: 'demo_user',
        userName: 'Demo User',
        userEmail: email,
      );
      return null;
    } catch (e) {
      state = state.copyWith(isLoading: false);
      return e.toString();
    }
  }

  Future<String?> signUpWithEmail(String email, String password, String name) async {
    state = state.copyWith(isLoading: true);
    try {
      // TODO: Integrate Supabase Auth
      await Future.delayed(const Duration(seconds: 1));
      state = state.copyWith(
        isLoading: false,
        isAuthenticated: true,
        userId: 'demo_user',
        userName: name,
        userEmail: email,
      );
      return null;
    } catch (e) {
      state = state.copyWith(isLoading: false);
      return e.toString();
    }
  }

  Future<String?> signInWithGoogle() async {
    state = state.copyWith(isLoading: true);
    try {
      // TODO: Integrate Google Sign-In + Supabase
      await Future.delayed(const Duration(seconds: 1));
      state = state.copyWith(
        isLoading: false,
        isAuthenticated: true,
        userId: 'google_user',
        userName: 'Google User',
      );
      return null;
    } catch (e) {
      state = state.copyWith(isLoading: false);
      return e.toString();
    }
  }

  Future<void> signOut() async {
    // TODO: await Supabase.instance.client.auth.signOut();
    state = const AuthState();
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>(
  (ref) => AuthNotifier(),
);
