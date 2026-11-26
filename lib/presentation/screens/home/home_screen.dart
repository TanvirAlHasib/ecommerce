import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../app/app_routes.dart';
import '../../../app/constants/app_colors.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../state_holders/auth_controller.dart';
import '../../state_holders/home_controller.dart';
import '../../state_holders/main_nav_controller.dart';
import '../../state_holders/wishlist_controller.dart';
import '../../widgets/app_logo_widget.dart';
import '../../widgets/banner_carousel_widget.dart';
import '../../widgets/loading_indicator.dart';
import '../../widgets/product_card_widget.dart';
import '../../widgets/section_header_widget.dart';
import 'widgets/category_item_widget.dart';

/// Main Home screen displaying search, sliders, categories, and curated product sections.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HomeController>().loadHomeData();
      context.read<WishlistController>().loadWishlist();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showProfileMenu() {
    final auth = context.read<AuthController>();
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: AppColors.primaryLight,
                      child: const Icon(Icons.person, color: AppColors.primary),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            auth.isLoggedIn ? (auth.user?.fullName ?? 'Valued Customer') : 'Guest User',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          Text(
                            auth.isLoggedIn ? (auth.user?.email ?? '') : 'Log in to sync your cart & orders',
                            style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Divider(height: 28),
                if (auth.isLoggedIn) ...[
                  ListTile(
                    leading: const Icon(Icons.edit_outlined, color: AppColors.primary),
                    title: const Text('Edit Profile'),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(context, AppRoutes.completeProfile);
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.logout, color: AppColors.error),
                    title: const Text('Log Out'),
                    onTap: () async {
                      Navigator.pop(context);
                      await auth.logout();
                      if (context.mounted) {
                        AppSnackBar.showInfo(context, 'Logged out successfully');
                      }
                    },
                  ),
                ] else ...[
                  ListTile(
                    leading: const Icon(Icons.login, color: AppColors.primary),
                    title: const Text('Log In / Sign Up'),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(context, AppRoutes.login);
                    },
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final home = context.watch<HomeController>();
    final wishlist = context.watch<WishlistController>();
    final nav = context.read<MainNavController>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        titleSpacing: 16,
        title: const Row(
          children: [
            AppLogoWidget(
              width: 32,
              height: 32,
              showText: false,
            ),
            SizedBox(width: 6),
            Text(
              'CraftyBay',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ],
        ),
        actions: [
          _buildCircleAction(
            icon: Icons.person_outline,
            onTap: _showProfileMenu,
          ),
          _buildCircleAction(
            icon: Icons.phone_outlined,
            onTap: () {
              AppSnackBar.showInfo(context, 'Customer Support: 01754658781');
            },
          ),
          _buildCircleAction(
            icon: Icons.notifications_none_outlined,
            onTap: () {
              AppSnackBar.showInfo(context, 'No new notifications');
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: home.isLoading
          ? const LoadingIndicator()
          : RefreshIndicator(
              onRefresh: () => home.loadHomeData(),
              color: AppColors.primary,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Search Bar
                    TextFormField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Search',
                        hintStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
                        prefixIcon: const Icon(Icons.search, color: AppColors.textSecondary),
                        filled: true,
                        fillColor: AppColors.divider,
                        contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Sliders Banner Carousel
                    BannerCarouselWidget(
                      sliders: home.sliders,
                      onBannerTap: (slider) {
                        nav.selectCategories();
                      },
                    ),
                    const SizedBox(height: 20),

                    // All Categories Section
                    SectionHeaderWidget(
                      title: 'All Categories',
                      onSeeAllTap: () => nav.selectCategories(),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 90,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: home.categories.length,
                        separatorBuilder: (context, index) => const SizedBox(width: 14),
                        itemBuilder: (context, index) {
                          final category = home.categories[index];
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
                    const SizedBox(height: 20),

                    // Popular Products Section
                    SectionHeaderWidget(
                      title: 'Popular',
                      onSeeAllTap: () => nav.selectCategories(),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 175,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: home.popularProducts.length,
                        separatorBuilder: (context, index) => const SizedBox(width: 12),
                        itemBuilder: (context, index) {
                          final product = home.popularProducts[index];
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
                    ),
                    const SizedBox(height: 20),

                    // Special Products Section
                    SectionHeaderWidget(
                      title: 'Special',
                      onSeeAllTap: () => nav.selectCategories(),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 175,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: home.specialProducts.length,
                        separatorBuilder: (context, index) => const SizedBox(width: 12),
                        itemBuilder: (context, index) {
                          final product = home.specialProducts[index];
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
                    ),
                    const SizedBox(height: 20),

                    // New Products Section
                    SectionHeaderWidget(
                      title: 'New',
                      onSeeAllTap: () => nav.selectCategories(),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 175,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: home.newProducts.length,
                        separatorBuilder: (context, index) => const SizedBox(width: 12),
                        itemBuilder: (context, index) {
                          final product = home.newProducts[index];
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
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildCircleAction({required IconData icon, required VoidCallback onTap}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: const BoxDecoration(
        color: AppColors.divider,
        shape: BoxShape.circle,
      ),
      child: IconButton(
        icon: Icon(icon, color: AppColors.textPrimary, size: 20),
        onPressed: onTap,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
      ),
    );
  }
}
