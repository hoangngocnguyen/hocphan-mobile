import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shop_easy/features/auth/providers/auth_provider.dart';
import 'package:shop_easy/features/cart/providers/cart_notifier.dart';
import 'package:shop_easy/features/product/providers/favorite_notifier.dart';
import 'package:shop_easy/features/product/screens/product_detail_screen.dart';
import 'package:shop_easy/features/product/widgets/product_cart.dart';

class FavoriteProductsScreen extends StatelessWidget {
  const FavoriteProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final favorites = context.watch<FavoriteNotifier>();

    return Scaffold(
      appBar: AppBar(title: const Text('Sản phẩm yêu thích')),
      body: favorites.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 104,
                      height: 104,
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.favorite_border_rounded,
                        size: 48,
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Chưa có sản phẩm yêu thích',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Hãy lưu những sản phẩm bạn quan tâm để xem lại sau.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.73,
              ),
              itemCount: favorites.count,
              itemBuilder: (context, index) {
                final product = favorites.favorites[index];

                return ProductCart(
                  product: product,
                  isFavorite: true,
                  addToCart: () {
                    final auth = context.read<AuthProvider>();
                    if (!auth.isAuthenticated) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: const Text('Vui lòng đăng nhập để thêm sản phẩm vào giỏ hàng'),
                        backgroundColor: scheme.errorContainer,
                      ));
                      return;
                    }

                    context.read<CartNotifier>().addProduct(product);
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text(
                        'Đã thêm ${product.title} vào giỏ hàng',
                        style: TextStyle(color: scheme.onTertiaryContainer),
                      ),
                      backgroundColor: scheme.tertiaryContainer,
                    ));
                  },
                  onFavoritePressed: () {
                    favorites.removeFavorite(product.id);
                  },
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ProductDetailScreen(product: product),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
