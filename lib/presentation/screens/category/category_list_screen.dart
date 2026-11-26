import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../app/app_routes.dart';
import '../../../app/constants/app_colors.dart';
import '../../state_holders/category_controller.dart';
import '../../state_holders/main_nav_controller.dart';
import '../../widgets/loading_indicator.dart';
import '../home/widgets/category_item_widget.dart';

/// Screen listing all available categories in a clean multi-column grid.
class CategoryListScreen extends StatefulWidget {
  const CategoryListScreen({super.key});

  @override
  State<CategoryListScreen> createState() => _CategoryListScreenState();
}

class _CategoryListScreenState extends State<CategoryListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CategoryController>().loadCategories();
    });
  }

  @override
  Widget build(BuildContext context) {
    final catController = context.watch<CategoryController>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Categories',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColors.textPrimary, size: 20),
          onPressed: () {
            context.read<MainNavController>().selectHome();
          },
        ),
      ),
      body: catController.isLoading
          ? const LoadingIndicator()
          : RefreshIndicator(
              onRefresh: () => catController.loadCategories(),
              color: AppColors.primary,
              child: GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.8,
                ),
                itemCount: catController.categories.length,
                itemBuilder: (context, index) {
                  final category = catController.categories[index];
                  return CategoryItemWidget(
                    category: category,
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        AppRoutes.productListByCategory,
                        arguments: category,
                      );
                    },
                  );
                },
              ),
            ),
    );
  }
}
