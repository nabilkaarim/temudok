import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:go_router/go_router.dart';
import '../../../../shared/models/doctor.dart';
import '../../../../core/theme/app_colors.dart';

final adminDoctorListProvider = FutureProvider<List<Doctor>>((ref) async {
  final rows = await Supabase.instance.client
      .from('doctors')
      .select('*, poli!inner(name)')
      .order('id');

  return rows.map((row) {
    return Doctor(
      id: row['id'],
      name: row['name'],
      poliId: row['poli_id'] ?? 0,
      specialization: row['specialization'],
      photoAsset: row['photo_asset'],
      scheduleSummary: row['schedule_summary'],
      rating: (row['rating'] as num?)?.toDouble() ?? 0,
      priceOffline: row['price'] ?? 0,
      active: row['active'] ?? true,
    );
  }).toList();
});

class AdminDoctorListScreen extends ConsumerWidget {
  const AdminDoctorListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final doctorsAsync = ref.watch(adminDoctorListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Dokter'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.push('/admin/doctor/add'),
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
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.surfaceContainerLow,
                  backgroundImage: doctor.photoAsset != null
                      ? AssetImage(doctor.photoAsset!)
                      : null,
                  child: doctor.photoAsset == null
                      ? Text(
                          doctor.name[0],
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        )
                      : null,
                ),
                title: Text(doctor.name),
                subtitle: Text(doctor.specialization),
                trailing: PopupMenuButton(
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: Text('Edit'),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Text('Hapus'),
                    ),
                  ],
                  onSelected: (value) {
                    if (value == 'edit') {
                      context.push('/admin/doctor/edit', extra: doctor);
                    } else if (value == 'delete') {
                      _deleteDoctor(context, ref, doctor);
                    }
                  },
                ),
              ),
            );
          },
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }

  void _deleteDoctor(BuildContext context, WidgetRef ref, Doctor doctor) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Dokter'),
        content: Text('Yakin hapus ${doctor.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await Supabase.instance.client
          .from('doctors')
          .update({'active': false}).eq('id', doctor.id);
      ref.invalidate(adminDoctorListProvider);
    }
  }
}
