import 'package:flutter/material.dart';
import '../../app/constants/app_colors.dart';

/// Circular color options selector matching the Product Details mockup.
class ColorSelectorWidget extends StatelessWidget {
  final List<String> colors;
  final String selectedColor;
  final ValueChanged<String> onSelected;

  const ColorSelectorWidget({
    super.key,
    required this.colors,
    required this.selectedColor,
    required this.onSelected,
  });

  Color _getColorFromName(String name) {
    switch (name.toLowerCase().trim()) {
      case 'red':
        return Colors.red;
      case 'green':
        return Colors.green;
      case 'blue':
        return Colors.blue;
      case 'black':
        return Colors.black;
      case 'white':
        return Colors.white;
      case 'grey':
      case 'gray':
        return Colors.grey;
      case 'yellow':
        return Colors.amber;
      case 'purple':
        return Colors.purple;
      case 'orange':
        return Colors.orange;
      case 'cyan':
      case 'teal':
        return AppColors.primary;
      default:
        return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Color',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          children: colors.map((colorName) {
            final isSelected = colorName.toLowerCase() == selectedColor.toLowerCase();
            final color = _getColorFromName(colorName);
            final isLight = color == Colors.white;

            return InkWell(
              onTap: () => onSelected(colorName),
              customBorder: const CircleBorder(),
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isLight ? AppColors.border : Colors.transparent,
                    width: 1.5,
                  ),
                  boxShadow: [
                    if (isSelected)
                      BoxShadow(
                        color: color.withOpacity(0.4),
                        blurRadius: 6,
                        spreadRadius: 2,
                      ),
                  ],
                ),
                child: isSelected
                    ? Icon(
                        Icons.check,
                        size: 16,
                        color: isLight ? Colors.black : Colors.white,
                      )
                    : null,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
