import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shop_easy/core/constants/app_colors.dart';
import 'package:shop_easy/core/theme/theme_controller.dart';
import 'package:shop_easy/features/cart/providers/cart_notifier.dart';
import 'package:shop_easy/features/product/providers/favorite_notifier.dart';
import 'package:shop_easy/features/main/screens/main_layout_screen.dart';
import 'package:shop_easy/features/auth/providers/auth_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isNotificationsEnabled = true;

  String _selectedLanguage = 'Tiếng Việt';
  String _selectedFontSize = 'Vừa';

  void _showSelectionBottomSheet({
    required String title,
    required List<String> options,
    required String currentValue,
    required ValueChanged<String> onSelected,
  }) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        final scheme = Theme.of(context).colorScheme;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: Text(
                    title,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: scheme.onSurface),
                  ),
                ),
                Divider(color: scheme.outlineVariant),
                ...options.map((option) {
                  final isSelected = option == currentValue;
                  return ListTile(
                    title: Text(
                      option,
                      style: TextStyle(
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        color: isSelected ? scheme.primary : scheme.onSurface,
                      ),
                    ),
                    trailing: isSelected ? Icon(Icons.check, color: scheme.primary) : null,
                    onTap: () {
                      onSelected(option);
                      Navigator.pop(context);
                    },
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showAboutDialog() {
    showAboutDialog(
      context: context,
      applicationName: 'ShopEasy',
      applicationVersion: '1.0.0',
      applicationIcon: const Icon(Icons.shopping_bag, color: AppColors.primary, size: 40),
      children: const [
        Text('Ứng dụng mua sắm tiện lợi, nhanh chóng và an toàn cho người dùng.'),
      ],
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        final scheme = Theme.of(context).colorScheme;
        return AlertDialog(
          backgroundColor: scheme.surfaceContainerHigh,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text('Xác nhận đăng xuất', style: TextStyle(color: scheme.onSurface)),
          content: Text('Bạn có chắc chắn muốn đăng xuất khỏi tài khoản không?', style: TextStyle(color: scheme.onSurfaceVariant)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text('Hủy', style: TextStyle(color: scheme.onSurfaceVariant)),
            ),
            FilledButton(
              onPressed: () async {
                final auth = context.read<AuthProvider>();
                final cart = context.read<CartNotifier>();
                final favorites = context.read<FavoriteNotifier>();
                await auth.logout();
                cart.clear();
                favorites.clear();
                if (!context.mounted) return;
                Navigator.pop(context, true);
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const MainLayoutScreen(initialIndex: 0, isLoggedIn: false)),
                  (route) => false,
                );
              },
              style: FilledButton.styleFrom(backgroundColor: scheme.error, foregroundColor: scheme.onError),
              child: const Text('Đăng xuất'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final themeController = context.watch<ThemeController>();
    final authProvider = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text(
          'Cài đặt',
          style: TextStyle(fontWeight: FontWeight.w500, fontSize: 20),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 12, bottom: 8),
            child: Text(
              'TÀI KHOẢN',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: scheme.onSurfaceVariant, letterSpacing: 0.8),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: scheme.surfaceContainer,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: Column(
              children: [
                SwitchListTile(
                  title: Text('Nhận thông báo', style: TextStyle(fontSize: 15, color: scheme.onSurface)),
                  subtitle: Text('Nhận thông báo về đơn hàng và khuyến mãi', style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant)),
                  value: _isNotificationsEnabled,
                  onChanged: (value) => setState(() => _isNotificationsEnabled = value),
                ),
                Divider(height: 1, indent: 16, endIndent: 16, color: scheme.outlineVariant),
                SwitchListTile(
                  title: Text('Chế độ tối', style: TextStyle(fontSize: 15, color: scheme.onSurface)),
                  subtitle: Text('Giao diện tối giúp dịu mắt khi dùng ban đêm', style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant)),
                  value: themeController.isDarkMode,
                  onChanged: themeController.setDarkMode,
                ),
                Divider(height: 1, indent: 16, endIndent: 16, color: scheme.outlineVariant),
                SwitchListTile(
                  title: Text('Ghi nhớ đăng nhập', style: TextStyle(fontSize: 15, color: scheme.onSurface)),
                  subtitle: Text('Giữ phiên đăng nhập của bạn trên thiết bị này', style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant)),
                  value: authProvider.isRememberLoginEnabled,
                  onChanged: authProvider.setRememberLoginEnabled,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.only(left: 12, bottom: 8),
            child: Text(
              'ỨNG DỤNG',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: scheme.onSurfaceVariant, letterSpacing: 0.8),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: scheme.surfaceContainer,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: Column(
              children: [
                ListTile(
                  title: Text('Ngôn ngữ', style: TextStyle(fontSize: 15, color: scheme.onSurface)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_selectedLanguage, style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 14)),
                      const SizedBox(width: 4),
                      Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
                    ],
                  ),
                  onTap: () => _showSelectionBottomSheet(title: 'Chọn ngôn ngữ', options: const ['Tiếng Việt', 'English', '日本語'], currentValue: _selectedLanguage, onSelected: (value) => setState(() => _selectedLanguage = value)),
                ),
                Divider(height: 1, indent: 16, endIndent: 16, color: scheme.outlineVariant),
                ListTile(
                  title: Text('Cỡ chữ', style: TextStyle(fontSize: 15, color: scheme.onSurface)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_selectedFontSize, style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 14)),
                      const SizedBox(width: 4),
                      Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
                    ],
                  ),
                  onTap: () => _showSelectionBottomSheet(title: 'Chọn cỡ chữ', options: const ['Nhỏ', 'Vừa', 'Lớn'], currentValue: _selectedFontSize, onSelected: (value) => setState(() => _selectedFontSize = value)),
                ),
                Divider(height: 1, indent: 16, endIndent: 16, color: scheme.outlineVariant),
                ListTile(
                  title: Text('Về ứng dụng', style: TextStyle(fontSize: 15, color: scheme.onSurface)),
                  trailing: Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
                  onTap: _showAboutDialog,
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          OutlinedButton(
            onPressed: _showLogoutDialog,
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: scheme.error, width: 1.5),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              foregroundColor: scheme.error,
              backgroundColor: scheme.surfaceContainer,
            ),
            child: const Text('Đăng xuất', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}