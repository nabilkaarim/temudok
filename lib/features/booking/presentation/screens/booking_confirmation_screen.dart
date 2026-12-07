import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_stepper.dart';
import '../providers/booking_flow_provider.dart';

class BookingConfirmationScreen extends ConsumerStatefulWidget {
  const BookingConfirmationScreen({super.key});

  @override
  ConsumerState<BookingConfirmationScreen> createState() =>
      _BookingConfirmationScreenState();
}

class _BookingConfirmationScreenState
    extends ConsumerState<BookingConfirmationScreen> {
  void _toPayment() {
    context.push('/booking/pembayaran');
  }

  @override
  Widget build(BuildContext context) {
    final flow = ref.watch(bookingFlowProvider);
    final poli = flow.selectedPoli;
    final doctor = flow.selectedDoctor;
    final slot = flow.selectedSlot;

    if (poli == null || doctor == null || slot == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) {
          context.go('/booking');
        }
      });
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Konfirmasi Janji Temu'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AppStepper(
                currentStep: 5,
                totalSteps: 5,
                label: 'Langkah 5 dari 5',
              ),
              const SizedBox(height: 16),
              Text(
                'Konfirmasi Janji Temu',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: 4),
              Text(
                'Periksa kembali detail janji temu Anda sebelum submit.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.neutralTextSecondary,
                    ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: SingleChildScrollView(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildRow('Poli', poli.name),
                          const Divider(height: 24),
                          _buildRow('Dokter', doctor.name),
                          const Divider(height: 24),
                          _buildRow('Spesialisasi', doctor.specialization),
                          const Divider(height: 24),
                          _buildRow('Tanggal', slot.date.toFormattedDate()),
                          const Divider(height: 24),
                          _buildRow(
                              'Jam', '${slot.startTime} - ${slot.endTime}'),
                          const Divider(height: 24),
                          _buildRow(
                            'Keluhan',
                            flow.complaint?.isNotEmpty == true
                                ? flow.complaint!
                                : '-',
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              AppButton(
                label: 'Lanjut ke Pembayaran',
                onPressed: _toPayment,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            color: AppColors.neutralTextSecondary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: AppColors.neutralTextPrimary,
          ),
        ),
      ],
    );
  }
}
