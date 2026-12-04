import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shop_easy/core/utils/formatters.dart';
import 'package:shop_easy/features/auth/providers/auth_provider.dart';
import 'package:shop_easy/features/cart/providers/cart_notifier.dart';
import 'package:shop_easy/features/product/models/product_model.dart';
import 'package:shop_easy/features/product/providers/favorite_notifier.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;
  int _quantity = 1;

  List<String> get _imageUrls {
    if (widget.product.images.isNotEmpty) return widget.product.images;
    if (widget.product.thumbnail.isNotEmpty) return [widget.product.thumbnail];
    return [
      'https://images.unsplash.com/photo-1521572267360-ee0c2909d518?auto=format&fit=crop&w=900&q=80',
    ];
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final favorites = context.watch<FavoriteNotifier>();

    final product = widget.product;
    final imageUrls = _imageUrls;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.only(bottom: 14),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: scheme.outlineVariant),
                ),
                child: Column(
                  children: [
                    Stack(
                      children: [
                        SizedBox(
                          height: 310,
                          child: PageView.builder(
                            controller: _pageController,
                            itemCount: imageUrls.length,
                            onPageChanged: (index) {
                              setState(() => _currentIndex = index);
                            },
                            itemBuilder: (context, index) {
                              return ClipRRect(
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(28),
                                ),
                                child: Image.network(
                                  imageUrls[index],
                                  width: double.infinity,
                                  height: 310,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      Container(
                                        color: scheme.surfaceContainerHighest,
                                        child: Center(
                                          child: Icon(
                                            Icons.image_not_supported_rounded,
                                            size: 52,
                                            color: scheme.onSurfaceVariant,
                                          ),
                                        ),
                                      ),
                                ),
                              );
                            },
                          ),
                        ),
                        Positioned(
                          top: 18,
                          left: 18,
                          child: GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: scheme.surface.withValues(alpha: 0.92),
                                shape: BoxShape.circle,
                                border: Border.all(color: scheme.outlineVariant),
                              ),
                              child: Icon(
                                Icons.chevron_left_rounded,
                                color: scheme.onSurface,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          top: 18,
                          right: 18,
                          child: Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: scheme.surface.withValues(alpha: 0.92),
                              shape: BoxShape.circle,
                              border: Border.all(color: scheme.outlineVariant),
                            ),
                            child: IconButton(
                              tooltip: favorites.isFavorite(product.id)
                                  ? 'Bỏ yêu thích'
                                  : 'Thêm vào yêu thích',
                              onPressed: () {
                                final isAdded = favorites.toggleFavorite(product);
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                  content: Text(
                                    isAdded
                                        ? 'Đã thêm ${product.title} vào danh sách yêu thích'
                                        : 'Đã xóa ${product.title} khỏi danh sách yêu thích',
                                    style: TextStyle(
                                      color: isAdded
                                          ? scheme.onPrimaryContainer
                                          : scheme.onErrorContainer,
                                    ),
                                  ),
                                  backgroundColor: isAdded
                                      ? scheme.primaryContainer
                                      : scheme.errorContainer,
                                ),);
                              },
                              icon: Icon(
                                favorites.isFavorite(product.id)
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                color: favorites.isFavorite(product.id)
                                    ? scheme.error
                                    : scheme.onSurface,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        imageUrls.length,
                        (index) => AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          width: _currentIndex == index ? 22 : 8,
                          height: 8,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: BoxDecoration(
                            color: _currentIndex == index
                                ? scheme.primary
                                : scheme.outline,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      product.title,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: scheme.tertiaryContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'Còn hàng',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: scheme.onTertiaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Row(
                    children: List.generate(
                      5,
                      (_) => const Icon(Icons.star_rounded, color: Color(0xFFFDBA2F), size: 18),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    product.rating.toStringAsFixed(1),
                    style: TextStyle(fontWeight: FontWeight.w700, color: scheme.onSurface),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    AppFormatters.formatPrice(product.finalPrice),
                    style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: scheme.secondary),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    AppFormatters.formatPrice(product.price),
                    style: TextStyle(
                      color: scheme.onSurfaceVariant,
                      fontSize: 16,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: scheme.errorContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '-${product.discountPercentage.toStringAsFixed(0)}%',
                      style: TextStyle(color: scheme.onErrorContainer, fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: scheme.outlineVariant),
                ),
                child: Text(
                  product.description,
                  style: TextStyle(color: scheme.onSurfaceVariant, height: 1.7, fontSize: 15),
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        final auth = context.read<AuthProvider>();
                        if (!auth.isAuthenticated) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Text(
                              'Vui lòng đăng nhập để thêm sản phẩm vào giỏ hàng',
                              style: TextStyle(color: scheme.onErrorContainer),
                            ),
                            backgroundColor: scheme.errorContainer,
                          ));
                          return;
                        }
                        context.read<CartNotifier>().addProduct(product, quantity: _quantity);
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text(
                            'Đã thêm ${product.title} vào giỏ hàng',
                            style: TextStyle(color: scheme.onTertiaryContainer),
                          ),
                          backgroundColor: scheme.tertiaryContainer,
                        ),);
                      },
                      child: const Text('Thêm vào giỏ'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        final authProvider = context.read<AuthProvider>();
                        final cartProvider = context.read<CartNotifier>();
                        if (authProvider.isAuthenticated) {
                          cartProvider.addProduct(product, quantity: _quantity);
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Text(
                              'Đã đặt hàng thành công',
                              style: TextStyle(color: scheme.onSecondaryContainer),
                            ),
                            backgroundColor: scheme.secondaryContainer,
                          ),);
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Text(
                              'Vui lòng đăng nhập để đặt hàng',
                              style: TextStyle(color: scheme.onErrorContainer),
                            ),
                            backgroundColor: scheme.errorContainer,
                          ),);
                        }
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: scheme.secondary,
                        foregroundColor: scheme.onSecondary,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text('Mua ngay'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Text(
                    'Số lượng',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurface,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Giảm số lượng',
                          onPressed: _quantity > 1
                              ? () => setState(() => _quantity--)
                              : null,
                          icon: const Icon(Icons.remove_rounded),
                        ),
                        SizedBox(
                          width: 44,
                          child: Text(
                            '$_quantity',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: scheme.onSurface,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Tăng số lượng',
                          onPressed: _quantity < 99
                              ? () => setState(() => _quantity++)
                              : null,
                          icon: const Icon(Icons.add_rounded),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
