import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../../../core/utils/result.dart';
import '../datasources/supabase_auth_datasource.dart';

class SupabaseAuthRepositoryImpl implements AuthRepository {
  final SupabaseAuthDataSource _dataSource;

  SupabaseAuthRepositoryImpl(this._dataSource);

  @override
  Future<Result<User?>> getCurrentUser() => _dataSource.getCurrentUser();

  @override
  Future<Result<User>> login(String identifier, String password) =>
      _dataSource.login(identifier, password);

  @override
  Future<Result<User>> register({
    required String name,
    required String phone,
    required String email,
    required String password,
  }) =>
      _dataSource.register(
        name: name,
        phone: phone,
        email: email,
        password: password,
      );

  @override
  Future<Result<void>> logout() => _dataSource.logout();

  @override
  Future<Result<void>> updateProfile(User updatedUser) =>
      _dataSource.updateProfile(updatedUser);

  @override
  Future<Result<void>> forgotPassword(String identifier) =>
      _dataSource.forgotPassword(identifier);

  @override
  Future<Result<void>> resetPassword(String code, String newPassword) =>
      _dataSource.resetPassword(code, newPassword);

  @override
  Future<Result<void>> resendOtp() => _dataSource.resendOtp();

  @override
  Future<Result<User>> verifyOtp(String code) => _dataSource.verifyOtp(code);
}
