import 'package:flutter/material.dart';
import '../../../../app/constants/app_colors.dart';
import '../../../../data/models/category_model.dart';

/// Circular/rounded category icon widget with title.
class CategoryItemWidget extends StatelessWidget {
  final CategoryModel category;
  final VoidCallback onTap;

  const CategoryItemWidget({
    super.key,
    required this.category,
    required this.onTap,
  });

  IconData _getCategoryIcon(String title) {
    switch (title.toLowerCase().trim()) {
      case 'electronics':
        return Icons.computer_outlined;
      case 'food':
        return Icons.restaurant_outlined;
      case 'fashion':
        return Icons.checkroom_outlined;
      case 'furniture':
        return Icons.chair_outlined;
      case 'shoes':
        return Icons.ice_skating_outlined;
      case 'beauty':
        return Icons.face_retouching_natural_outlined;
      case 'sports':
        return Icons.sports_soccer_outlined;
      default:
        return Icons.category_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              _getCategoryIcon(category.title),
              color: AppColors.primary,
              size: 28,
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            width: 68,
            child: Text(
              category.title,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
