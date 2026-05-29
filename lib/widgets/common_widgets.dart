// lib/widgets/common_widgets.dart
import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../providers/wishlist_provider.dart';
import '../screens/product/product_details_screen.dart';
import 'package:provider/provider.dart';

// ─── Product Card ───────────────────────────────────────────────────────────
class ProductCard extends StatelessWidget {
  final Product product;
  const ProductCard({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final wishlist = context.watch<WishlistProvider>();
    return GestureDetector(
      onTap: () => Navigator.push(context,
        PageRouteBuilder(
          pageBuilder: (_, a, __) => ProductDetailsScreen(product: product),
          transitionsBuilder: (_, a, __, child) =>
              FadeTransition(opacity: a, child: child),
          transitionDuration: const Duration(milliseconds: 300),
        )),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withAlpha(20), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(children: [
              Hero(
                tag: 'product_${product.id}',
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                  child: Image.network(
                    product.imageUrl,
                    height: 200,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      height: 200,
                      color: AppColors.background,
                      child: const Icon(Icons.image_not_supported_outlined, color: AppColors.textLight, size: 40),
                    ),
                  ),
                ),
              ),
              // Badges
              Positioned(top: 10, left: 10, child: Row(children: [
                if (product.isNew) _badge('NEW', AppColors.primary),
                if (product.discountPercent > 0) ...[
                  if (product.isNew) const SizedBox(width: 4),
                  _badge('-${product.discountPercent.toInt()}%', AppColors.error),
                ],
              ])),
              // Wishlist
              Positioned(top: 8, right: 8,
                child: GestureDetector(
                  onTap: () => wishlist.toggle(product),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle,
                        boxShadow: [BoxShadow(color: Colors.black.withAlpha(26), blurRadius: 4)]),
                    child: Icon(
                      wishlist.isWishlisted(product.id) ? Icons.favorite : Icons.favorite_border,
                      color: wishlist.isWishlisted(product.id) ? Colors.red : AppColors.textLight,
                      size: 18,
                    ),
                  ),
                ),
              ),
            ]),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(product.brand, style: const TextStyle(fontSize: 11, color: AppColors.textLight, letterSpacing: 0.5)),
                const SizedBox(height: 2),
                Text(product.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textDark)),
                const SizedBox(height: 6),
                Row(children: [
                  const Icon(Icons.star_rounded, color: AppColors.accent, size: 14),
                  const SizedBox(width: 2),
                  Text('${product.rating}', style: const TextStyle(fontSize: 11, color: AppColors.textLight)),
                  const SizedBox(width: 4),
                  Text('(${product.reviewCount})', style: const TextStyle(fontSize: 11, color: AppColors.textLight)),
                ]),
                const SizedBox(height: 6),
                Row(children: [
                  Text('\$${product.price.toStringAsFixed(0)}',
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.primary)),
                  if ((product.originalPrice ?? 0) > product.price) ...[
                    const SizedBox(width: 6),
                    Text('\$${(product.originalPrice ?? 0).toStringAsFixed(0)}',
                        style: const TextStyle(fontSize: 12, color: AppColors.textLight,
                            decoration: TextDecoration.lineThrough)),
                  ],
                ]),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _badge(String label, Color color) => Container(
  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
  decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(6)),
  child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700)),
);

// ─── Section Header ──────────────────────────────────────────────────────────
class SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onViewAll;
  const SectionHeader({super.key, required this.title, this.onViewAll});

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(title, style: Theme.of(context).textTheme.headlineMedium),
      if (onViewAll != null)
        TextButton(
          onPressed: onViewAll,
          child: const Text('View All', style: TextStyle(color: AppColors.accent, fontWeight: FontWeight.w600)),
        ),
    ]);
  }
}

// ─── Gold Button ─────────────────────────────────────────────────────────────
class GoldButton extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final bool outlined;
  const GoldButton({super.key, required this.label, required this.onTap, this.icon, this.outlined = false});

  @override
  State<GoldButton> createState() => _GoldButtonState();
}

class _GoldButtonState extends State<GoldButton> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 120));
    _scale = Tween<double>(begin: 1.0, end: 0.95).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _ctrl.forward(),
      onTapUp: (_) { _ctrl.reverse(); widget.onTap(); },
      onTapCancel: () => _ctrl.reverse(),
      child: ScaleTransition(scale: _scale,
        child: widget.outlined
          ? OutlinedButton.icon(
              onPressed: widget.onTap,
              icon: widget.icon != null ? Icon(widget.icon, size: 18) : const SizedBox(),
              label: Text(widget.label),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.accent,
                side: const BorderSide(color: AppColors.accent, width: 1.5),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            )
          : ElevatedButton.icon(
              onPressed: widget.onTap,
              icon: widget.icon != null ? Icon(widget.icon, size: 18) : const SizedBox(),
              label: Text(widget.label),
            ),
      ),
    );
  }
}

// ─── Cart Badge Icon ─────────────────────────────────────────────────────────
class CartBadgeIcon extends StatelessWidget {
  const CartBadgeIcon({super.key});

  @override
  Widget build(BuildContext context) {
    final count = context.watch<CartProvider>().itemCount;
    return Stack(alignment: Alignment.topRight, children: [
      const Icon(Icons.shopping_bag_outlined),
      if (count > 0)
        Positioned(right: 0, top: 0,
          child: Container(
            padding: const EdgeInsets.all(3),
            decoration: const BoxDecoration(color: AppColors.accent, shape: BoxShape.circle),
            constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
            child: Text('$count',
                style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center),
          ),
        ),
    ]);
  }
}
