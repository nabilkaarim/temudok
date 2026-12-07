import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/models/booking.dart';
import '../../../../shared/models/doctor.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../history/presentation/providers/booking_history_provider.dart';

final adminDoctorProvider = FutureProvider<List<Doctor>>((ref) async {
  final rows =
      await Supabase.instance.client.from('doctors').select().order('id');
  print('✅ Admin load dokter: ${rows.length} data');
  return rows
      .map((row) => Doctor(
            id: row['id'],
            name: row['name'],
            poliId: row['poli_id'] ?? 0,
            specialization: row['specialization'],
            photoAsset: row['photo_asset'],
            scheduleSummary: row['schedule_summary'],
            rating: (row['rating'] as num?)?.toDouble() ?? 0,
            priceOffline: row['price'] ?? 0,
            active: row['active'] ?? true,
          ))
      .toList();
});

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final user = authState.user;
    print(
        '🔍 HomeScreen: user=${user?.email}, role=${user?.role}, isAdmin=${user?.isAdmin}');

    if (user?.isAdmin == true) return _buildAdminView(context, ref);

    final bookings = ref.watch(bookingHistoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/icons/logo_janjitemu.png',
              height: 32,
              errorBuilder: (context, error, stackTrace) => const Icon(
                  Icons.medical_services,
                  color: AppColors.onSurface),
            ),
            const SizedBox(width: 10),
            Text(
              'TemuDok',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: AppColors.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHero(context),
              const SizedBox(height: 24),
              _buildFeatures(context),
              const SizedBox(height: 24),
              _buildUpcomingAppointments(context, bookings),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAdminView(BuildContext context, WidgetRef ref) {
    final doctorsAsync = ref.watch(adminDoctorProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Dokter'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(adminDoctorProvider),
          ),
        ],
      ),
      body: doctorsAsync.when(
        data: (doctors) => ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: doctors.length,
          itemBuilder: (context, index) {
            final doctor = doctors[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: _buildDoctorPhoto(doctor),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(doctor.name,
                              style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 2),
                          Text(doctor.specialization,
                              style: Theme.of(context).textTheme.bodySmall),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 1),
                            decoration: BoxDecoration(
                              color: doctor.active
                                  ? const Color(0xFF16A34A)
                                      .withValues(alpha: 0.1)
                                  : const Color(0xFFDC2626)
                                      .withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              doctor.active ? 'Aktif' : 'Nonaktif',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: doctor.active
                                    ? const Color(0xFF16A34A)
                                    : const Color(0xFFDC2626),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      children: [
                        SizedBox(
                          width: 36,
                          height: 36,
                          child: OutlinedButton(
                            onPressed: () => context.push('/admin/doctor/edit',
                                extra: doctor),
                            style: OutlinedButton.styleFrom(
                              padding: EdgeInsets.zero,
                              foregroundColor: Colors.black,
                              side: const BorderSide(color: Colors.black),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8)),
                            ),
                            child: const Icon(Icons.edit, size: 18),
                          ),
                        ),
                        const SizedBox(height: 4),
                        SizedBox(
                          width: 36,
                          height: 36,
                          child: OutlinedButton(
                            onPressed: () =>
                                _toggleDoctorActive(context, ref, doctor),
                            style: OutlinedButton.styleFrom(
                              padding: EdgeInsets.zero,
                              foregroundColor: doctor.active
                                  ? AppColors.danger
                                  : const Color(0xFF16A34A),
                              side: BorderSide(
                                  color: doctor.active
                                      ? AppColors.danger
                                      : const Color(0xFF16A34A)),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8)),
                            ),
                            child: Icon(
                              doctor.active
                                  ? Icons.block
                                  : Icons.check_circle_outline,
                              size: 18,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.secondary,
        onPressed: () => context.push('/admin/doctor/add'),
        child: const Icon(Icons.add, color: AppColors.onSecondary),
      ),
    );
  }

  Widget _buildDoctorPhoto(Doctor doctor) {
    if (doctor.photoAsset == null) {
      return Container(
        width: 56,
        height: 56,
        color: AppColors.surfaceContainerLow,
        child: Center(
          child: Text(doctor.name[0],
              style:
                  const TextStyle(fontWeight: FontWeight.w700, fontSize: 22)),
        ),
      );
    }

    final path = doctor.photoAsset!;
    if (path.startsWith('assets/')) {
      return Image.asset(path, width: 56, height: 56, fit: BoxFit.cover);
    }
    if (File(path).existsSync()) {
      return Image.file(File(path), width: 56, height: 56, fit: BoxFit.cover);
    }
    return Container(
      width: 56,
      height: 56,
      color: AppColors.surfaceContainerLow,
      child: Center(
        child: Text(doctor.name[0],
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 22)),
      ),
    );
  }

  void _toggleDoctorActive(
      BuildContext context, WidgetRef ref, Doctor doctor) async {
    final isActive = doctor.active;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isActive ? 'Nonaktifkan Dokter' : 'Aktifkan Dokter'),
        content: Text(
            'Yakin ingin ${isActive ? 'menonaktifkan' : 'mengaktifkan'} ${doctor.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child:
                const Text('Batal', style: TextStyle(color: AppColors.danger)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(isActive ? 'Nonaktifkan' : 'Aktifkan',
                style: const TextStyle(color: AppColors.success)),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await Supabase.instance.client
          .from('doctors')
          .update({'active': !isActive}).eq('id', doctor.id);
      ref.invalidate(adminDoctorProvider);
    }
  }

  Future<String?> _heroAssetPath(BuildContext context) async {
    final bundle = DefaultAssetBundle.of(context);
    const candidates = [
      'assets/images/doctor_patient.webp',
      'assets/images/home_hero.svg',
      'assets/images/home_hero.png',
    ];
    for (final path in candidates) {
      try {
        await bundle.load(path);
        return path;
      } catch (_) {
        // Aset tidak ditemukan, coba format berikutnya.
      }
    }
    return null;
  }

  Widget _buildHero(BuildContext context) {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 200,
            decoration: const BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: FutureBuilder<String?>(
              future: _heroAssetPath(context),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                      valueColor:
                          AlwaysStoppedAnimation<Color>(AppColors.onSurface),
                    ),
                  );
                }

                final path = snapshot.data;
                if (path != null) {
                  if (path.endsWith('.svg')) {
                    return Padding(
                      padding: const EdgeInsets.all(16),
                      child: SvgPicture.asset(
                        path,
                        fit: BoxFit.contain,
                      ),
                    );
                  }
                  return ClipRRect(
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(12)),
                    child: Image.asset(
                      path,
                      fit: BoxFit.cover,
                      alignment: Alignment.topCenter,
                      width: double.infinity,
                      height: 200,
                    ),
                  );
                }

                return const Center(
                  child: Icon(
                    Icons.health_and_safety,
                    size: 80,
                    color: AppColors.onSurface,
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text(
                  'Janji Temu Dokter Lebih Mudah',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Akses layanan kesehatan terpercaya dengan jadwal yang fleksibel. Kelola janji temu Anda tanpa repot.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.neutralTextSecondary,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () => context.push('/booking/poli'),
                  icon: const Icon(Icons.arrow_forward),
                  label: const Text('Buat Janji Sekarang'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatures(BuildContext context) {
    final features = [
      (
        'Jadwal Fleksibel',
        'Pilih waktu kunjungan yang sesuai dengan Anda.',
        'assets/images/jadwal_fleksibel.jpg',
      ),
      (
        'Dokter Ahli',
        'Ditangani langsung oleh spesialis berpengalaman.',
        'assets/images/dokter_ahli.webp',
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Mengapa Memilih Kami?',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.1,
          children: [
            ...features.take(2).map((f) => _FeatureCard(
                  title: f.$1,
                  description: f.$2,
                  imagePath: f.$3,
                )),
          ],
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _buildUpcomingAppointments(
      BuildContext context, List<Booking>? bookings) {
    if (bookings == null) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    final upcoming = bookings.where((b) => b.isActive).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    final nearest = upcoming.take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Pemeriksaan Mendatang',
              style: Theme.of(context)
                  .textTheme
                  .headlineMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            TextButton(
              onPressed: () => context.push('/history'),
              child: const Text('Lihat Semua'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (upcoming.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const Icon(
                    Icons.calendar_today_outlined,
                    size: 48,
                    color: AppColors.neutralTextMuted,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Tidak ada pemeriksaan mendatang',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Buat janji temu baru untuk memulai.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          )
        else
          ...nearest.map((booking) => Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: InkWell(
                  onTap: () => context.push(
                    '/history/detail',
                    extra: booking,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                booking.date.day.toString(),
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.neutralTextPrimary,
                                ),
                              ),
                              Text(
                                _monthAbbr(booking.date),
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.neutralTextPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                booking.doctorName,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                booking.poliName,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  const Icon(Icons.access_time,
                                      size: 14, color: AppColors.secondary),
                                  const SizedBox(width: 4),
                                  Text(
                                    booking.time,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.secondary,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right,
                            color: AppColors.neutralTextMuted),
                      ],
                    ),
                  ),
                ),
              )),
      ],
    );
  }

  String _monthAbbr(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    return months[date.month - 1];
  }
}

class _FeatureCard extends StatelessWidget {
  final String title;
  final String description;
  final String? imagePath;

  const _FeatureCard({
    required this.title,
    required this.description,
    this.imagePath,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                imagePath!,
                width: double.infinity,
                height: 70,
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              description,
              style: Theme.of(context).textTheme.bodySmall,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
