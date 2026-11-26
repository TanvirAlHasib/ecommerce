import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../app/app_routes.dart';
import '../../../app/constants/app_colors.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/utils/validator.dart';
import '../../state_holders/auth_controller.dart';
import '../../widgets/app_logo_widget.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

/// Screen enabling newly registered users to complete their profile information.
class CompleteProfileScreen extends StatefulWidget {
  const CompleteProfileScreen({super.key});

  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _cityController = TextEditingController();
  final _addressController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthController>().user;
    if (user != null) {
      _firstNameController.text = user.firstName ?? '';
      _lastNameController.text = user.lastName ?? '';
      _mobileController.text = user.phone ?? '';
      _cityController.text = user.city ?? '';
      _addressController.text = user.address ?? '';
    }
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _mobileController.dispose();
    _cityController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _handleComplete() async {
    if (!_formKey.currentState!.validate()) return;

    final authController = context.read<AuthController>();
    final success = await authController.completeProfile(
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
      phone: _mobileController.text.trim(),
      city: _cityController.text.trim(),
      address: _addressController.text.trim(),
    );

    if (!mounted) return;

    if (success) {
      AppSnackBar.showSuccess(context, 'Profile updated successfully!');
      Navigator.pushReplacementNamed(context, AppRoutes.mainNav);
    } else {
      AppSnackBar.showError(
        context,
        authController.errorMessage ?? 'Failed to update profile. Please try again.',
      );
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
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pushReplacementNamed(context, AppRoutes.mainNav);
            },
            child: const Text(
              'Skip',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 10),
                const AppLogoWidget(
                  width: 80,
                  height: 80,
                  showText: false,
                ),
                const SizedBox(height: 20),
                const Text(
                  'Complete Profile',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Get started with us with your details',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 24),
                CustomTextField(
                  controller: _firstNameController,
                  hintText: 'First Name',
                  validator: (val) => Validator.validateRequired(val, 'First name'),
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  controller: _lastNameController,
                  hintText: 'Last Name',
                  validator: (val) => Validator.validateRequired(val, 'Last name'),
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  controller: _mobileController,
                  hintText: 'Mobile',
                  keyboardType: TextInputType.phone,
                  validator: Validator.validatePhone,
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  controller: _cityController,
                  hintText: 'City',
                  validator: (val) => Validator.validateRequired(val, 'City'),
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  controller: _addressController,
                  hintText: 'Shipping Address',
                  maxLines: 2,
                  validator: (val) => Validator.validateRequired(val, 'Shipping address'),
                ),
                const SizedBox(height: 24),
                CustomButton(
                  text: 'Complete',
                  isLoading: authController.isLoading,
                  onPressed: _handleComplete,
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
