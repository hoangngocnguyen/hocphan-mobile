import 'package:flutter/material.dart';
import 'package:shop_easy/core/constants/app_colors.dart';
import 'package:shop_easy/core/utils/formatters.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  static const List<_MetricData> _metrics = [
    _MetricData(
      label: 'Đơn hàng',
      value: '2,146',
      change: '+9.4%',
      icon: Icons.shopping_bag_rounded,
      accent: Color(0xFFF59E0B),
    ),
    _MetricData(
      label: 'Doanh thu',
      value: '\$248.5K',
      change: '+11.8%',
      icon: Icons.attach_money_rounded,
      accent: Color(0xFF10B981),
    ),
    _MetricData(
      label: 'Khách hàng',
      value: '12.4K',
      change: '+18.2%',
      icon: Icons.people_alt_rounded,
      accent: Color(0xFF2563EB),
    ),
    _MetricData(
      label: 'Sản phẩm',
      value: '1,280',
      change: '+24.1%',
      icon: Icons.inventory_2_rounded,
      accent: Color(0xFFEC4899),
    ),
  ];

  static const List _recentOrders = [
    {
      'status': 'pending',
      'orderCode': '#DH-2026-0148',
      'productName': 'Laptop Lenovo ThinkBook 14 G6 IRL 21KG00BXVN',
      'imageUrl':
          'https://bizweb.dktcdn.net/thumb/grande/100/329/122/products/laptop-lenovo-thinkbook-14-g6-irl-21kg00bxvn-5.jpg?v=1730690560750',
      'deliveryMessage': 'Đang chờ xác nhận',
      'quantity': 1,
      'total': 899.00,
    },
    {
      'status': 'shipping',
      'orderCode': '#DH-2026-0151',
      'productName': 'Áo khoác gió thể thao trượt nước cao cấp',
      'imageUrl':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRSXioZHMB2KS5qQSorYjEG6AoyXaqeaAMSHRMt4DaYtQ&s=10',
      'deliveryMessage': 'Nhân viên đang giao',
      'quantity': 2,
      'total': 58.00,
    },
    {
      'status': 'completed',
      'orderCode': '#DH-2026-0162',
      'productName': 'Laptop Asus Vivobook 16 X1605VA-MB360W',
      'imageUrl':
          'https://cdn.tgdd.vn/Products/Images/44/309375/asus-vivobook-16-x1605va-i5-mb360w-glr-14-750x500.jpg',
      'deliveryMessage': 'Đã giao thành công',
      'quantity': 1,
      'total': 749.00,
    },
    {
      'status': 'pending',
      'orderCode': '#DH-2026-0109',
      'productName': 'Laptop Lenovo IdeaPad Slim 3 15IAH8',
      'imageUrl':
          'https://cdn.tgdd.vn/Products/Images/44/313333/Slider/vi-vn-lenovo-ideapad-slim-3-15iah8-i5-83er00evn-slider-3.jpg',
      'deliveryMessage': 'Đang chuẩn bị hàng',
      'quantity': 1,
      'total': 629.00,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isWide = MediaQuery.of(context).size.width >= 720;
    final crossAxisCount = isWide ? 4 : 2;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Tổng quan',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20),
        ),
      ),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // 1. Lưới 4 card thông số (dùng mainAxisExtent cố định chiều cao chống overflow)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              sliver: SliverGrid(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  mainAxisExtent: 122,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) => _MetricCard(metric: _metrics[index]),
                  childCount: _metrics.length,
                ),
              ),
            ),

            // 2. Khu vực Đơn hàng gần đây
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                child: Container(
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainer,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: scheme.outlineVariant),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 14, 12, 6),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Đơn hàng gần đây',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                  color: scheme.onSurface,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: () {},
                              child: const Text('Xem tất cả'),
                            ),
                          ],
                        ),
                      ),
                      ..._recentOrders.map((order) {
                        return _RecentOrderCard(order: order);
                      }),
                      const SizedBox(height: 10),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricData {
  final String label;
  final String value;
  final String change;
  final IconData icon;
  final Color accent;

  const _MetricData({
    required this.label,
    required this.value,
    required this.change,
    required this.icon,
    required this.accent,
  });
}

class _MetricCard extends StatelessWidget {
  final _MetricData metric;

  const _MetricCard({required this.metric});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Hàng trên: Icon nhỏ gọn + Badge tăng trưởng
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: metric.accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(metric.icon, color: metric.accent, size: 18),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.successSoft,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  metric.change,
                  style: const TextStyle(
                    color: AppColors.success,
                    fontWeight: FontWeight.w600,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),

          // Hàng dưới: Số liệu thanh thoát + Nhãn
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                metric.value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                metric.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5,
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RecentOrderCard extends StatelessWidget {
  final Map<String, dynamic> order;

  const _RecentOrderCard({required this.order});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final status = order['status'] as String;

    final (statusBg, statusFg, statusText) = switch (status) {
      'pending' => (
        AppColors.secondarySoft,
        AppColors.secondary,
        'Chờ xử lý',
      ),
      'shipping' => (
        AppColors.primaryLight,
        AppColors.primary,
        'Đang giao',
      ),
      'completed' => (
        AppColors.successSoft,
        AppColors.success,
        'Đã giao',
      ),
      _ => (
        scheme.surfaceContainerHighest,
        scheme.onSurfaceVariant,
        'Khác',
      ),
    };

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Tầng 1: Mã đơn hàng + Badge trạng thái
          Row(
            children: [
              Text(
                order['orderCode'] as String,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface,
                  fontSize: 13,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: statusBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  statusText,
                  style: TextStyle(
                    color: statusFg,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Tầng 2: Ảnh sản phẩm + Tên + Số lượng
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(
                  order['imageUrl'] as String,
                  width: 54,
                  height: 54,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: 54,
                    height: 54,
                    color: scheme.surfaceContainerHighest,
                    child: Icon(
                      Icons.image_not_supported_outlined,
                      size: 20,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order['productName'] as String,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                        color: scheme.onSurface,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Số lượng: ${order['quantity']}',
                      style: TextStyle(
                        fontSize: 12,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Divider(height: 1, color: scheme.outlineVariant),
          ),

          // Tầng 3: Trạng thái giao chi tiết + Tổng tiền USD
          Row(
            children: [
              Expanded(
                child: Text(
                  order['deliveryMessage'] as String,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: statusFg,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                AppFormatters.formatPrice((order['total'] as num).toDouble()),
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: scheme.secondary,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}