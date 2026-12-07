import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/models/doctor.dart';
import '../../../../shared/widgets/app_stepper.dart';
import '../../../../shared/widgets/doctor_card.dart';
import '../providers/booking_flow_provider.dart';

final _doctorByPoliProvider =
    FutureProvider.family<List<Doctor>, int>((ref, poliId) async {
  final rows = await Supabase.instance.client
      .from('doctors')
      .select()
      .eq('poli_id', poliId)
      .eq('active', true)
      .order('id');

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
          ))
      .toList();
});

class SelectDoctorScreen extends ConsumerWidget {
  final int poliId;

  const SelectDoctorScreen({super.key, required this.poliId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final flow = ref.watch(bookingFlowProvider);
    final doctorsAsync = ref.watch(_doctorByPoliProvider(poliId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pilih Dokter'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(_doctorByPoliProvider(poliId)),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AppStepper(
                currentStep: 2,
                totalSteps: 5,
                label: 'Langkah 2 dari 5',
              ),
              const SizedBox(height: 16),
              Text(
                'Pilih Dokter',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: 4),
              Text(
                'Pilih dokter yang tersedia di poli yang Anda pilih.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.neutralTextSecondary,
                    ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: doctorsAsync.when(
                  data: (doctors) => doctors.isEmpty
                      ? const Center(
                          child: Text('Tidak ada dokter tersedia di poli ini'),
                        )
                      : ListView.builder(
                          itemCount: doctors.length,
                          itemBuilder: (context, index) {
                            final doctor = doctors[index];
                            final isSelected =
                                flow.selectedDoctor?.id == doctor.id;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: DoctorCard(
                                doctor: doctor,
                                buttonLabel: isSelected ? 'Terpilih' : 'Pilih',
                                onTap: () {
                                  ref
                                      .read(bookingFlowProvider.notifier)
                                      .selectDoctor(doctor);
                                  context.push(
                                      '/booking/jadwal?dokter=${doctor.id}');
                                },
                              ),
                            );
                          },
                        ),
                  loading: () => const Center(
                    child: CircularProgressIndicator(),
                  ),
                  error: (_, __) => const Center(
                    child: Text('Gagal memuat data dokter'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
