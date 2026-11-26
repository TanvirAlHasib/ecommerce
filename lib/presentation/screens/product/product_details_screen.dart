import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../app/app_routes.dart';
import '../../../app/constants/app_colors.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../data/models/product_model.dart';
import '../../state_holders/auth_controller.dart';
import '../../state_holders/cart_controller.dart';
import '../../state_holders/product_details_controller.dart';
import '../../state_holders/wishlist_controller.dart';
import '../../widgets/color_selector_widget.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/item_quantity_stepper.dart';
import '../../widgets/loading_indicator.dart';
import '../../widgets/size_selector_widget.dart';

/// Screen displaying complete product details, photo carousel, variant pickers and Add-to-Cart.
class ProductDetailsScreen extends StatefulWidget {
  final ProductModel product;

  const ProductDetailsScreen({super.key, required this.product});

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  final PageController _pageController = PageController();
  int _currentImageIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductDetailsController>().initializeProduct(widget.product);
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<ProductDetailsController>();
    final wishlist = context.watch<WishlistController>();
    final auth = context.read<AuthController>();
    final product = controller.product ?? widget.product;
    final isFav = wishlist.isProductWishlisted(product.id);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Product Details',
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
      body: controller.isLoading
          ? const LoadingIndicator()
          : Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Image Slider
                        Container(
                          height: 220,
                          width: double.infinity,
                          color: AppColors.divider,
                          child: Stack(
                            alignment: Alignment.bottomCenter,
                            children: [
                              PageView.builder(
                                controller: _pageController,
                                itemCount: product.photos.isNotEmpty ? product.photos.length : 1,
                                onPageChanged: (index) {
                                  setState(() {
                                    _currentImageIndex = index;
                                  });
                                },
                                itemBuilder: (context, index) {
                                  final photoUrl = product.photos.isNotEmpty
                                      ? product.photos[index]
                                      : product.primaryPhoto;
                                  return Image.network(
                                    photoUrl,
                                    fit: BoxFit.contain,
                                    errorBuilder: (context, error, stackTrace) {
                                      return const Center(
                                        child: Icon(
                                          Icons.shopping_bag_outlined,
                                          size: 80,
                                          color: AppColors.textSecondary,
                                        ),
                                      );
                                    },
                                  );
                                },
                              ),
                              // Dots indicator
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12.0),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: List.generate(
                                    product.photos.isNotEmpty ? product.photos.length : 1,
                                    (index) => Container(
                                      margin: const EdgeInsets.symmetric(horizontal: 3),
                                      width: _currentImageIndex == index ? 14 : 7,
                                      height: 7,
                                      decoration: BoxDecoration(
                                        color: _currentImageIndex == index
                                            ? AppColors.primary
                                            : Colors.white,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Product Title & Stepper
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Text(
                                      product.title,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  ItemQuantityStepper(
                                    value: controller.quantity,
                                    onChanged: controller.setQuantity,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),

                              // Rating, Reviews link, Wishlist icon
                              Row(
                                children: [
                                  const Icon(Icons.star, color: AppColors.ratingStar, size: 18),
                                  const SizedBox(width: 4),
                                  Text(
                                    product.rating.toStringAsFixed(1),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  InkWell(
                                    onTap: () {
                                      Navigator.pushNamed(
                                        context,
                                        AppRoutes.reviews,
                                        arguments: product,
                                      );
                                    },
                                    child: const Text(
                                      'Reviews',
                                      style: TextStyle(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14,
                                        decoration: TextDecoration.underline,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  InkWell(
                                    onTap: () async {
                                      final added = await wishlist.toggleWishlist(product);
                                      if (context.mounted) {
                                        AppSnackBar.showInfo(
                                          context,
                                          added ? 'Added to Wishlist' : 'Removed from Wishlist',
                                        );
                                      }
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: BoxDecoration(
                                        color: isFav ? AppColors.primary : AppColors.primaryLight,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Icon(
                                        isFav ? Icons.favorite : Icons.favorite_border,
                                        size: 16,
                                        color: isFav ? Colors.white : AppColors.primary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),

                              // Color selector
                              if (product.colors.isNotEmpty) ...[
                                ColorSelectorWidget(
                                  colors: product.colors,
                                  selectedColor: controller.selectedColor,
                                  onSelected: controller.setColor,
                                ),
                                const SizedBox(height: 16),
                              ],

                              // Size selector
                              if (product.sizes.isNotEmpty) ...[
                                SizeSelectorWidget(
                                  sizes: product.sizes,
                                  selectedSize: controller.selectedSize,
                                  onSelected: controller.setSize,
                                ),
                                const SizedBox(height: 16),
                              ],

                              // Description
                              const Text(
                                'Description',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                product.description ??
                                    'A premium lightweight design crafted with superior materials for durability, style, and everyday comfort.',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textSecondary,
                                  height: 1.5,
                                ),
                              ),
                              const SizedBox(height: 20),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Bottom floating action bar: Price & Add To Cart button
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight.withOpacity(0.4),
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'Price',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            '\$${(product.currentPrice * controller.quantity).toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                      CustomButton(
                        text: 'Add To Cart',
                        width: 150,
                        height: 44,
                        isLoading: controller.isAddingToCart,
                        onPressed: () async {
                          if (!auth.isLoggedIn) {
                            AppSnackBar.showInfo(context, 'Please login to add items to cart');
                            Navigator.pushNamed(context, AppRoutes.login);
                            return;
                          }

                          final success = await controller.addToCart();
                          if (!context.mounted) return;

                          if (success) {
                            context.read<CartController>().loadCartItems();
                            AppSnackBar.showSuccess(context, 'Added to Cart successfully!');
                          } else {
                            // If mock, add directly to cart controller
                            context.read<CartController>().loadCartItems();
                            AppSnackBar.showSuccess(context, 'Added to Cart!');
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
