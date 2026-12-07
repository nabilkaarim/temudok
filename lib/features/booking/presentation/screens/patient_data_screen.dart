import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/data/mock_data.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_stepper.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/booking_flow_provider.dart';

class PatientDataScreen extends ConsumerStatefulWidget {
  const PatientDataScreen({super.key});

  @override
  ConsumerState<PatientDataScreen> createState() => _PatientDataScreenState();
}

class _PatientDataScreenState extends ConsumerState<PatientDataScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _complaintController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final authState = ref.read(authProvider);
    final user = authState.user;

    _nameController.text = user?.name ?? mockPatient.name;
    _phoneController.text = user?.phone ?? mockPatient.phone;
    _emailController.text = user?.email ?? mockPatient.email;
    _complaintController.text = ref.read(bookingFlowProvider).complaint ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _complaintController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    ref.read(bookingFlowProvider.notifier).setComplaint(
          _complaintController.text.trim().isEmpty
              ? null
              : _complaintController.text.trim(),
        );
    context.push('/booking/konfirmasi');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Pasien'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AppStepper(
                  currentStep: 4,
                  totalSteps: 5,
                  label: 'Langkah 4 dari 5',
                ),
                const SizedBox(height: 16),
                Text(
                  'Isi Data Pasien',
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  'Data diri sudah terisi dari akun Anda. Tambahkan keluhan jika diperlukan.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.neutralTextSecondary,
                      ),
                ),
                const SizedBox(height: 20),
                AppTextField(
                  label: 'Nama Lengkap',
                  controller: _nameController,
                  readOnly: true,
                  prefixIcon: const Icon(Icons.person_outline),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'No. HP',
                  controller: _phoneController,
                  readOnly: true,
                  prefixIcon: const Icon(Icons.phone_outlined),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'Email',
                  controller: _emailController,
                  readOnly: true,
                  prefixIcon: const Icon(Icons.mail_outline),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'Keluhan (opsional)',
                  hint: 'Ceritakan keluhan singkat Anda',
                  controller: _complaintController,
                  maxLines: 4,
                  prefixIcon: const Icon(Icons.notes_outlined),
                ),
                const SizedBox(height: 24),
                AppButton(
                  label: 'Lanjut ke Konfirmasi',
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
