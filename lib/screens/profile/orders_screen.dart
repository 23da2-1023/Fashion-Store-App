import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../models/order.dart';
import '../../providers/order_provider.dart';
import '../../utils/app_theme.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<OrderProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('My Orders'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        bottom: TabBar(
          controller: _tab,
          labelColor: AppColors.white,
          unselectedLabelColor: AppColors.white.withOpacity(0.6),
          indicatorColor: AppColors.accent,
          indicatorWeight: 3,
          labelStyle:
              GoogleFonts.jost(fontSize: 13, fontWeight: FontWeight.w600),
          unselectedLabelStyle: GoogleFonts.jost(fontSize: 12),
          tabs: const [
            Tab(text: 'All'),
            Tab(text: 'Active'),
            Tab(text: 'Shipped'),
            Tab(text: 'Done'),
          ],
        ),
      ),
      body: provider.isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary))
          : TabBarView(
              controller: _tab,
              children: [
                _OrderList(orders: provider.orders.toList()),
                _OrderList(
                    orders: provider.getByStatus(OrderStatus.processing)),
                _OrderList(
                    orders: provider.getByStatus(OrderStatus.shipped)),
                _OrderList(
                    orders: provider.getByStatus(OrderStatus.delivered)),
              ],
            ),
    );
  }
}

class _OrderList extends StatelessWidget {
  final List<Order> orders;
  const _OrderList({required this.orders});

  @override
  Widget build(BuildContext context) {
    if (orders.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                  color: AppColors.primaryLight, shape: BoxShape.circle),
              child: const Icon(Icons.receipt_long_outlined,
                  size: 48, color: AppColors.primary),
            ),
            const SizedBox(height: 20),
            Text('No orders here',
                style: GoogleFonts.cormorantGaramond(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark)),
            const SizedBox(height: 8),
            Text('Orders you place will appear here',
                style: GoogleFonts.jost(
                    fontSize: 14, color: AppColors.textMedium)),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: orders.length,
      itemBuilder: (context, i) => _OrderCard(order: orders[i]),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final Order order;
  const _OrderCard({required this.order});

  Color get _statusColor {
    switch (order.status) {
      case OrderStatus.processing: return Colors.orange;
      case OrderStatus.shipped:    return AppColors.primary;
      case OrderStatus.delivered:  return AppColors.success;
      case OrderStatus.cancelled:  return AppColors.error;
    }
  }

  IconData get _statusIcon {
    switch (order.status) {
      case OrderStatus.processing: return Icons.hourglass_top_rounded;
      case OrderStatus.shipped:    return Icons.local_shipping_outlined;
      case OrderStatus.delivered:  return Icons.check_circle_outline_rounded;
      case OrderStatus.cancelled:  return Icons.cancel_outlined;
    }
  }

  String _fmt(DateTime d) {
    const m = ['Jan','Feb','Mar','Apr','May','Jun',
                'Jul','Aug','Sep','Oct','Nov','Dec'];
    return '${m[d.month-1]} ${d.day}, ${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showDetail(context),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.05),
                blurRadius: 10, offset: const Offset(0, 3))
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                Text(order.id,
                    style: GoogleFonts.jost(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: AppColors.textDark)),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                      color: _statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(_statusIcon, size: 12, color: _statusColor),
                      const SizedBox(width: 4),
                      Text(order.statusLabel,
                          style: GoogleFonts.jost(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: _statusColor)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Divider(height: 1),
            const SizedBox(height: 10),
            Row(
              children: [
                ...order.items.take(3).map((item) => Container(
                      margin: const EdgeInsets.only(right: 8),
                      width: 50, height: 56,
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.divider)),
                      clipBehavior: Clip.antiAlias,
                      child: Image.network(
                          item.productImageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              Container(color: AppColors.background)),
                    )),
                if (order.items.length > 3)
                  Container(
                    width: 50, height: 56,
                    decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(8)),
                    child: Center(
                      child: Text('+${order.items.length - 3}',
                          style: GoogleFonts.jost(
                              fontWeight: FontWeight.w700,
                              color: AppColors.textMedium)),
                    ),
                  ),
                const Spacer(),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('\$${order.total.toStringAsFixed(2)}',
                        style: GoogleFonts.jost(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                            color: AppColors.primary)),
                    Text(
                        '${order.items.length} item${order.items.length != 1 ? 's' : ''}',
                        style: GoogleFonts.jost(
                            fontSize: 12,
                            color: AppColors.textMedium)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Divider(height: 1),
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.calendar_today_outlined,
                    size: 14, color: AppColors.textLight),
                const SizedBox(width: 4),
                Text(_fmt(order.createdAt),
                    style: GoogleFonts.jost(
                        fontSize: 12, color: AppColors.textMedium)),
                const Spacer(),
                Text('View Details',
                    style: GoogleFonts.jost(
                        fontSize: 12,
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showDetail(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.95,
        minChildSize: 0.4,
        builder: (_, ctrl) => Container(
          decoration: const BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Center(
                child: Container(
                  width: 40, height: 4,
                  decoration: BoxDecoration(
                      color: AppColors.divider,
                      borderRadius: BorderRadius.circular(2)),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Text('Order Details',
                        style: GoogleFonts.cormorantGaramond(
                            fontSize: 22, fontWeight: FontWeight.w700)),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                          color: _statusColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20)),
                      child: Text(order.statusLabel,
                          style: GoogleFonts.jost(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: _statusColor)),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  controller: ctrl,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    _detailRow(Icons.tag_rounded, 'Order ID', order.id),
                    _detailRow(Icons.calendar_today_outlined, 'Date',
                        _fmt(order.createdAt)),
                    _detailRow(Icons.location_on_outlined,
                        'Delivery Address', order.address),
                    _detailRow(Icons.credit_card_rounded, 'Payment',
                        order.paymentMethod),
                    const SizedBox(height: 16),
                    Text('Items',
                        style: GoogleFonts.cormorantGaramond(
                            fontSize: 18, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 10),
                    ...order.items.map((item) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                    item.productImageUrl,
                                    width: 56, height: 64,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Container(
                                        width: 56, height: 64,
                                        color: AppColors.background)),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(item.productName,
                                        style: GoogleFonts.jost(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 14)),
                                    Text(
                                      [
                                        if (item.size.isNotEmpty) item.size,
                                        if (item.color.isNotEmpty) item.color,
                                        '×${item.quantity}',
                                      ].join(' · '),
                                      style: GoogleFonts.jost(
                                          fontSize: 12,
                                          color: AppColors.textMedium),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                  '\$${item.totalPrice.toStringAsFixed(2)}',
                                  style: GoogleFonts.jost(
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primary)),
                            ],
                          ),
                        )),
                    const Divider(),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Total',
                            style: GoogleFonts.jost(
                                fontWeight: FontWeight.w700,
                                fontSize: 16)),
                        Text('\$${order.total.toStringAsFixed(2)}',
                            style: GoogleFonts.jost(
                                fontWeight: FontWeight.w700,
                                fontSize: 18,
                                color: AppColors.primary)),
                      ],
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String value) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 18, color: AppColors.primary),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: GoogleFonts.jost(
                          fontSize: 11, color: AppColors.textMedium)),
                  Text(value,
                      style: GoogleFonts.jost(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textDark)),
                ],
              ),
            ),
          ],
        ),
      );
}
