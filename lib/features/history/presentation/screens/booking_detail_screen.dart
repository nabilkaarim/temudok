import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../shared/models/booking.dart';

class BookingDetailScreen extends StatelessWidget {
  final Booking booking;

  const BookingDetailScreen({super.key, required this.booking});

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(
      locale: 'id',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    final createdAtFormatted =
        DateFormat('dd MMMM yyyy, HH:mm', 'id_ID').format(booking.createdAt);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Janji Temu'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            booking.bookingCode,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.neutralTextPrimary,
                            ),
                          ),
                          _StatusBadge(status: booking.status),
                        ],
                      ),
                      const Divider(height: 24),
                      _buildRow('Dokter', booking.doctorName),
                      const Divider(height: 24),
                      _buildRow('Poli', booking.poliName),
                      const Divider(height: 24),
                      _buildRow('Tanggal', booking.date.toFormattedDate()),
                      const Divider(height: 24),
                      _buildRow('Jam', booking.time),
                      const Divider(height: 24),
                      _buildRow('Keluhan', booking.complaint ?? '-'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildRow('Total Biaya', currency.format(booking.price)),
                      const Divider(height: 24),
                      _buildRow(
                          'Booking Fee', currency.format(booking.bookingFee)),
                      const Divider(height: 24),
                      _buildRow(
                          'Sudah Dibayar', currency.format(booking.paidAmount)),
                      const Divider(height: 24),
                      _buildRow(
                        'Sisa Pembayaran',
                        currency.format(booking.price - booking.paidAmount),
                        valueColor: AppColors.neutralTextPrimary,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: _buildRow('Dibuat Pada', createdAtFormatted),
                ),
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

class _StatusBadge extends StatelessWidget {
  final BookingStatus status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    late Color color;
    late String label;

    switch (status) {
      case BookingStatus.pendingPayment:
        color = AppColors.warning;
        label = 'Menunggu Bayar';
        break;
      case BookingStatus.waitingConfirmation:
        color = AppColors.warning;
        label = 'Menunggu';
        break;
      case BookingStatus.confirmed:
        color = AppColors.secondary;
        label = 'Terkonfirmasi';
        break;
      case BookingStatus.ongoing:
        color = AppColors.primary;
        label = 'Berlangsung';
        break;
      case BookingStatus.completed:
        color = AppColors.primary;
        label = 'Selesai';
        break;
      case BookingStatus.cancelled:
        color = AppColors.danger;
        label = 'Dibatalkan';
        break;
    }

    final textColor =
        color == AppColors.primary ? AppColors.neutralTextPrimary : color;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: textColor,
        ),
      ),
    );
  }
}
