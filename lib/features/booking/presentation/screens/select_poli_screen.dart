import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/data/mock_data.dart';
import '../../../../shared/models/poli.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_stepper.dart';
import '../providers/booking_flow_provider.dart';

class SelectPoliScreen extends ConsumerWidget {
  const SelectPoliScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final flow = ref.watch(bookingFlowProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pilih Poli'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AppStepper(
                currentStep: 1,
                totalSteps: 5,
                label: 'Langkah 1 dari 5',
              ),
              const SizedBox(height: 16),
              Text(
                'Pilih Poli Tujuan',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: 4),
              Text(
                'Silakan pilih poli yang sesuai dengan keluhan Anda untuk melanjutkan proses pendaftaran.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.neutralTextSecondary,
                    ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.2,
                  children: mockPoliList.map((poli) {
                    final isSelected = flow.selectedPoli?.id == poli.id;
                    return _PoliCard(
                      poli: poli,
                      isSelected: isSelected,
                      onTap: () => ref
                          .read(bookingFlowProvider.notifier)
                          .selectPoli(poli),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 12),
              AppButton(
                label: 'Lanjut',
                onPressed: flow.selectedPoli != null
                    ? () => context
                        .push('/booking/dokter?poli=${flow.selectedPoli!.id}')
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PoliCard extends StatelessWidget {
  final Poli poli;
  final bool isSelected;
  final VoidCallback onTap;

  const _PoliCard({
    required this.poli,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        color: isSelected ? AppColors.surfaceContainerLow : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: isSelected ? AppColors.onSurface : AppColors.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(12)),
                child: Image.asset(
                  poli.imageAsset ?? '',
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: 100,
                  errorBuilder: (context, error, stackTrace) => Icon(
                    _poliIcon(poli.iconName),
                    color: AppColors.onSurface,
                    size: 48,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  poli.name,
                  style: Theme.of(context).textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _poliIcon(String name) {
    switch (name) {
      case 'dentistry':
        return Icons.local_hospital;
      case 'child_care':
        return Icons.child_care;
      case 'monitor_heart':
        return Icons.monitor_heart;
      case 'visibility':
        return Icons.visibility;
      default:
        return Icons.medical_services;
    }
  }
}
