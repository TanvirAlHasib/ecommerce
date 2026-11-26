import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../app/app_routes.dart';
import '../../../app/constants/app_colors.dart';
import '../../../app/constants/app_constants.dart';
import '../../../core/storage/local_storage.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../state_holders/auth_controller.dart';
import '../../widgets/app_logo_widget.dart';
import '../../widgets/custom_button.dart';

/// Screen allowing the customer to enter the 4-digit OTP code with countdown timer.
class VerifyOtpScreen extends StatefulWidget {
  final String email;

  const VerifyOtpScreen({super.key, required this.email});

  @override
  State<VerifyOtpScreen> createState() => _VerifyOtpScreenState();
}

class _VerifyOtpScreenState extends State<VerifyOtpScreen> {
  final List<TextEditingController> _otpControllers =
      List.generate(4, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(4, (_) => FocusNode());

  int _countdown = AppConstants.otpExpireDurationSeconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _countdown = AppConstants.otpExpireDurationSeconds;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_countdown > 0) {
        setState(() {
          _countdown--;
        });
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (var c in _otpControllers) {
      c.dispose();
    }
    for (var f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  String get _otpCode => _otpControllers.map((c) => c.text.trim()).join();

  Future<void> _handleVerify() async {
    final otp = _otpCode;
    if (otp.length != 4) {
      AppSnackBar.showError(context, 'Please enter all 4 digits');
      return;
    }

    final authController = context.read<AuthController>();
    final success = await authController.verifyOtp(email: widget.email, otp: otp);

    if (!mounted) return;

    if (success) {
      AppSnackBar.showSuccess(context, 'Verification successful');
      final isProfileDone = LocalStorage.isProfileCompleted();
      if (!isProfileDone) {
        Navigator.pushReplacementNamed(context, AppRoutes.completeProfile);
      } else {
        Navigator.pushReplacementNamed(context, AppRoutes.mainNav);
      }
    } else {
      AppSnackBar.showError(
        context,
        authController.errorMessage ?? 'Invalid OTP code. Note: Static OTP is 1234.',
      );
    }
  }

  Future<void> _handleResend() async {
    if (_countdown > 0) return;

    final authController = context.read<AuthController>();
    final success = await authController.resendOtp(widget.email);

    if (!mounted) return;
    if (success) {
      AppSnackBar.showSuccess(context, 'New OTP code sent!');
      _startTimer();
    } else {
      AppSnackBar.showError(context, 'Failed to resend OTP.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final authController = context.watch<AuthController>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColors.textPrimary, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 30),
              const AppLogoWidget(
                width: 90,
                height: 90,
                showText: false,
              ),
              const SizedBox(height: 24),
              const Text(
                'Enter OTP Code',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'A 4 Digit OTP Code has been Sent',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 30),

              // 4 digit input boxes
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(4, (index) {
                  return SizedBox(
                    width: 54,
                    height: 54,
                    child: TextFormField(
                      controller: _otpControllers[index],
                      focusNode: _focusNodes[index],
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      maxLength: 1,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                      decoration: InputDecoration(
                        counterText: '',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: AppColors.primary, width: 2),
                        ),
                      ),
                      onChanged: (val) {
                        if (val.isNotEmpty && index < 3) {
                          _focusNodes[index + 1].requestFocus();
                        } else if (val.isEmpty && index > 0) {
                          _focusNodes[index - 1].requestFocus();
                        }
                        if (_otpCode.length == 4) {
                          _handleVerify();
                        }
                      },
                    ),
                  );
                }),
              ),
              const SizedBox(height: 24),

              CustomButton(
                text: 'Next',
                isLoading: authController.isLoading,
                onPressed: _handleVerify,
              ),
              const SizedBox(height: 24),

              // Countdown & Resend
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _countdown > 0
                        ? 'This code will expire in ${_countdown}s'
                        : 'Code expired. ',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  if (_countdown == 0)
                    InkWell(
                      onTap: _handleResend,
                      child: const Text(
                        'Resend Code',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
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
}
