import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/order_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/app_router.dart';
import '../../widgets/shared_widgets.dart';
import '../../models/order.dart';

class CheckoutReviewScreen extends StatefulWidget {
  final double deliveryFee;
  final String address;
  final String paymentMethod;

  const CheckoutReviewScreen({
    super.key,
    required this.deliveryFee,
    required this.address,
    required this.paymentMethod,
  });

  @override
  State<CheckoutReviewScreen> createState() => _CheckoutReviewScreenState();
}

class _CheckoutReviewScreenState extends State<CheckoutReviewScreen> {
  bool _isPlacing = false;

  @override
  Widget build(BuildContext context) {
    final cart  = context.watch<CartProvider>();
    final total = cart.subtotal + widget.deliveryFee;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Review Order'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          _StepBar(currentStep: 2),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionTitle('Order Items'),
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.divider),
                    ),
                    child: Column(
                      children: cart.items.asMap().entries.map((e) {
                        final i    = e.key;
                        final item = e.value;
                        return Column(
                          children: [
                            if (i > 0) const Divider(height: 1),
                            Padding(
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: Image.network(
                                      item.product.imageUrl,
                                      width: 60, height: 70,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => Container(
                                        width: 60, height: 70,
                                        color: AppColors.background,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(item.product.name,
                                            style: GoogleFonts.cormorantGaramond(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w600),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis),
                                        Text(
                                          [
                                            if (item.size.isNotEmpty) item.size,
                                            if (item.color.isNotEmpty) item.color,
                                            'Qty: ${item.quantity}',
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
                                        fontSize: 14,
                                        color: AppColors.primary),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _sectionTitle('Delivery & Payment'),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.divider),
                    ),
                    child: Column(
                      children: [
                        _InfoRow(icon: Icons.location_on_outlined,
                            label: 'Delivery Address',
                            value: widget.address),
                        const Divider(height: 20),
                        _InfoRow(icon: Icons.credit_card_rounded,
                            label: 'Payment Method',
                            value: widget.paymentMethod),
                        const Divider(height: 20),
                        _InfoRow(icon: Icons.local_shipping_outlined,
                            label: 'Delivery Fee',
                            value:
                                '\$${widget.deliveryFee.toStringAsFixed(2)}'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  _sectionTitle('Price Breakdown'),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.divider),
                    ),
                    child: Column(
                      children: [
                        _PriceRow('Subtotal',
                            '\$${cart.subtotal.toStringAsFixed(2)}'),
                        const SizedBox(height: 8),
                        _PriceRow('Delivery',
                            '\$${widget.deliveryFee.toStringAsFixed(2)}'),
                        const SizedBox(height: 8),
                        const _PriceRow('Discount', '\$0.00',
                            valueColor: AppColors.success),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 10),
                          child: Divider(),
                        ),
                        _PriceRow('Total', '\$${total.toStringAsFixed(2)}',
                            isBold: true),
                      ],
                    ),
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),

          // Bottom bar
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            decoration: BoxDecoration(
              color: AppColors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 16,
                  offset: const Offset(0, -4),
                )
              ],
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Total',
                        style: GoogleFonts.jost(
                            fontSize: 16, fontWeight: FontWeight.w600)),
                    Text('\$${total.toStringAsFixed(2)}',
                        style: GoogleFonts.jost(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary)),
                  ],
                ),
                const SizedBox(height: 12),
                PrimaryButton(
                  text: 'Place Order',
                  icon: Icons.check_circle_outline_rounded,
                  isLoading: _isPlacing,
                  onPressed: () => _placeOrder(context, cart),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) => Text(text,
      style: GoogleFonts.cormorantGaramond(
          fontSize: 20, fontWeight: FontWeight.w700));

  void _placeOrder(BuildContext context, CartProvider cart) async {
    setState(() => _isPlacing = true);

    // Capture everything before async gap
    final auth      = context.read<AuthProvider>();
    final orders    = context.read<OrderProvider>();
    final cartItems = cart.items.toList();
    final total     = cart.subtotal + widget.deliveryFee;
    final navigator = Navigator.of(context);

    final order = await orders.placeOrder(
      uid:           auth.uid,
      cartItems:     cartItems,
      total:         total,
      deliveryFee:   widget.deliveryFee,
      address:       widget.address,
      paymentMethod: widget.paymentMethod,
    );

    if (!mounted) return;

    if (order != null) {
      await cart.clearCart(auth.uid);
      setState(() => _isPlacing = false);
      _showSuccess(navigator, order);
    } else {
      setState(() => _isPlacing = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(orders.error ?? 'Failed to place order',
            style: GoogleFonts.jost()),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
      ));
    }
  }

  void _showSuccess(NavigatorState navigator, Order order) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80, height: 80,
                decoration: const BoxDecoration(
                    color: AppColors.primaryLight, shape: BoxShape.circle),
                child: const Icon(Icons.check_circle_rounded,
                    color: AppColors.primary, size: 50),
              ),
              const SizedBox(height: 20),
              Text('Order Placed!',
                  style: GoogleFonts.cormorantGaramond(
                      fontSize: 26, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text(
                'Your order has been successfully placed.\nWe\'ll keep you updated.',
                style: GoogleFonts.jost(
                    fontSize: 14,
                    color: AppColors.textMedium,
                    height: 1.5),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(order.id,
                  style: GoogleFonts.jost(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.accent)),
              const SizedBox(height: 24),
              PrimaryButton(
                text: 'Continue Shopping',
                onPressed: () {
                  navigator.pushNamedAndRemoveUntil(
                      AppRouter.home, (_) => false);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Shared widgets local to this file ────────────────────────────────────────

class _StepBar extends StatelessWidget {
  final int currentStep;
  const _StepBar({required this.currentStep});

  @override
  Widget build(BuildContext context) {
    final steps = ['Delivery', 'Payment', 'Review'];
    return Container(
      color: AppColors.white,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(
        children: List.generate(steps.length * 2 - 1, (i) {
          if (i.isOdd) {
            return Expanded(
              child: Container(
                height: 2,
                color: i ~/ 2 < currentStep
                    ? AppColors.primary
                    : AppColors.divider,
              ),
            );
          }
          final idx    = i ~/ 2;
          final isDone = idx < currentStep;
          final isActive = idx == currentStep;
          return Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 32, height: 32,
                decoration: BoxDecoration(
                  color: isDone || isActive
                      ? AppColors.primary
                      : AppColors.divider,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: isDone
                      ? const Icon(Icons.check_rounded,
                          color: Colors.white, size: 16)
                      : Text('${idx + 1}',
                          style: GoogleFonts.jost(
                            color: isActive
                                ? Colors.white
                                : AppColors.textLight,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          )),
                ),
              ),
              const SizedBox(height: 4),
              Text(steps[idx],
                  style: GoogleFonts.jost(
                    fontSize: 11,
                    fontWeight:
                        isActive ? FontWeight.w600 : FontWeight.w400,
                    color: isActive
                        ? AppColors.primary
                        : AppColors.textLight,
                  )),
            ],
          );
        }),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoRow(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: GoogleFonts.jost(
                      fontSize: 12, color: AppColors.textMedium)),
              Text(value,
                  style: GoogleFonts.jost(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textDark)),
            ],
          ),
        ),
      ],
    );
  }
}

class _PriceRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isBold;
  final Color? valueColor;
  const _PriceRow(this.label, this.value,
      {this.isBold = false, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: GoogleFonts.jost(
                fontSize: isBold ? 16 : 14,
                fontWeight:
                    isBold ? FontWeight.w700 : FontWeight.w400,
                color: AppColors.textDark)),
        Text(value,
            style: GoogleFonts.jost(
                fontSize: isBold ? 18 : 14,
                fontWeight:
                    isBold ? FontWeight.w700 : FontWeight.w600,
                color: valueColor ??
                    (isBold
                        ? AppColors.primary
                        : AppColors.textDark))),
      ],
    );
  }
}
