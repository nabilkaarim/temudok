import 'package:supabase_flutter/supabase_flutter.dart' hide User;
import '../../domain/entities/user.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';

class SupabaseAuthDataSource {
  final SupabaseClient _client;

  SupabaseAuthDataSource(this._client);

  Future<Result<User?>> getCurrentUser() async {
    try {
      final session = _client.auth.currentSession;
      if (session == null) return const Success(null);

      final profile = await _client
          .from('profiles')
          .select()
          .eq('id', session.user.id)
          .single();

      return Success(User(
        id: session.user.id,
        name: profile['name'] ?? '',
        email: session.user.email ?? '',
        phone: profile['phone'] ?? '',
        role: profile['role'] ?? 'patient',
        photoUrl: profile['photo_url'],
      ));
    } catch (e) {
      return const Success(null);
    }
  }

  Future<Result<User>> login(String email, String password) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );

      final user = response.user;
      if (user == null) {
        return FailureResult(const AuthFailure('Login gagal'));
      }

      final profile =
          await _client.from('profiles').select().eq('id', user.id).single();

      return Success(User(
        id: user.id,
        name: profile['name'] ?? '',
        email: user.email ?? '',
        phone: profile['phone'] ?? '',
        role: profile['role'] ?? 'patient',
        photoUrl: profile['photo_url'],
      ));
    } on AuthException catch (e) {
      return FailureResult(AuthFailure(e.message));
    } catch (e) {
      return FailureResult(const AuthFailure('Terjadi kesalahan'));
    }
  }

  Future<Result<User>> register({
    required String name,
    required String phone,
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signUp(
        email: email,
        password: password,
        data: {
          'name': name,
          'phone': phone,
        },
      );

      final user = response.user;
      if (user == null) {
        return FailureResult(const AuthFailure('Registrasi gagal'));
      }

      return Success(User(
        id: user.id,
        name: name,
        email: email,
        phone: phone,
      ));
    } on AuthException catch (e) {
      return FailureResult(AuthFailure(e.message));
    } catch (e) {
      return FailureResult(const AuthFailure('Terjadi kesalahan'));
    }
  }

  Future<Result<void>> logout() async {
    try {
      await _client.auth.signOut();
      return const Success(null);
    } catch (e) {
      return FailureResult(const AuthFailure('Logout gagal'));
    }
  }

  Future<Result<void>> updateProfile(User updatedUser) async {
    try {
      await _client.from('profiles').upsert({
        'id': updatedUser.id,
        'name': updatedUser.name,
        'phone': updatedUser.phone,
        'email': updatedUser.email,
        'photo_url': updatedUser.photoUrl,
        'updated_at': DateTime.now().toIso8601String(),
      });
      return const Success(null);
    } catch (e) {
      return FailureResult(const AuthFailure('Update profil gagal'));
    }
  }

  Future<Result<void>> forgotPassword(String email) async {
    try {
      await _client.auth.resetPasswordForEmail(email);
      return const Success(null);
    } catch (e) {
      return FailureResult(const AuthFailure('Gagal mengirim email reset'));
    }
  }

  Future<Result<void>> resetPassword(String code, String newPassword) async {
    return FailureResult(const AuthFailure('Gunakan link reset dari email'));
  }

  Future<Result<void>> resendOtp() async {
    return FailureResult(const AuthFailure('Tidak diperlukan di Supabase'));
  }

  Future<Result<User>> verifyOtp(String code) async {
    return FailureResult(const AuthFailure('Tidak diperlukan di Supabase'));
  }
}
