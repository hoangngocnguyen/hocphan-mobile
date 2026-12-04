import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shop_easy/core/constants/app_colors.dart';
import 'package:shop_easy/features/admin/screens/admin_dashboard_screen.dart';
import 'package:shop_easy/features/auth/models/user_model.dart';
import 'package:shop_easy/features/auth/providers/auth_provider.dart';
import 'package:shop_easy/features/auth/screens/login_screen.dart';
import 'package:shop_easy/features/cart/providers/cart_notifier.dart';
import 'package:shop_easy/features/cart/screens/cart_screen.dart';
import 'package:shop_easy/features/order/screens/order_screen.dart';
import 'package:shop_easy/features/product/providers/favorite_notifier.dart';
import 'package:shop_easy/features/product/screens/favorite_products_screen.dart';
import 'package:shop_easy/features/profile/widget/profile_header_card.dart';
import 'package:shop_easy/features/profile/widget/profile_menu_item.dart';
import 'package:shop_easy/features/settings/screens/settings_screen.dart';
import 'package:shop_easy/features/weather/screens/weather_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final user = context.watch<AuthProvider>().user;
    final cart = context.watch<CartNotifier>();
    final favorites = context.watch<FavoriteNotifier>();
    final loggedIn = user != null;

    if (loggedIn) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.read<CartNotifier>().loadCart(user.id);
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Hồ sơ cá nhân',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 24),
        ),
        actions: [
          if (loggedIn)
            Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                IconButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const CartScreen()),
                    );
                  },
                  icon: const Icon(Icons.shopping_bag_outlined),
                ),
                if (cart.itemCount > 0)
                  Positioned(
                    right: 4,
                    top: 4,
                    child: Container(
                      constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: scheme.error,
                        shape: BoxShape.circle,
                        border: Border.all(color: scheme.surface, width: 1),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '${cart.itemCount}',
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
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ProfileHeaderCard(
                userName: user?.fullName ?? 'Khách hàng',
                email: user?.email ?? '',
                avatarUrl: user?.image ?? '',
                isLoggedIn: loggedIn,
                onLogin: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const LoginScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 18),
              if (loggedIn) ...[
                ProfileMenuItem(
                  icon: Icons.local_shipping_rounded,
                  title: 'Đơn hàng',
                  subtitle: '03 đơn đang xử lý',
                  accent: const Color(0xFF3B82F6),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const OrderScreen(),
                      ),
                    );
                  },
                ),
                if (user.isAdmin)
                  ProfileMenuItem(
                    icon: Icons.dashboard_customize_rounded,
                    title: 'Dashboard Admin',
                    subtitle: 'Xem tổng quan kinh doanh',
                    accent: const Color(0xFF22C55E),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AdminDashboardScreen(),
                        ),
                      );
                    },
                  ),
                ProfileMenuItem(
                  icon: Icons.location_on_outlined,
                  title: 'Địa chỉ giao hàng',
                  subtitle:
                      user.address?.shortAddress ?? 'Chưa cập nhật địa chỉ',
                  accent: const Color(0xFFF59E0B),
                  onTap: () => _showAddressSheet(context, user.address),
                ),
                ProfileMenuItem(
                  icon: Icons.payment_rounded,
                  title: 'Phương thức thanh toán',
                  subtitle:
                      user.bank?.maskedCard ??
                      'Chưa cập nhật phương thức thanh toán',
                  accent: const Color(0xFF10B981),
                  onTap: () => _showBankSheet(context, user.bank),
                ),
                ProfileMenuItem(
                  icon: Icons.favorite_rounded,
                  title: 'Sản phẩm yêu thích',
                  subtitle: '${favorites.count} sản phẩm',
                  accent: const Color(0xFFEC4899),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const FavoriteProductsScreen(),
                      ),
                    );
                  },
                ),
                ProfileMenuItem(
                  icon: Icons.wb_sunny_outlined,
                  title: 'Khác',
                  subtitle: 'Thời tiết',
                  accent: const Color(0xFFF59E0B),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const WeatherScreen()),
                    );
                  },
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: () async {
                    final auth = context.read<AuthProvider>();
                    final cart = context.read<CartNotifier>();
                    final favorites = context.read<FavoriteNotifier>();
                    await auth.logout();
                    cart.clear();
                    favorites.clear();
                    if (!context.mounted) return;
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const LoginScreen(),
                      ),
                      (route) => false,
                    );
                  },
                  icon: const Icon(
                    Icons.logout_rounded,
                    color: AppColors.error,
                  ),
                  label: const Text(
                    'Đăng xuất',
                    style: TextStyle(
                      color: AppColors.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    side: const BorderSide(color: AppColors.error),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _showAddressSheet(BuildContext context, UserAddress? address) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        if (address == null || address.isEmpty) {
          return _buildSheet(
            sheetContext,
            title: 'Địa chỉ giao hàng',
            icon: Icons.location_on_outlined,
            accent: const Color(0xFFF59E0B),
            rows: const {'Trạng thái': 'Chưa có địa chỉ'},
          );
        }

        return _buildSheet(
          sheetContext,
          title: 'Địa chỉ giao hàng',
          icon: Icons.location_on_outlined,
          accent: const Color(0xFFF59E0B),
          rows: {
            'Địa chỉ': address.address.isNotEmpty
                ? address.address
                : 'Chưa cập nhật',
            'Thành phố': address.city.isNotEmpty
                ? address.city
                : 'Chưa cập nhật',
            'Bang': address.state.isNotEmpty ? address.state : 'Chưa cập nhật',
            'Mã bưu điện': address.postalCode.isNotEmpty
                ? address.postalCode
                : 'Chưa cập nhật',
            'Quốc gia': address.country.isNotEmpty
                ? address.country
                : 'Chưa cập nhật',
          },
        );
      },
    );
  }

  void _showBankSheet(BuildContext context, UserBank? bank) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        if (bank == null || bank.isEmpty) {
          return _buildSheet(
            sheetContext,
            title: 'Phương thức thanh toán',
            icon: Icons.payment_rounded,
            accent: const Color(0xFF10B981),
            rows: const {'Trạng thái': 'Chưa có phương thức thanh toán'},
          );
        }

        final digits = bank.cardNumber.replaceAll(RegExp(r'\D'), '');
        final lastFour = digits.length >= 4
            ? digits.substring(digits.length - 4)
            : (digits.isEmpty ? '----' : digits);

        var isCardNumberVisible = false;
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            final cardNumber = isCardNumberVisible
                ? (digits.isEmpty
                      ? 'Chưa cập nhật'
                      : RegExp(r'.{1,4}')
                            .allMatches(digits)
                            .map((match) => match.group(0))
                            .join(' '))
                : '•••• •••• •••• $lastFour';

            return _buildSheet(
              sheetContext,
              title: 'Phương thức thanh toán',
              icon: Icons.payment_rounded,
              accent: const Color(0xFF10B981),
              rows: {
                'Loại thẻ': bank.cardType.isNotEmpty
                    ? bank.cardType
                    : 'Chưa cập nhật',
                'Số thẻ': cardNumber,
                'Ngày hết hạn': bank.cardExpire.isNotEmpty
                    ? bank.cardExpire
                    : 'Chưa cập nhật',
                'Loại tiền tệ': bank.currency.isNotEmpty
                    ? bank.currency
                    : 'Chưa cập nhật',
              },
              trailingWidgets: {
                'Số thẻ': IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: isCardNumberVisible ? 'Ẩn số thẻ' : 'Hiện số thẻ',
                  onPressed: () {
                    setSheetState(() {
                      isCardNumberVisible = !isCardNumberVisible;
                    });
                  },
                  icon: Icon(
                    isCardNumberVisible
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: AppColors.primary,
                  ),
                ),
              },
            );
          },
        );
      },
    );
  }

  Widget _buildSheet(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color accent,
    required Map<String, String> rows,
    Map<String, Widget>? trailingWidgets,
  }) {
    final scheme = Theme.of(context).colorScheme;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: scheme.outlineVariant,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: accent),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: scheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...rows.entries.map(
              (entry) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 112,
                      child: Text(
                        entry.key,
                        style: TextStyle(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        entry.value,
                        style: TextStyle(
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (trailingWidgets != null && trailingWidgets[entry.key] != null)
                      trailingWidgets[entry.key]!,
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
