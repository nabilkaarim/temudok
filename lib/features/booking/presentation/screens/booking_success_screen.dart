import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_button.dart';
import '../providers/booking_flow_provider.dart';

class BookingSuccessScreen extends ConsumerWidget {
  final String bookingCode;

  const BookingSuccessScreen({super.key, required this.bookingCode});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(
                Icons.check_circle_outline,
                size: 80,
                color: AppColors.success,
              ),
              const SizedBox(height: 24),
              Text(
                'Janji Temu Berhasil Dibuat',
                style: Theme.of(context).textTheme.headlineLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Simpan nomor booking Anda untuk konfirmasi ke resepsionis.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.neutralTextSecondary,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      const Text(
                        'Nomor Booking',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.neutralTextSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SelectableText(
                        bookingCode,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          color: AppColors.onSurface,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              AppButton(
                label: 'Lihat Riwayat Janji Temu',
                onPressed: () {
                  ref.read(bookingFlowProvider.notifier).reset();
                  context.go('/history');
                },
              ),
              const SizedBox(height: 12),
              AppButton(
                label: 'Kembali ke Beranda',
                isOutlined: true,
                onPressed: () {
                  ref.read(bookingFlowProvider.notifier).reset();
                  context.go('/home');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
