import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../app/app_routes.dart';
import '../../../app/constants/app_colors.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../data/models/category_model.dart';
import '../../state_holders/category_controller.dart';
import '../../state_holders/wishlist_controller.dart';
import '../../widgets/empty_view_widget.dart';
import '../../widgets/loading_indicator.dart';
import '../../widgets/product_card_widget.dart';

/// Screen listing products under a selected category.
class ProductListByCategoryScreen extends StatefulWidget {
  final CategoryModel category;

  const ProductListByCategoryScreen({super.key, required this.category});

  @override
  State<ProductListByCategoryScreen> createState() => _ProductListByCategoryScreenState();
}

class _ProductListByCategoryScreenState extends State<ProductListByCategoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CategoryController>().loadProductsByCategory(widget.category.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final catController = context.watch<CategoryController>();
    final wishlist = context.watch<WishlistController>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          widget.category.title,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColors.textPrimary, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: catController.isLoading
          ? const LoadingIndicator()
          : catController.categoryProducts.isEmpty
              ? EmptyViewWidget(
                  title: 'No Products Found',
                  message: 'There are currently no products available in ${widget.category.title}.',
                )
              : GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.65,
                  ),
                  itemCount: catController.categoryProducts.length,
                  itemBuilder: (context, index) {
                    final product = catController.categoryProducts[index];
                    final isFav = wishlist.isProductWishlisted(product.id);
                    return ProductCardWidget(
                      product: product,
                      isFavorite: isFav,
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          AppRoutes.productDetails,
                          arguments: product,
                        );
                      },
                      onFavoriteTap: () async {
                        final added = await wishlist.toggleWishlist(product);
                        if (context.mounted) {
                          AppSnackBar.showInfo(
                            context,
                            added ? 'Added to Wishlist' : 'Removed from Wishlist',
                          );
                        }
                      },
                    );
                  },
                ),
    );
  }
}
