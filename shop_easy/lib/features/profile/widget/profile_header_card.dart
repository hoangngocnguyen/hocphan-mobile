import 'package:flutter/material.dart';

import 'quick_stat.dart';

class ProfileHeaderCard extends StatelessWidget {
  final String userName;
  final String email;
  final String avatarUrl;
  final bool isLoggedIn;
  final VoidCallback onLogin;

  const ProfileHeaderCard({
    super.key,
    required this.userName,
    required this.email,
    required this.avatarUrl,
    required this.isLoggedIn,
    required this.onLogin,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        children: [
          const SizedBox(height: 8),
          CircleAvatar(
            radius: 54,
            backgroundColor: scheme.primaryContainer,
            child: !isLoggedIn
                ? Icon(Icons.person_outline_rounded, size: 58, color: scheme.onPrimaryContainer)
                : ClipOval(
                    child: avatarUrl.isNotEmpty
                        ? Image.network(
                            avatarUrl,
                            width: 106,
                            height: 106,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                Icon(Icons.person_rounded, size: 52, color: scheme.onPrimaryContainer),
                          )
                        : Icon(Icons.person_rounded, size: 52, color: scheme.onPrimaryContainer),
                  ),
          ),
          const SizedBox(height: 16),
          Text(
            isLoggedIn ? userName : 'Khách hàng',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            isLoggedIn ? email : 'Vui lòng đăng nhập để trải nghiệm đầy đủ',
            textAlign: TextAlign.center,
            style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 15),
          ),
          if (isLoggedIn) ...[
            const SizedBox(height: 18),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                QuickStat(label: 'Bài viết', value: '12'),
                QuickStat(label: 'Người theo dõi', value: '1.2K'),
                QuickStat(label: 'Đang theo dõi', value: '428'),
              ],
            ),
          ],
          const SizedBox(height: 18),
          if (!isLoggedIn)
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: onLogin,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Đăng nhập', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ),
        ],
      ),
    );
  }
}
