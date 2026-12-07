import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../shared/models/booking.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../providers/booking_history_provider.dart';

enum DateFilter { sevenDays, oneMonth, all }

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  DateFilter _activeFilter = DateFilter.all;

  List<Booking> _filterBookings(List<Booking> bookings) {
    final now = DateTime.now();
    switch (_activeFilter) {
      case DateFilter.sevenDays:
        final cutoff = now.subtract(const Duration(days: 7));
        return bookings.where((b) => b.date.isAfter(cutoff)).toList();
      case DateFilter.oneMonth:
        final cutoff = now.subtract(const Duration(days: 30));
        return bookings.where((b) => b.date.isAfter(cutoff)).toList();
      case DateFilter.all:
        return bookings;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bookings = ref.watch(bookingHistoryProvider);

    if (bookings == null) {
      return DefaultTabController(
        length: 2,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Riwayat Janji Temu'),
            bottom: const TabBar(
              labelColor: AppColors.secondary,
              unselectedLabelColor: AppColors.neutralTextSecondary,
              indicatorColor: AppColors.secondary,
              tabs: [
                Tab(text: 'Aktif'),
                Tab(text: 'Selesai'),
              ],
            ),
          ),
          body: const Center(child: CircularProgressIndicator()),
        ),
      );
    }

    final activeBookings = bookings.where((b) => b.isActive).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    final pastBookings = _filterBookings(
      bookings.where((b) => !b.isActive).toList()
        ..sort((a, b) => b.date.compareTo(a.date)),
    );

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Riwayat Janji Temu'),
          bottom: const TabBar(
            labelColor: AppColors.secondary,
            unselectedLabelColor: AppColors.neutralTextSecondary,
            indicatorColor: AppColors.secondary,
            tabs: [
              Tab(text: 'Aktif'),
              Tab(text: 'Selesai'),
            ],
          ),
        ),
        body: Column(
          children: [
            _buildFilterChips(),
            Expanded(
              child: TabBarView(
                children: [
                  _BookingList(
                    bookings: activeBookings,
                    emptyTitle: 'Belum ada janji temu aktif',
                    emptySubtitle:
                        'Buat janji temu baru untuk melihatnya di sini.',
                    ref: ref,
                  ),
                  _BookingList(
                    bookings: pastBookings,
                    emptyTitle: 'Belum ada riwayat',
                    emptySubtitle:
                        'Riwayat janji temu yang sudah selesai akan muncul di sini.',
                    ref: ref,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Row(
        children: [
          _FilterChip(
            label: '7 Hari',
            selected: _activeFilter == DateFilter.sevenDays,
            onTap: () => setState(() => _activeFilter = DateFilter.sevenDays),
          ),
          const SizedBox(width: 8),
          _FilterChip(
            label: '1 Bulan',
            selected: _activeFilter == DateFilter.oneMonth,
            onTap: () => setState(() => _activeFilter = DateFilter.oneMonth),
          ),
          const SizedBox(width: 8),
          _FilterChip(
            label: 'Semua',
            selected: _activeFilter == DateFilter.all,
            onTap: () => setState(() => _activeFilter = DateFilter.all),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.secondary : AppColors.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? AppColors.secondary : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: selected
                ? AppColors.onSecondary
                : AppColors.neutralTextSecondary,
          ),
        ),
      ),
    );
  }
}

class _BookingList extends StatelessWidget {
  final List<Booking> bookings;
  final String emptyTitle;
  final String emptySubtitle;
  final WidgetRef ref;

  const _BookingList({
    required this.bookings,
    required this.emptyTitle,
    required this.emptySubtitle,
    required this.ref,
  });

  @override
  Widget build(BuildContext context) {
    if (bookings.isEmpty) {
      return EmptyState(
        title: emptyTitle,
        subtitle: emptySubtitle,
        icon: Icons.calendar_today_outlined,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: bookings.length,
      itemBuilder: (context, index) {
        final booking = bookings[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: InkWell(
            onTap: () => context.push(
              '/history/detail',
              extra: booking,
            ),
            borderRadius: BorderRadius.circular(12),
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
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.neutralTextPrimary,
                        ),
                      ),
                      _StatusBadge(status: booking.status),
                    ],
                  ),
                  const Divider(height: 20),
                  Text(
                    booking.doctorName,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    booking.poliName,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(Icons.calendar_today,
                          size: 14, color: AppColors.neutralTextSecondary),
                      const SizedBox(width: 6),
                      Text(
                        booking.date.toFormattedDate(),
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(width: 16),
                      const Icon(Icons.access_time,
                          size: 14, color: AppColors.neutralTextSecondary),
                      const SizedBox(width: 6),
                      Text(
                        booking.time,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                  if (booking.complaint?.isNotEmpty == true) ...[
                    const SizedBox(height: 12),
                    Text(
                      'Keluhan: ${booking.complaint}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                  if (booking.isActive) ...[
                    const SizedBox(height: 16),
                    if (booking.status == BookingStatus.waitingConfirmation)
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.success,
                            foregroundColor: AppColors.onPrimary,
                          ),
                          onPressed: () async {
                            final confirmed = await showDialog<bool>(
                              context: context,
                              builder: (dialogContext) => AlertDialog(
                                title: const Text('Konfirmasi Pemeriksaan'),
                                content: const Text(
                                  'Pasien sudah selesai diperiksa?',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.of(dialogContext).pop(false),
                                    child: const Text('Belum',
                                        style:
                                            TextStyle(color: AppColors.danger)),
                                  ),
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.of(dialogContext).pop(true),
                                    child: const Text('Ya',
                                        style: TextStyle(
                                            color: AppColors.success)),
                                  ),
                                ],
                              ),
                            );
                            if (confirmed == true && context.mounted) {
                              await ref
                                  .read(bookingHistoryProvider.notifier)
                                  .confirmExamination(booking.id);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                        'Pemeriksaan berhasil dikonfirmasi. Silakan lakukan pembayaran penuh.'),
                                  ),
                                );
                              }
                            }
                          },
                          icon: const Icon(Icons.medical_services_outlined),
                          label: const Text('Konfirmasi Pemeriksaan'),
                        ),
                      ),
                    if (booking.status == BookingStatus.confirmed)
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => context.push(
                            '/history/pembayaran',
                            extra: booking,
                          ),
                          icon: const Icon(Icons.payment_outlined),
                          label: const Text('Bayar Penuh'),
                        ),
                      ),
                    if (booking.status == BookingStatus.waitingConfirmation ||
                        booking.status == BookingStatus.confirmed)
                      const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () async {
                          final confirmed = await showDialog<bool>(
                            context: context,
                            builder: (dialogContext) => AlertDialog(
                              title: const Text('Batalkan Janji'),
                              content: const Text(
                                'Apakah Anda yakin ingin membatalkan janji temu ini? Uang yang sudah dibayarkan tidak bisa direfund.',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.of(dialogContext).pop(false),
                                  child: const Text('Tidak',
                                      style:
                                          TextStyle(color: AppColors.danger)),
                                ),
                                TextButton(
                                  onPressed: () =>
                                      Navigator.of(dialogContext).pop(true),
                                  child: const Text('Ya, Batalkan',
                                      style:
                                          TextStyle(color: AppColors.success)),
                                ),
                              ],
                            ),
                          );

                          if (confirmed == true && context.mounted) {
                            await ref
                                .read(bookingHistoryProvider.notifier)
                                .cancelBooking(booking.id);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content:
                                      Text('Janji temu berhasil dibatalkan'),
                                ),
                              );
                            }
                          }
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.danger,
                          side: const BorderSide(color: AppColors.danger),
                        ),
                        child: const Text('Batalkan Janji'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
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
