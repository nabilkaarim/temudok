class AppConstants {
  AppConstants._();

  static const String appName = 'TemuDok';
  static const String appTagline = 'Janji Temu Dokter Lebih Mudah';

  // Storage keys
  static const String accessTokenKey = 'access_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userKey = 'user';
  static const String registeredUsersKey = 'registered_users';
  static const String bookingsKey = 'bookings';

  // Animation durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 300);

  // Pagination / limits
  static const int defaultPageSize = 20;

  // Date/Time formats
  static const String dateFormat = 'dd MMMM yyyy';
  static const String timeFormat = 'HH:mm';
  static const String dateTimeFormat = 'dd MMM yyyy, HH:mm';
  static const String bookingCodeFormat = 'JD-yyyyMMdd-###';
}
