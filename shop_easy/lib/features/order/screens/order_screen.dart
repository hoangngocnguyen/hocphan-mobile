import 'package:flutter/material.dart';
import 'package:shop_easy/features/order/widgets/order_card.dart';

class OrderScreen extends StatefulWidget {
  const OrderScreen({super.key});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  final List<_OrderTabData> _tabs = const [
    _OrderTabData(label: 'Chờ xử lý', status: 'pending'),
    _OrderTabData(label: 'Đang giao', status: 'shipping'),
    _OrderTabData(label: 'Đã giao', status: 'completed'),
  ];

  static const List _orders = [
    // --- TAB: CHỜ XỬ LÝ (4 đơn) ---
    {
      'status': 'pending',
      'orderCode': '#DH-2026-0148',
      'productName': 'Laptop Lenovo ThinkBook 14 G6 IRL Intel Core i5',
      'imageUrl':
          'https://images.unsplash.com/photo-1496181133206-80ce9b88a853?auto=format&fit=crop&w=600&q=80',
      'deliveryMessage': 'Đang chờ người bán xác nhận',
      'quantity': 1,
      'total': 899.00,
    },
    {
      'status': 'pending',
      'orderCode': '#DH-2026-0153',
      'productName': 'Bàn phím cơ không dây Keychron K2 Pro RGB',
      'imageUrl':
          'https://images.unsplash.com/photo-1587829741301-dc798b83add3?auto=format&fit=crop&w=600&q=80',
      'deliveryMessage': 'Đang chuẩn bị hàng tại kho',
      'quantity': 1,
      'total': 115.50,
    },
    {
      'status': 'pending',
      'orderCode': '#DH-2026-0159',
      'productName': 'Balo chống sốc Laptop 15.6 inch tối giản',
      'imageUrl':
          'https://images.unsplash.com/photo-1553062407-98eeb64c6a62?auto=format&fit=crop&w=600&q=80',
      'deliveryMessage': 'Đang chờ bàn giao đơn vị vận chuyển',
      'quantity': 2,
      'total': 78.00,
    },
    {
      'status': 'pending',
      'orderCode': '#DH-2026-0164',
      'productName': 'Chuột công thái học Logitech MX Master 3S',
      'imageUrl':
          'https://images.unsplash.com/photo-1527864550417-7fd91fc51a46?auto=format&fit=crop&w=600&q=80',
      'deliveryMessage': 'Đang chờ xác nhận thanh toán',
      'quantity': 1,
      'total': 99.00,
    },

    // --- TAB: ĐANG GIAO (3 đơn) ---
    {
      'status': 'shipping',
      'orderCode': '#DH-2026-0137',
      'productName': 'Tai nghe chống ồn Sony WH-1000XM5 Wireless',
      'imageUrl':
          'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?auto=format&fit=crop&w=600&q=80',
      'deliveryMessage': 'Đơn hàng đang trên đường giao đến bạn',
      'quantity': 1,
      'total': 329.00,
    },
    {
      'status': 'shipping',
      'orderCode': '#DH-2026-0141',
      'productName': 'Giày chạy bộ Nike Air Zoom Pegasus 40',
      'imageUrl':
          'https://images.unsplash.com/photo-1542291026-7eec264c27ff?auto=format&fit=crop&w=600&q=80',
      'deliveryMessage': 'Shipper đang giao hàng trong hôm nay',
      'quantity': 1,
      'total': 134.50,
    },
    {
      'status': 'shipping',
      'orderCode': '#DH-2026-0145',
      'productName': 'Áo khoác gió thể thao trượt nước cao cấp',
      'imageUrl':
          'https://images.unsplash.com/photo-1591047139829-d91aecb6caea?auto=format&fit=crop&w=600&q=80',
      'deliveryMessage': 'Đã rời kho trung chuyển khu vực',
      'quantity': 2,
      'total': 68.00,
    },

    // --- TAB: ĐÃ GIAO (3 đơn) ---
    {
      'status': 'completed',
      'orderCode': '#DH-2026-0112',
      'productName': 'Laptop Asus Vivobook 16 OLED X1605VA',
      'imageUrl':
          'https://images.unsplash.com/photo-1525547719571-a2d4ac8945e2?auto=format&fit=crop&w=600&q=80',
      'deliveryMessage': 'Đã giao hàng thành công',
      'quantity': 1,
      'total': 749.00,
    },
    {
      'status': 'completed',
      'orderCode': '#DH-2026-0124',
      'productName': 'Đồng hồ thông minh Apple Watch Series 9 GPS',
      'imageUrl':
          'https://images.unsplash.com/photo-1546868871-7041f2a55e12?auto=format&fit=crop&w=600&q=80',
      'deliveryMessage': 'Người nhận đã ký xác nhận',
      'quantity': 1,
      'total': 399.00,
    },
    {
      'status': 'completed',
      'orderCode': '#DH-2026-0129',
      'productName': 'Bình giữ nhiệt thép không gỉ 750ml',
      'imageUrl':
          'https://images.unsplash.com/photo-1602143407151-7111542de6e8?auto=format&fit=crop&w=600&q=80',
      'deliveryMessage': 'Đã giao hàng thành công',
      'quantity': 3,
      'total': 45.00,
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List _ordersByStatus(String status) {
    return _orders.where((order) => order['status'] == status).toList();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Đơn hàng của tôi',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20),
        ),
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: scheme.surface,
              border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
            ),
            child: TabBar(
              controller: _tabController,
              labelColor: scheme.primary,
              unselectedLabelColor: scheme.onSurfaceVariant,
              labelStyle: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
              ),
              unselectedLabelStyle: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
              ),
              indicatorColor: scheme.primary,
              indicatorWeight: 2.5,
              indicatorSize: TabBarIndicatorSize.tab,
              tabs: _tabs.map((tab) {
                final count = _ordersByStatus(tab.status).length;
                return Tab(text: '${tab.label} ($count)');
              }).toList(),
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: _tabs.map((tab) {
                final items = _ordersByStatus(tab.status);
                return _OrderTabPage(
                  items: items,
                  tabLabel: tab.label,
                  tabStatus: tab.status,
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderTabPage extends StatefulWidget {
  final List items;
  final String tabLabel;
  final String tabStatus;

  const _OrderTabPage({
    required this.items,
    required this.tabLabel,
    required this.tabStatus,
  });

  @override
  State<_OrderTabPage> createState() => _OrderTabPageState();
}

class _OrderTabPageState extends State<_OrderTabPage>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);

    if (widget.items.isEmpty) {
      return _EmptyOrderState(tabLabel: widget.tabLabel);
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      itemCount: widget.items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final order = widget.items[index];
        return OrderCard(
          orderCode: order['orderCode'] as String,
          productName: order['productName'] as String,
          imageUrl: order['imageUrl'] as String,
          status: widget.tabLabel,
          statusKey: widget.tabStatus,
          deliveryMessage: order['deliveryMessage'] as String,
          quantity: order['quantity'] as int,
          total: (order['total'] as num).toDouble(),
        );
      },
    );
  }
}

class _EmptyOrderState extends StatelessWidget {
  final String tabLabel;

  const _EmptyOrderState({required this.tabLabel});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHigh,
                shape: BoxShape.circle,
                border: Border.all(color: scheme.outlineVariant),
              ),
              child: Icon(
                Icons.inbox_outlined,
                size: 38,
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Chưa có đơn hàng',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 17,
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Bạn chưa có đơn hàng nào ở mục "$tabLabel".',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: scheme.onSurfaceVariant,
                fontSize: 13.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderTabData {
  final String label;
  final String status;

  const _OrderTabData({required this.label, required this.status});
}