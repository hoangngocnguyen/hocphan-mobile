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
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        children: [
          // Avatar gọn gàng hơn (84x84)
          Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: CircleAvatar(
              radius: 40,
              backgroundColor: scheme.primaryContainer,
              child: !isLoggedIn
                  ? Icon(
                      Icons.person_outline_rounded,
                      size: 40,
                      color: scheme.onPrimaryContainer,
                    )
                  : ClipOval(
                      child: avatarUrl.isNotEmpty
                          ? Image.network(
                              avatarUrl,
                              width: 80,
                              height: 80,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  Icon(
                                    Icons.person_rounded,
                                    size: 40,
                                    color: scheme.onPrimaryContainer,
                                  ),
                            )
                          : Icon(
                              Icons.person_rounded,
                              size: 40,
                              color: scheme.onPrimaryContainer,
                            ),
                    ),
            ),
          ),
          const SizedBox(height: 12),

          // Tên người dùng: 20px w700 thanh thoát
          Text(
            isLoggedIn ? userName : 'Khách hàng',
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(height: 4),

          // Email / lời nhắc
          Text(
            isLoggedIn ? email : 'Vui lòng đăng nhập để trải nghiệm đầy đủ',
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: scheme.onSurfaceVariant,
              fontSize: 13.5,
            ),
          ),

          // Hàng chỉ số có khung nền nhẹ và vách ngăn dọc
          if (isLoggedIn) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
              decoration: BoxDecoration(
                color: scheme.surfaceContainer,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: scheme.outlineVariant),
              ),
              child: IntrinsicHeight(
                child: Row(
                  children: [
                    const Expanded(
                      child: QuickStat(label: 'Bài viết', value: '12'),
                    ),
                    VerticalDivider(
                      width: 1,
                      thickness: 1,
                      color: scheme.outlineVariant,
                    ),
                    const Expanded(
                      child: QuickStat(label: 'Người theo dõi', value: '1.2K'),
                    ),
                    VerticalDivider(
                      width: 1,
                      thickness: 1,
                      color: scheme.outlineVariant,
                    ),
                    const Expanded(
                      child: QuickStat(label: 'Đang theo dõi', value: '428'),
                    ),
                  ],
                ),
              ),
            ),
          ],

          // Nút đăng nhập (chỉ hiện khi chưa đăng nhập, không để khoảng trống thừa khi đã login)
          if (!isLoggedIn) ...[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: onLogin,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Đăng nhập',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}