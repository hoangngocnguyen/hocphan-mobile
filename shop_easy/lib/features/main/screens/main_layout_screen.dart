import 'package:flutter/material.dart';
import 'package:shop_easy/features/home/screens/home_screen.dart';
import 'package:shop_easy/features/notifications/screens/notifications_screen.dart';
import 'package:shop_easy/features/profile/screens/profile_screen.dart';

class MainLayoutScreen extends StatefulWidget {
  final int initialIndex;
  final bool isLoggedIn;

  const MainLayoutScreen({
    super.key,
    this.initialIndex = 0,
    this.isLoggedIn = false,
  });

  @override
  State<MainLayoutScreen> createState() => _MainLayoutScreenState();
}

class _MainLayoutScreenState extends State<MainLayoutScreen> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final pages = [
      HomeScreen(isLoggedIn: widget.isLoggedIn),
      const NotificationsScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        // giữ toàn bộ danh sách màn hình trong bộ nhớ, chỉ hiển thị màn hình theo index hiện tại -> chuyển tab không reload
        index: _selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLowest,
          border: Border(top: BorderSide(color: scheme.outlineVariant)),
        ),
        child: SafeArea(
          top: false,
          child: NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: (index) {
              setState(() => _selectedIndex = index);
            },
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home_rounded),
                label: 'Trang chủ',
              ),
              NavigationDestination(
                icon: Icon(Icons.notifications_none_rounded),
                selectedIcon: Icon(Icons.notifications_rounded),
                label: 'Thông báo',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline_rounded),
                selectedIcon: Icon(Icons.person_rounded),
                label: 'Tôi',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
