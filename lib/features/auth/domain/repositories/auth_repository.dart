import '../../../../core/utils/result.dart';
import '../entities/user.dart';

abstract class AuthRepository {
  Future<Result<User>> login(String identifier, String password);
  Future<Result<User>> register({
    required String name,
    required String phone,
    required String email,
    required String password,
  });
  Future<Result<User?>> verifyOtp(String code);
  Future<Result<void>> resendOtp();
  Future<Result<void>> forgotPassword(String identifier);
  Future<Result<void>> resetPassword(String code, String newPassword);
  Future<Result<User?>> getCurrentUser();
  Future<Result<void>> logout();
  Future<Result<void>> updateProfile(User user);
}
