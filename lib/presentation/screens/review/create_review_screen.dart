import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../app/constants/app_colors.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/utils/validator.dart';
import '../../../data/models/product_model.dart';
import '../../state_holders/auth_controller.dart';
import '../../state_holders/review_controller.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

/// Screen allowing users to write and submit a product review.
class CreateReviewScreen extends StatefulWidget {
  final ProductModel product;

  const CreateReviewScreen({super.key, required this.product});

  @override
  State<CreateReviewScreen> createState() => _CreateReviewScreenState();
}

class _CreateReviewScreenState extends State<CreateReviewScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _reviewController = TextEditingController();
  double _selectedRating = 5.0;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthController>().user;
    if (user != null) {
      _firstNameController.text = user.firstName ?? '';
      _lastNameController.text = user.lastName ?? '';
    }
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _reviewController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    final reviewController = context.read<ReviewController>();
    final success = await reviewController.createReview(
      productId: widget.product.id,
      comment: _reviewController.text.trim(),
      rating: _selectedRating,
    );

    if (!mounted) return;

    if (success) {
      AppSnackBar.showSuccess(context, 'Review submitted successfully!');
      Navigator.pop(context);
    } else {
      AppSnackBar.showError(
        context,
        reviewController.errorMessage ?? 'Failed to submit review.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final reviewController = context.watch<ReviewController>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Create Review',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColors.textPrimary, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomTextField(
                  controller: _firstNameController,
                  hintText: 'First Name',
                  validator: (val) => Validator.validateRequired(val, 'First Name'),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _lastNameController,
                  hintText: 'Last Name',
                  validator: (val) => Validator.validateRequired(val, 'Last Name'),
                ),
                const SizedBox(height: 16),
                // Star Rating selector
                Row(
                  children: [
                    const Text(
                      'Rating:',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Row(
                      children: List.generate(5, (index) {
                        final starIndex = index + 1;
                        return InkWell(
                          onTap: () {
                            setState(() {
                              _selectedRating = starIndex.toDouble();
                            });
                          },
                          child: Icon(
                            starIndex <= _selectedRating ? Icons.star : Icons.star_border,
                            color: AppColors.ratingStar,
                            size: 28,
                          ),
                        );
                      }),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _reviewController,
                  hintText: 'Write Review',
                  maxLines: 7,
                  validator: (val) => Validator.validateRequired(val, 'Review content'),
                ),
                const SizedBox(height: 24),
                CustomButton(
                  text: 'Submit',
                  isLoading: reviewController.isSubmitting,
                  onPressed: _handleSubmit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
