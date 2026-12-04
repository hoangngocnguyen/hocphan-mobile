import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shop_easy/core/constants/app_colors.dart';
import 'package:shop_easy/features/auth/providers/auth_provider.dart';
import 'package:shop_easy/features/auth/screens/login_screen.dart';
import 'package:shop_easy/features/auth/screens/register_screen.dart';
import 'package:shop_easy/features/cart/providers/cart_notifier.dart';
import 'package:shop_easy/features/cart/screens/cart_screen.dart';
import 'package:shop_easy/features/chat/screens/chat_screen.dart';
import 'package:shop_easy/features/product/models/product_model.dart';
import 'package:shop_easy/features/product/providers/product_provider.dart';
import 'package:shop_easy/features/product/providers/favorite_notifier.dart';
import 'package:shop_easy/features/product/screens/product_detail_screen.dart';
import 'package:shop_easy/features/product/widgets/product_cart.dart';
import 'package:shop_easy/core/widgets/app_snackbar.dart';

class HomeScreen extends StatefulWidget {
  final bool isLoggedIn;

  const HomeScreen({super.key, this.isLoggedIn = false});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<ProductProvider>();
      provider.fetchProducts();
      provider.fetchCategories();
      final auth = context.read<AuthProvider>();
      if (auth.isAuthenticated) {
        context.read<CartNotifier>().loadCart(auth.user!.id);
      }
    });

    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      context.read<ProductProvider>().loadMore();
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  String _categoryLabel(String slug) {
    if (slug.isEmpty) return '';
    return slug
        .replaceAll('-', ' ')
        .split(' ')
        .where((word) => word.isNotEmpty)
        .map((word) => '${word[0].toUpperCase()}${word.substring(1)}')
        .join(' ');
  }

  Future<void> _selectCategory(ProductProvider provider, String? slug) async {
    _searchController.clear();
    await provider.selectCategory(slug);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final productProvider = context.watch<ProductProvider>();
    final authProvider = context.watch<AuthProvider>();
    final cartNotifier = context.watch<CartNotifier>();
    final isAuthenticated = authProvider.isAuthenticated;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: scheme.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: scheme.outlineVariant, width: 1.5),
              ),
              child: Icon(
                Icons.storefront_outlined,
                color: AppColors.primary,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            RichText(
              text: TextSpan(
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                  color: scheme.onSurface,
                ),
                children: [
                  const TextSpan(text: 'Shop'),
                  TextSpan(
                    text: 'Easy',
                    style: TextStyle(color: AppColors.primary),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: isAuthenticated
            ? [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    IconButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const CartScreen()),
                        );
                      },
                      icon: const Icon(Icons.shopping_bag_outlined, size: 28),
                    ),
                    Positioned(
                      right: 4,
                      top: 8,
                      child: Container(
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          color: scheme.error,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '${cartNotifier.itemCount}',
                          style: TextStyle(
                            color: scheme.onError,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ChatScreen()),
                    );
                  },
                  icon: const Icon(Icons.chat_bubble_outline_rounded, size: 26),
                ),
              ]
            : [
                TextButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                    );
                  },
                  label: const Text('Đăng nhập'),
                  icon: const Icon(Icons.login_rounded),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 8,
                    horizontal: 8,
                  ),
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const RegisterScreen(),
                        ),
                      );
                    },
                    child: const Text(
                      'Đăng ký',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            color: scheme.surface,
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: (value) =>
                  context.read<ProductProvider>().search(value),
              decoration: InputDecoration(
                hintText: 'Tìm sản phẩm...',
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                          context.read<ProductProvider>().fetchProducts();
                        },
                        icon: const Icon(Icons.close_rounded),
                      ),
              ),
              onChanged: (value) {
                setState(() {});
                context.read<ProductProvider>().search(value);
              },
            ),
          ),
          _buildCategoryChips(productProvider),
          const SizedBox(height: 8),
          Expanded(
            child: _buildBody(productProvider, productProvider.products),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChips(ProductProvider provider) {
    final scheme = Theme.of(context).colorScheme;
    final isAllSelected =
        provider.selectedCategory == null && provider.searchKeyword.isEmpty;

    return Container(
      width: double.infinity,
      color: scheme.surface,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _buildCategoryChip(
              label: 'Tất cả',
              selected: isAllSelected,
              onTap: () => _selectCategory(provider, null),
            ),
            const SizedBox(width: 8),
            ...provider.categories.map((slug) {
              final selected = provider.selectedCategory == slug;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: _buildCategoryChip(
                  label: _categoryLabel(slug),
                  selected: selected,
                  onTap: () => _selectCategory(provider, slug),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final scheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected
              ? scheme.primaryContainer
              : scheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? scheme.primaryContainer : scheme.outlineVariant,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? scheme.onPrimaryContainer : scheme.onSurface,
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildBody(ProductProvider provider, List<Product> products) {
    final scheme = Theme.of(context).colorScheme;
    final favorites = context.watch<FavoriteNotifier>();

    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.error != null && provider.products.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 48, color: scheme.onSurfaceVariant),
            const SizedBox(height: 12),
            Text(
              provider.error!,
              style: TextStyle(color: scheme.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => provider.refresh(),
              child: const Text('Thử lại'),
            ),
          ],
        ),
      );
    }

    if (products.isEmpty) {
      return Center(
        child: Text(
          'Không tìm thấy sản phẩm phù hợp',
          style: TextStyle(color: scheme.onSurfaceVariant),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => provider.refresh(),
      child: GridView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.73,
        ),
        itemCount: products.length + (provider.isLoadingMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= products.length) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(),
              ),
            );
          }

          final product = products[index];
          final isFavorite = favorites.isFavorite(product.id);
          return ProductCart(
            product: product,
            isFavorite: isFavorite,
            addToCart: () {
              final auth = context.read<AuthProvider>();
              if (!auth.isAuthenticated) {
                AppSnackBar.error(
                  context,
                  'Vui lòng đăng nhập để thêm sản phẩm vào giỏ hàng',
                );
                return;
              }

              context.read<CartNotifier>().addProduct(product);
              AppSnackBar.success(
                context,
                'Đã thêm ${product.title} vào giỏ hàng',
              );
            },
            onFavoritePressed: () {
              final isAdded = context.read<FavoriteNotifier>().toggleFavorite(
                product,
              );
              if (isAdded) {
                AppSnackBar.success(
                  context,
                  'Đã thêm ${product.title} vào danh sách yêu thích',
                );
              } else {
                AppSnackBar.error(
                  context,
                  'Đã xóa ${product.title} khỏi danh sách yêu thích',
                );
              }
            },
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ProductDetailScreen(product: product),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
