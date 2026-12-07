import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/verify_otp_screen.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/reset_password_screen.dart';
import '../../features/auth/presentation/screens/forgot_password_success_screen.dart';
import '../../features/main_nav/presentation/screens/main_nav_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/booking/presentation/screens/select_poli_screen.dart';
import '../../features/booking/presentation/screens/select_doctor_screen.dart';
import '../../features/booking/presentation/screens/select_schedule_screen.dart';
import '../../features/booking/presentation/screens/patient_data_screen.dart';
import '../../features/booking/presentation/screens/booking_confirmation_screen.dart';
import '../../features/booking/presentation/screens/booking_fee_payment_screen.dart';
import '../../features/booking/presentation/screens/booking_success_screen.dart';
import '../../features/history/presentation/screens/history_screen.dart';
import '../../features/history/presentation/screens/full_payment_screen.dart';
import '../../features/history/presentation/screens/booking_detail_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/profile/presentation/screens/edit_profile_screen.dart';
import '../../features/admin/presentation/screens/admin_doctor_list_screen.dart';
import '../../features/admin/presentation/screens/admin_doctor_form_screen.dart';
import '../../shared/models/booking.dart';
import '../../shared/models/doctor.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _bookingNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'booking');

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/splash',
    debugLogDiagnostics: true,
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/verifikasi',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return VerifyOtpScreen(
            email: extra?['email'] as String? ?? '',
            phone: extra?['phone'] as String? ?? '',
          );
        },
      ),
      GoRoute(
        path: '/lupa-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/lupa-password/verifikasi',
        builder: (context, state) =>
            const VerifyOtpScreen(isForgotPassword: true),
      ),
      GoRoute(
        path: '/reset-password',
        builder: (context, state) => const ResetPasswordScreen(),
      ),
      GoRoute(
        path: '/lupa-password/sukses',
        builder: (context, state) => const ForgotPasswordSuccessScreen(),
      ),
      GoRoute(
        path: '/admin/doctors',
        builder: (context, state) => const AdminDoctorListScreen(),
      ),
      GoRoute(
        path: '/admin/doctor/add',
        builder: (context, state) => const AdminDoctorFormScreen(),
      ),
      GoRoute(
        path: '/admin/doctor/edit',
        builder: (context, state) {
          final doctor = state.extra as Doctor;
          return AdminDoctorFormScreen(doctor: doctor);
        },
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => MainNavScreen(
          navigationShell: navigationShell,
        ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _bookingNavigatorKey,
            routes: [
              GoRoute(
                path: '/booking',
                builder: (context, state) => const SelectPoliScreen(),
                routes: [
                  GoRoute(
                    path: 'poli',
                    builder: (context, state) => const SelectPoliScreen(),
                  ),
                  GoRoute(
                    path: 'dokter',
                    builder: (context, state) {
                      final poliId =
                          int.tryParse(state.uri.queryParameters['poli'] ?? '');
                      return SelectDoctorScreen(poliId: poliId ?? 0);
                    },
                  ),
                  GoRoute(
                    path: 'jadwal',
                    builder: (context, state) {
                      final doctorId = int.tryParse(
                          state.uri.queryParameters['dokter'] ?? '');
                      return SelectScheduleScreen(doctorId: doctorId ?? 0);
                    },
                  ),
                  GoRoute(
                    path: 'data',
                    builder: (context, state) => const PatientDataScreen(),
                  ),
                  GoRoute(
                    path: 'konfirmasi',
                    builder: (context, state) =>
                        const BookingConfirmationScreen(),
                  ),
                  GoRoute(
                    path: 'pembayaran',
                    builder: (context, state) =>
                        const BookingFeePaymentScreen(),
                  ),
                  GoRoute(
                    path: 'sukses',
                    builder: (context, state) {
                      final bookingCode = state.uri.queryParameters['id'] ?? '';
                      return BookingSuccessScreen(bookingCode: bookingCode);
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/history',
                builder: (context, state) => const HistoryScreen(),
                routes: [
                  GoRoute(
                    path: 'pembayaran',
                    builder: (context, state) {
                      final booking = state.extra as Booking;
                      return FullPaymentScreen(booking: booking);
                    },
                  ),
                  GoRoute(
                    path: 'detail',
                    builder: (context, state) {
                      final booking = state.extra as Booking;
                      return BookingDetailScreen(booking: booking);
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen(),
                routes: [
                  GoRoute(
                    path: 'edit',
                    builder: (context, state) => const EditProfileScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Halaman tidak ditemukan: ${state.uri.path}'),
      ),
    ),
  );
});
