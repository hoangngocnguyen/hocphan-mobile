import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shop_easy/core/constants/app_colors.dart';
import 'package:shop_easy/features/admin/screens/admin_dashboard_screen.dart';
import 'package:shop_easy/features/auth/providers/auth_provider.dart';
import 'package:shop_easy/features/auth/screens/login_screen.dart';
import 'package:shop_easy/features/cart/screens/cart_screen.dart';
import 'package:shop_easy/features/order/screens/order_screen.dart';
import 'package:shop_easy/features/profile/widget/profile_header_card.dart';
import 'package:shop_easy/features/profile/widget/profile_menu_item.dart';
import 'package:shop_easy/features/settings/screens/settings_screen.dart';

class ProfileScreen extends StatelessWidget {
  final bool isLoggedIn;
  final bool isAdmin;

  const ProfileScreen({
    super.key,
    this.isLoggedIn = false,
    this.isAdmin = true,
  });

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final loggedIn = user != null || isLoggedIn;
    final userName = user != null
        ? user.fullName
        : (loggedIn ? 'Hoàng Nguyễn' : 'Khách hàng');
    final email = user != null
        ? user.email
        : (loggedIn
            ? 'hoang.nguyen@gmail.com'
            : 'Vui lòng đăng nhập để trải nghiệm đầy đủ');
    final avatarUrl = user != null && user.image.isNotEmpty
        ? user.image
        : (loggedIn
            ? 'https://res.cloudinary.com/dojey70x3/image/upload/v1794666881/Avatar_vptggz.jpg'
            : 'https://i.pinimg.com/736x/bc/43/98/bc439871417621836a0eeea768d60944.jpg');

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FB),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        foregroundColor: AppColors.textPrimary,
        title: const Text(
          'Hồ sơ cá nhân',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 24),
        ),
        actions: [
          if (loggedIn)
            IconButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const CartScreen()),
                );
              },
              icon: const Icon(Icons.shopping_bag_outlined),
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
                userName: userName,
                email: email,
                avatarUrl: avatarUrl,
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
              ProfileMenuItem(
                icon: Icons.local_shipping_rounded,
                title: 'Đơn hàng',
                subtitle: '03 đơn đang xử lý',
                accent: const Color(0xFF3B82F6),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const OrderScreen()),
                  );
                },
              ),
              if (user != null && user.isAdmin)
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
                subtitle: 'Số 28, Tòa nhà...',
                accent: const Color(0xFFF59E0B),
                onTap: () {},
              ),

              ProfileMenuItem(
                icon: Icons.payment_rounded,
                title: 'Phương thức thanh toán',
                subtitle: 'Mastercard •••• 8451',
                accent: const Color(0xFF10B981),
                onTap: () {},
              ),

              ProfileMenuItem(
                icon: Icons.favorite_rounded,
                title: 'Sản phẩm yêu thích',
                subtitle: '12 sản phẩm',
                accent: const Color(0xFFEC4899),
                onTap: () {},
              ),
              if (loggedIn) ...[
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: () {
                    context.read<AuthProvider>().logout();
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const LoginScreen(),
                      ),
                      (route) => false,
                    );
                  },
                  icon: const Icon(Icons.logout_rounded, color: AppColors.error),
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
}
