import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../../core/network/supabase_client.dart';
import '../../data/datasources/supabase_auth_datasource.dart';
import '../../data/repositories/supabase_auth_repository_impl.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';

final authBoxProvider = Provider<Box<dynamic>>((ref) {
  return Hive.box<dynamic>('auth');
});

final authLocalDataSourceProvider = Provider<SupabaseAuthDataSource>((ref) {
  return SupabaseAuthDataSource(ref.watch(supabaseClientProvider));
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return SupabaseAuthRepositoryImpl(ref.watch(authLocalDataSourceProvider));
});

enum AuthStatus { initial, loading, authenticated, unauthenticated, error }

class AuthState {
  final AuthStatus status;
  final User? user;
  final String? errorMessage;

  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.errorMessage,
  });

  AuthState copyWith({
    AuthStatus? status,
    User? user,
    String? errorMessage,
    bool clearUser = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: clearUser ? null : user ?? this.user,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  bool get isAuthenticated =>
      status == AuthStatus.authenticated && user != null;
}

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _repository;

  AuthNotifier(this._repository) : super(const AuthState());

  Future<bool> checkAuth() async {
    state = state.copyWith(status: AuthStatus.loading);
    final result = await _repository.getCurrentUser();
    return result.when(
      success: (user) {
        if (user != null) {
          state = AuthState(status: AuthStatus.authenticated, user: user);
          return true;
        }
        state = const AuthState(status: AuthStatus.unauthenticated);
        return false;
      },
      failure: (failure) {
        state = AuthState(
          status: AuthStatus.unauthenticated,
          errorMessage: failure.message,
        );
        return false;
      },
    );
  }

  Future<bool> login(String identifier, String password) async {
    state = state.copyWith(status: AuthStatus.loading, errorMessage: null);
    final result = await _repository.login(identifier, password);
    return result.when(
      success: (user) {
        state = AuthState(status: AuthStatus.authenticated, user: user);
        return true;
      },
      failure: (failure) {
        state = state.copyWith(
          status: AuthStatus.error,
          errorMessage: failure.message,
        );
        return false;
      },
    );
  }

  Future<bool> register({
    required String name,
    required String phone,
    required String email,
    required String password,
  }) async {
    state = state.copyWith(status: AuthStatus.loading, errorMessage: null);
    final result = await _repository.register(
      name: name,
      phone: phone,
      email: email,
      password: password,
    );
    return result.when(
      success: (user) {
        state = state.copyWith(
          status: AuthStatus.unauthenticated,
          clearUser: true,
        );
        return true;
      },
      failure: (failure) {
        state = state.copyWith(
          status: AuthStatus.error,
          errorMessage: failure.message,
        );
        return false;
      },
    );
  }

  Future<bool> resendOtp() async {
    state = state.copyWith(status: AuthStatus.loading, errorMessage: null);
    final result = await _repository.resendOtp();
    return result.when(
      success: (_) {
        state = state.copyWith(status: AuthStatus.initial);
        return true;
      },
      failure: (failure) {
        state = state.copyWith(
          status: AuthStatus.error,
          errorMessage: failure.message,
        );
        return false;
      },
    );
  }

  Future<bool> verifyOtp(String code) async {
    state = state.copyWith(status: AuthStatus.loading, errorMessage: null);
    final result = await _repository.verifyOtp(code);
    return result.when(
      success: (user) {
        // OTP valid, tetapi jangan langsung buat sesi login.
        // User harus login manual setelah verifikasi.
        state = state.copyWith(
          status: AuthStatus.unauthenticated,
          clearUser: true,
        );
        return true;
      },
      failure: (failure) {
        state = state.copyWith(
          status: AuthStatus.error,
          errorMessage: failure.message,
        );
        return false;
      },
    );
  }

  Future<bool> forgotPassword(String identifier) async {
    state = state.copyWith(status: AuthStatus.loading, errorMessage: null);
    final result = await _repository.forgotPassword(identifier);
    return result.when(
      success: (_) {
        state = state.copyWith(status: AuthStatus.unauthenticated);
        return true;
      },
      failure: (failure) {
        state = state.copyWith(
          status: AuthStatus.error,
          errorMessage: failure.message,
        );
        return false;
      },
    );
  }

  Future<bool> resetPassword(String code, String newPassword) async {
    state = state.copyWith(status: AuthStatus.loading, errorMessage: null);
    final result = await _repository.resetPassword(code, newPassword);
    return result.when(
      success: (_) {
        state = state.copyWith(status: AuthStatus.unauthenticated);
        return true;
      },
      failure: (failure) {
        state = state.copyWith(
          status: AuthStatus.error,
          errorMessage: failure.message,
        );
        return false;
      },
    );
  }

  Future<void> logout() async {
    state = state.copyWith(status: AuthStatus.loading);
    await _repository.logout();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  Future<bool> updateProfile({String? name, String? photoUrl}) async {
    final currentUser = state.user;
    if (currentUser == null) return false;

    final updatedUser = currentUser.copyWith(
      name: name,
      photoUrl: photoUrl,
    );

    state = state.copyWith(user: updatedUser);
    await _repository.updateProfile(updatedUser);
    return true;
  }

  void clearError() {
    state = state.copyWith(errorMessage: null, status: AuthStatus.initial);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.watch(authRepositoryProvider));
});
