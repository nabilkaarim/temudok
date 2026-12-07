import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../shared/models/booking.dart';
import '../../../../shared/widgets/app_button.dart';
import '../providers/booking_history_provider.dart';

class FullPaymentScreen extends ConsumerStatefulWidget {
  final Booking booking;

  const FullPaymentScreen({super.key, required this.booking});

  @override
  ConsumerState<FullPaymentScreen> createState() => _FullPaymentScreenState();
}

class _FullPaymentScreenState extends ConsumerState<FullPaymentScreen> {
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
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Konfirmasi Pembayaran'),
        content: const Text(
          'Apakah Anda yakin ingin melakukan pembayaran penuh?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child:
                const Text('Batal', style: TextStyle(color: AppColors.danger)),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Ya, Bayar',
                style: TextStyle(color: AppColors.success)),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isSubmitting = true);

    await ref
        .read(bookingHistoryProvider.notifier)
        .payFullBooking(widget.booking);

    if (mounted) {
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pembayaran penuh berhasil. Janji temu selesai.'),
        ),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final booking = widget.booking;
    final remaining = booking.price - booking.paidAmount;
    final remainingFormatted = NumberFormat.currency(
      locale: 'id',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(remaining);
    final paidFormatted = NumberFormat.currency(
      locale: 'id',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(booking.paidAmount);
    final totalFormatted = NumberFormat.currency(
      locale: 'id',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(booking.price);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pembayaran Penuh'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Ringkasan Pembayaran',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: 4),
              Text(
                'Silakan lakukan pembayaran sisa setelah pemeriksaan.',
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
                      _buildRow('Kode Booking', booking.bookingCode),
                      const Divider(height: 24),
                      _buildRow('Dokter', booking.doctorName),
                      const Divider(height: 24),
                      _buildRow('Poli', booking.poliName),
                      const Divider(height: 24),
                      _buildRow('Tanggal', booking.date.toFormattedDate()),
                      const Divider(height: 24),
                      _buildRow('Jam', booking.time),
                      const Divider(height: 24),
                      _buildRow('Total Biaya', totalFormatted),
                      const Divider(height: 24),
                      _buildRow('Sudah Dibayar', paidFormatted),
                      const Divider(height: 24),
                      _buildRow(
                        'Sisa Pembayaran',
                        remainingFormatted,
                        valueColor: AppColors.neutralTextPrimary,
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
                            ? AppColors.primary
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
                          'Sisa Bayar',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: AppColors.neutralTextSecondary,
                                  ),
                        ),
                        Text(
                          remainingFormatted,
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.neutralTextPrimary,
                                  ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: AppButton(
                      label: 'Bayar Penuh',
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

  Widget _buildRow(String label, String value, {Color? valueColor}) {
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
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: valueColor ?? AppColors.neutralTextPrimary,
          ),
        ),
      ],
    );
  }
}
