import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/app_button.dart';
import '../providers/auth_provider.dart';

class VerifyOtpScreen extends ConsumerStatefulWidget {
  final String email;
  final String phone;
  final bool isForgotPassword;

  const VerifyOtpScreen({
    super.key,
    this.email = '',
    this.phone = '',
    this.isForgotPassword = false,
  });

  @override
  ConsumerState<VerifyOtpScreen> createState() => _VerifyOtpScreenState();
}

class _VerifyOtpScreenState extends ConsumerState<VerifyOtpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _otpController = TextEditingController();
  int _remainingSeconds = 60;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otpController.dispose();
    super.dispose();
  }

  void _startTimer() {
    _remainingSeconds = 60;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() => _remainingSeconds--);
      } else {
        timer.cancel();
      }
    });
  }

  Future<void> _verify() async {
    if (!_formKey.currentState!.validate()) return;

    final success = await ref.read(authProvider.notifier).verifyOtp(
          _otpController.text.trim(),
        );

    if (success && mounted) {
      if (widget.isForgotPassword) {
        context.push('/reset-password');
      } else {
        // Setelah verifikasi berhasil, user harus login manual.
        context.go(
          '/login',
          extra: {
            'message': 'Verifikasi berhasil. Silakan login terlebih dahulu.',
          },
        );
      }
    }
  }

  Future<void> _resend() async {
    await ref.read(authProvider.notifier).resendOtp();
    _startTimer();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kode OTP baru telah dikirim')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    ref.listen(authProvider, (previous, next) {
      if (next.status == AuthStatus.error && next.errorMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next.errorMessage!)),
        );
      }
    });

    final contactInfo = widget.email.isNotEmpty
        ? widget.email
        : (widget.phone.isNotEmpty ? widget.phone : 'email/HP Anda');

    return Scaffold(
      appBar: AppBar(
        title: Text(
            widget.isForgotPassword ? 'Verifikasi OTP' : 'Verifikasi Akun'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Masukkan kode verifikasi',
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  'Kode OTP 6 digit telah dikirim ke $contactInfo. Masukkan kode untuk melanjutkan.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.neutralTextSecondary,
                      ),
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _otpController,
                  validator: Validators.otp,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  maxLength: 6,
                  style: const TextStyle(
                    fontSize: 24,
                    letterSpacing: 16,
                    fontWeight: FontWeight.w500,
                  ),
                  decoration: const InputDecoration(
                    hintText: '000000',
                    counterText: '',
                  ),
                ),
                const SizedBox(height: 24),
                AppButton(
                  label: 'Verifikasi',
                  onPressed: _verify,
                  isLoading: authState.status == AuthStatus.loading,
                ),
                const SizedBox(height: 16),
                Center(
                  child: _remainingSeconds > 0
                      ? Text(
                          'Kirim ulang kode dalam ${_remainingSeconds}s',
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: AppColors.neutralTextSecondary,
                                  ),
                        )
                      : TextButton(
                          onPressed: _resend,
                          child: const Text('Kirim ulang kode'),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
