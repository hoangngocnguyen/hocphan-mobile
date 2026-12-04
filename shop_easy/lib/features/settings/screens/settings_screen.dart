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
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 8,
                  ),
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurface,
                    ),
                  ),
                ),
                Divider(color: scheme.outlineVariant),
                ...options.map((option) {
                  final isSelected = option == currentValue;
                  return ListTile(
                    title: Text(
                      option,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.w400,
                        color: isSelected ? scheme.primary : scheme.onSurface,
                      ),
                    ),
                    trailing: isSelected
                        ? Icon(Icons.check, color: scheme.primary)
                        : null,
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
      applicationIcon: const Icon(
        Icons.shopping_bag,
        color: AppColors.primary,
        size: 40,
      ),
      children: const [
        Text(
          'Ứng dụng mua sắm tiện lợi, nhanh chóng và an toàn cho người dùng.',
        ),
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
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            'Xác nhận đăng xuất',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: scheme.onSurface,
            ),
          ),
          content: Text(
            'Bạn có chắc chắn muốn đăng xuất khỏi tài khoản không?',
            style: TextStyle(fontSize: 14, color: scheme.onSurfaceVariant),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(
                'Hủy',
                style: TextStyle(color: scheme.onSurfaceVariant),
              ),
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
                  MaterialPageRoute(
                    builder: (_) => const MainLayoutScreen(
                      initialIndex: 0,
                      isLoggedIn: false,
                    ),
                  ),
                  (route) => false,
                );
              },
              style: FilledButton.styleFrom(
                backgroundColor: scheme.error,
                foregroundColor: scheme.onError,
              ),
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

    final itemTitleStyle = TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w500,
      color: scheme.onSurface,
    );
    final itemSubtitleStyle = TextStyle(
      fontSize: 12.5,
      color: scheme.onSurfaceVariant,
    );
    final sectionTitleStyle = TextStyle(
      fontSize: 12.5,
      fontWeight: FontWeight.w600,
      color: scheme.onSurfaceVariant,
      letterSpacing: 0.5,
    );

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text(
          'Cài đặt',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 22, 16, 24),
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text('TÀI KHOẢN', style: sectionTitleStyle),
          ),
          Container(
            decoration: BoxDecoration(
              color: scheme.surfaceContainer,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: Column(
              children: [
                SwitchListTile(
                  title: Text('Nhận thông báo', style: itemTitleStyle),
                  subtitle: Text(
                    'Nhận thông báo về đơn hàng và khuyến mãi',
                    style: itemSubtitleStyle,
                  ),
                  value: _isNotificationsEnabled,
                  onChanged: (value) =>
                      setState(() => _isNotificationsEnabled = value),
                ),
                Divider(
                  height: 1,
                  indent: 16,
                  endIndent: 16,
                  color: scheme.outlineVariant,
                ),
                SwitchListTile(
                  title: Text('Chế độ tối', style: itemTitleStyle),
                  subtitle: Text(
                    'Giao diện tối giúp dịu mắt khi dùng ban đêm',
                    style: itemSubtitleStyle,
                  ),
                  value: themeController.isDarkMode,
                  onChanged: themeController.setDarkMode,
                ),
                Divider(
                  height: 1,
                  indent: 16,
                  endIndent: 16,
                  color: scheme.outlineVariant,
                ),
                SwitchListTile(
                  title: Text('Ghi nhớ đăng nhập', style: itemTitleStyle),
                  subtitle: Text(
                    'Giữ phiên đăng nhập của bạn trên thiết bị này',
                    style: itemSubtitleStyle,
                  ),
                  value: authProvider.isRememberLoginEnabled,
                  onChanged: authProvider.setRememberLoginEnabled,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text('ỨNG DỤNG', style: sectionTitleStyle),
          ),
          Container(
            decoration: BoxDecoration(
              color: scheme.surfaceContainer,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: Column(
              children: [
                ListTile(
                  title: Text('Ngôn ngữ', style: itemTitleStyle),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _selectedLanguage,
                        style: TextStyle(
                          color: scheme.onSurfaceVariant,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
                    ],
                  ),
                  onTap: () => _showSelectionBottomSheet(
                    title: 'Chọn ngôn ngữ',
                    options: const ['Tiếng Việt', 'English', '日本語'],
                    currentValue: _selectedLanguage,
                    onSelected: (value) =>
                        setState(() => _selectedLanguage = value),
                  ),
                ),
                Divider(
                  height: 1,
                  indent: 16,
                  endIndent: 16,
                  color: scheme.outlineVariant,
                ),
                ListTile(
                  title: Text('Cỡ chữ', style: itemTitleStyle),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _selectedFontSize,
                        style: TextStyle(
                          color: scheme.onSurfaceVariant,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
                    ],
                  ),
                  onTap: () => _showSelectionBottomSheet(
                    title: 'Chọn cỡ chữ',
                    options: const ['Nhỏ', 'Vừa', 'Lớn'],
                    currentValue: _selectedFontSize,
                    onSelected: (value) =>
                        setState(() => _selectedFontSize = value),
                  ),
                ),
                Divider(
                  height: 1,
                  indent: 16,
                  endIndent: 16,
                  color: scheme.outlineVariant,
                ),
                ListTile(
                  title: Text('Về ứng dụng', style: itemTitleStyle),
                  trailing: Icon(
                    Icons.chevron_right,
                    color: scheme.onSurfaceVariant,
                  ),
                  onTap: _showAboutDialog,
                ),
              ],
            ),
          ),
          if (authProvider.isAuthenticated) ...[
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: TextButton(
                onPressed: _showLogoutDialog,
                style: TextButton.styleFrom(
                  backgroundColor: scheme.error.withValues(alpha: 0.1),
                  foregroundColor: scheme.error,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Đăng xuất',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
