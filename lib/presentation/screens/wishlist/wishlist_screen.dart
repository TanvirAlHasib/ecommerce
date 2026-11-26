import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../app/app_routes.dart';
import '../../../app/constants/app_colors.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../state_holders/main_nav_controller.dart';
import '../../state_holders/wishlist_controller.dart';
import '../../widgets/empty_view_widget.dart';
import '../../widgets/loading_indicator.dart';
import '../../widgets/product_card_widget.dart';

/// Screen displaying the user's favorite products.
class WishlistScreen extends StatefulWidget {
  const WishlistScreen({super.key});

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WishlistController>().loadWishlist();
    });
  }

  @override
  Widget build(BuildContext context) {
    final wishlist = context.watch<WishlistController>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Wish List',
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
      body: wishlist.isLoading
          ? const LoadingIndicator()
          : wishlist.wishlistItems.isEmpty
              ? EmptyViewWidget(
                  icon: Icons.favorite_border,
                  title: 'Your Wishlist is Empty',
                  message: 'Explore our catalog and tap the heart icon to save products here.',
                  buttonText: 'Discover Products',
                  onButtonPressed: () {
                    context.read<MainNavController>().selectHome();
                  },
                )
              : GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.65,
                  ),
                  itemCount: wishlist.wishlistItems.length,
                  itemBuilder: (context, index) {
                    final item = wishlist.wishlistItems[index];
                    final product = item.product;
                    if (product == null) return const SizedBox.shrink();

                    return ProductCardWidget(
                      product: product,
                      isFavorite: true,
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          AppRoutes.productDetails,
                          arguments: product,
                        );
                      },
                      onFavoriteTap: () async {
                        await wishlist.removeFromWishlist(item.id);
                        if (context.mounted) {
                          AppSnackBar.showInfo(context, 'Removed from Wishlist');
                        }
                      },
                    );
                  },
                ),
    );
  }
}
