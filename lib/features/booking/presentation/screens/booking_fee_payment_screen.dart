import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../history/presentation/providers/booking_history_provider.dart';
import '../providers/booking_flow_provider.dart';

class BookingFeePaymentScreen extends ConsumerStatefulWidget {
  const BookingFeePaymentScreen({super.key});

  @override
  ConsumerState<BookingFeePaymentScreen> createState() =>
      _BookingFeePaymentScreenState();
}

class _BookingFeePaymentScreenState
    extends ConsumerState<BookingFeePaymentScreen> {
  final _bookingFee = 50000;
  String _selectedMethod = 'Tunai';
  bool _isSubmitting = false;

  final _paymentMethods = const [
    'Tunai',
    'Kartu Kredit/Debit',
    'Transfer Bank',
    'E-Wallet',
    'BPJS',
  ];

  Future<void> _pay() async {
    setState(() => _isSubmitting = true);

    final booking = ref.read(bookingFlowProvider.notifier).confirmBooking(
          patientId: 1,
        );

    ref.read(bookingHistoryProvider.notifier).addBooking(booking);
    final router = GoRouter.of(context);

    if (mounted) {
      setState(() => _isSubmitting = false);
      final choice = await showDialog<String>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          icon: const Icon(
            Icons.check_circle,
            color: AppColors.success,
            size: 56,
          ),
          title: const Text('Berhasil'),
          content: Text(
            'Booking fee berhasil dibayar dan janji temu dengan kode ${booking.bookingCode} telah dibuat. Sisa pembayaran dapat dilakukan setelah pemeriksaan.',
            textAlign: TextAlign.center,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop('history'),
              child: const Text('Lihat Riwayat'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop('booking'),
              child: const Text('Buat Janji Lagi'),
            ),
          ],
        ),
      );

      if (mounted) {
        ref.read(bookingFlowProvider.notifier).reset();
        if (choice == 'booking') {
          router.go('/booking');
        } else {
          router.go('/history');
        }
      }
    }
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

    final feeFormatted = NumberFormat.currency(
      locale: 'id',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(_bookingFee);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pembayaran Booking Fee'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Ringkasan Janji Temu',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: 4),
              Text(
                'Periksa kembali detail dan pilih metode pembayaran booking fee.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.neutralTextSecondary,
                    ),
              ),
              const SizedBox(height: 20),
              Card(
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
                      _buildRow('Jam', '${slot.startTime} - ${slot.endTime}'),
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
              const SizedBox(height: 24),
              Text(
                'Metode Pembayaran',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 12),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _paymentMethods.length,
                itemBuilder: (context, index) {
                  final method = _paymentMethods[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      title: Text(method),
                      trailing: Icon(
                        _selectedMethod == method
                            ? Icons.check_circle
                            : Icons.radio_button_unchecked,
                        color: _selectedMethod == method
                            ? AppColors.onSurface
                            : AppColors.neutralTextMuted,
                      ),
                      onTap: () => setState(() => _selectedMethod = method),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Booking Fee',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: AppColors.neutralTextSecondary,
                                  ),
                        ),
                        Text(
                          feeFormatted,
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.onSurface,
                                  ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: AppButton(
                      label: 'Bayar Booking Fee',
                      onPressed: _pay,
                      isLoading: _isSubmitting,
                    ),
                  ),
                ],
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
