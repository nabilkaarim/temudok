class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'https://api.kliniksehat.example.com';
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);

  // Auth endpoints
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String verifyOtp = '/auth/otp/verify';
  static const String resendOtp = '/auth/resend-otp';
  static const String forgotPassword = '/auth/forgot-password';
  static const String resetPassword = '/auth/reset-password';
  static const String me = '/auth/me';

  // Booking endpoints
  static const String poli = '/poli';
  static const String doctors = '/dokter';
  static const String slots = '/slot';
  static const String bookings = '/janji-temu';
  static const String myBookings = '/janji-temu/me';
}
