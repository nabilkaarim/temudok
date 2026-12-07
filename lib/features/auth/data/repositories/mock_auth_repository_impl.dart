import 'dart:math';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_datasource.dart';

class MockAuthRepositoryImpl implements AuthRepository {
  final AuthLocalDataSource _local;
  User? _currentUser;
  String? _pendingOtp;

  MockAuthRepositoryImpl(this._local);

  String _generateToken(User user) {
    return 'mock_token_${user.id}_${DateTime.now().millisecondsSinceEpoch}';
  }

  Future<void> _persistSession(User user) async {
    await _local.saveToken(_generateToken(user));
    await _local.saveUser(user);
  }

  @override
  Future<Result<User>> login(String identifier, String password) async {
    await Future.delayed(const Duration(milliseconds: 800));

    if (password.length < 8) {
      return const FailureResult(AuthFailure('Password minimal 8 karakter'));
    }

    // Akun demo default.
    if (identifier.toLowerCase() == 'budi@email.com' ||
        identifier == '081234567890') {
      if (password != 'password123') {
        return const FailureResult(AuthFailure('Email/HP atau password salah'));
      }
      _currentUser = const User(
        id: '1',
        name: 'Budi Setiawan',
        email: 'budi@email.com',
        phone: '081234567890',
        isVerified: true,
      );
      await _persistSession(_currentUser!);
      return Success(_currentUser!);
    }

    // Akun yang pernah didaftarkan.
    final registered = _local.findRegisteredUser(identifier);
    if (registered != null) {
      if (registered['password'] != password) {
        return const FailureResult(AuthFailure('Email/HP atau password salah'));
      }
      _currentUser = User(
        id: registered['id'] as String,
        name: registered['name'] as String,
        email: registered['email'] as String,
        phone: registered['phone'] as String,
        isVerified: registered['isVerified'] as bool? ?? false,
        photoUrl: registered['photoUrl'] as String?,
      );
      await _persistSession(_currentUser!);
      return Success(_currentUser!);
    }

    return const FailureResult(AuthFailure('Akun tidak ditemukan'));
  }

  @override
  Future<Result<User>> register({
    required String name,
    required String phone,
    required String email,
    required String password,
  }) async {
    await Future.delayed(const Duration(milliseconds: 800));

    if (email.toLowerCase() == 'budi@email.com') {
      return const FailureResult(
        ValidationFailure(
            'Email ini sudah terdaftar, coba masuk atau lupa password'),
      );
    }
    if (phone == '081234567890') {
      return const FailureResult(
        ValidationFailure('Nomor HP ini sudah terdaftar'),
      );
    }

    final existing = _local.findRegisteredUser(email);
    if (existing != null) {
      return const FailureResult(
        ValidationFailure(
            'Email ini sudah terdaftar, coba masuk atau lupa password'),
      );
    }

    _currentUser = User(
      id: '${Random().nextInt(100000) + 10}',
      name: name,
      email: email,
      phone: phone,
      isVerified: false,
    );
    _pendingOtp = '123456';

    // Simpan data pendaftaran, tetapi belum buat sesi login.
    await _local.saveRegisteredUser(_currentUser!, password);
    return Success(_currentUser!);
  }

  @override
  Future<Result<User?>> verifyOtp(String code) async {
    await Future.delayed(const Duration(milliseconds: 600));
    if (code == _pendingOtp || code == '123456') {
      _pendingOtp = null;
      if (_currentUser != null) {
        _currentUser = _currentUser!.copyWith(isVerified: true);
        // Tandai akun terverifikasi, tetapi jangan langsung buat sesi login.
        await _local.markRegisteredUserVerified(_currentUser!.email);
        return Success(_currentUser);
      }
      return const Success(null);
    }
    return const FailureResult(
        ValidationFailure('Kode OTP tidak valid atau sudah kadaluarsa'));
  }

  @override
  Future<Result<void>> resendOtp() async {
    await Future.delayed(const Duration(milliseconds: 500));
    _pendingOtp = '123456';
    return const Success(null);
  }

  @override
  Future<Result<void>> forgotPassword(String identifier) async {
    await Future.delayed(const Duration(milliseconds: 600));
    // Mode dummy: semua email/HP diterima dan kode OTP-nya 123456.
    _pendingOtp = '123456';
    return const Success(null);
  }

  @override
  Future<Result<void>> resetPassword(String code, String newPassword) async {
    await Future.delayed(const Duration(milliseconds: 800));
    if (code != '123456' && code != _pendingOtp) {
      return const FailureResult(
          ValidationFailure('Kode verifikasi tidak valid'));
    }
    if (newPassword.length < 8) {
      return const FailureResult(
          ValidationFailure('Password minimal 8 karakter'));
    }
    _pendingOtp = null;
    return const Success(null);
  }

  @override
  Future<Result<User?>> getCurrentUser() async {
    await Future.delayed(const Duration(milliseconds: 300));

    final token = _local.getToken();
    final user = _local.getUser();

    if (token == null || user == null) {
      _currentUser = null;
      return const Success(null);
    }

    _currentUser = user;
    return Success(user);
  }

  @override
  Future<Result<void>> logout() async {
    await Future.delayed(const Duration(milliseconds: 300));
    _currentUser = null;
    await _local.clear();
    return const Success(null);
  }

  @override
  Future<Result<void>> updateProfile(User user) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _currentUser = user;
    await _local.saveUser(user);
    await _local.updateRegisteredUser(user);
    return const Success(null);
  }
}
