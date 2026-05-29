import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../providers/wishlist_provider.dart';
import '../utils/app_theme.dart';

class PrimaryButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isFullWidth;
  final IconData? icon;
  const PrimaryButton({super.key, required this.text, this.onPressed,
    this.isLoading=false, this.isFullWidth=true, this.icon});
  @override
  Widget build(BuildContext context) => SizedBox(
    width: isFullWidth ? double.infinity : null, height: 52,
    child: ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      child: isLoading
          ? const SizedBox(width:22,height:22,child:CircularProgressIndicator(strokeWidth:2,color:Colors.white))
          : Row(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
              if (icon != null) ...[Icon(icon, size:18), const SizedBox(width:8)],
              Text(text),
            ]),
    ),
  );
}

class CustomTextField extends StatelessWidget {
  final String label; final String? hint;
  final TextEditingController? controller;
  final bool obscureText; final TextInputType keyboardType;
  final IconData? prefixIcon; final Widget? suffix;
  final String? Function(String?)? validator;
  final int maxLines; final bool readOnly; final VoidCallback? onTap;
  const CustomTextField({super.key, required this.label, this.hint,
    this.controller, this.obscureText=false,
    this.keyboardType=TextInputType.text, this.prefixIcon,
    this.suffix, this.validator, this.maxLines=1,
    this.readOnly=false, this.onTap});
  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller, obscureText: obscureText,
    keyboardType: keyboardType, maxLines: maxLines,
    readOnly: readOnly, onTap: onTap, validator: validator,
    decoration: InputDecoration(labelText: label, hintText: hint,
      prefixIcon: prefixIcon!=null
          ? Icon(prefixIcon, size:20, color:AppColors.textMedium) : null,
      suffix: suffix),
  );
}

class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;
  // context lets us use different hero tags for featured vs grid
  final String? heroTagSuffix;

  const ProductCard({
    super.key,
    required this.product,
    required this.onTap,
    this.heroTagSuffix,
  });

  @override
  Widget build(BuildContext context) {
    final wishlist = context.watch<WishlistProvider>();
    final isW = wishlist.isWishlisted(product.id);
    final heroTag = 'product_${product.id}_${heroTagSuffix ?? 'default'}';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 12,
              offset: const Offset(0, 4))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Image ──────────────────────────────────────────────
            Stack(children: [
              Hero(
                tag: heroTag,
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(16)),
                  child: SizedBox(
                    height: 160, // fixed height instead of AspectRatio
                    width: double.infinity,
                    child: Image.network(
                      product.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: AppColors.background,
                        child: const Icon(Icons.image_outlined,
                            color: AppColors.textLight, size: 48)),
                      loadingBuilder: (_, child, prog) => prog == null
                          ? child
                          : Container(
                              color: AppColors.background,
                              child: const Center(
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppColors.primary))),
                    ),
                  ),
                ),
              ),
              // Wishlist button
              Positioned(
                top: 8, right: 8,
                child: GestureDetector(
                  onTap: () => wishlist.toggle(product),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      shape: BoxShape.circle,
                      boxShadow: [BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 8)],
                    ),
                    child: Icon(
                      isW ? Icons.favorite : Icons.favorite_border,
                      color: isW ? AppColors.error : AppColors.textLight,
                      size: 16,
                    ),
                  ),
                ),
              ),
              // Badge
              if (product.isNew)
                Positioned(
                  top: 8, left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(6)),
                    child: Text('NEW',
                        style: GoogleFonts.jost(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            color: Colors.white)),
                  ),
                )
              else if (product.hasDiscount)
                Positioned(
                  top: 8, left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                        color: AppColors.error,
                        borderRadius: BorderRadius.circular(6)),
                    child: Text(
                        '-${product.discountPercent.toInt()}%',
                        style: GoogleFonts.jost(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            color: Colors.white)),
                  ),
                ),
            ]),

            // ── Info ───────────────────────────────────────────────
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(product.brand,
                            style: GoogleFonts.jost(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: AppColors.accent,
                                letterSpacing: 1.2)),
                        const SizedBox(height: 2),
                        Text(product.name,
                            style: GoogleFonts.cormorantGaramond(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textDark),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                      ],
                    ),
                    Row(children: [
                      Text(
                        '\$${product.price.toStringAsFixed(2)}',
                        style: GoogleFonts.jost(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary),
                      ),
                      if (product.hasDiscount) ...[
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            '\$${product.originalPrice!.toStringAsFixed(2)}',
                            style: GoogleFonts.jost(
                                fontSize: 10,
                                color: AppColors.textLight,
                                decoration: TextDecoration.lineThrough),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                      const Spacer(),
                      Row(children: [
                        const Icon(Icons.star_rounded,
                            color: AppColors.accent, size: 12),
                        const SizedBox(width: 2),
                        Text(product.rating.toString(),
                            style: GoogleFonts.jost(
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textMedium)),
                      ]),
                    ]),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class EmptyStateWidget extends StatelessWidget {
  final IconData icon; final String title, subtitle;
  final String? actionText; final VoidCallback? onAction;
  const EmptyStateWidget({super.key, required this.icon, required this.title,
    required this.subtitle, this.actionText, this.onAction});
  @override
  Widget build(BuildContext context) => Center(child: Padding(padding: const EdgeInsets.all(40),
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Container(padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(color:AppColors.primaryLight, shape:BoxShape.circle),
        child: Icon(icon, size:48, color:AppColors.primary)),
      const SizedBox(height:24),
      Text(title, style: GoogleFonts.cormorantGaramond(fontSize:24,fontWeight:FontWeight.w700,color:AppColors.textDark)),
      const SizedBox(height:8),
      Text(subtitle, style: GoogleFonts.jost(fontSize:14,color:AppColors.textMedium), textAlign:TextAlign.center),
      if (actionText!=null) ...[
        const SizedBox(height:28),
        PrimaryButton(text:actionText!, onPressed:onAction, isFullWidth:false),
      ],
    ])));
}

class SectionHeader extends StatelessWidget {
  final String title; final String? actionText; final VoidCallback? onAction;
  const SectionHeader({super.key, required this.title, this.actionText, this.onAction});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal:20),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(title, style: GoogleFonts.cormorantGaramond(fontSize:22,fontWeight:FontWeight.w700,color:AppColors.textDark)),
      if (actionText!=null)
        GestureDetector(onTap: onAction,
          child: Text(actionText!, style: GoogleFonts.jost(fontSize:13,fontWeight:FontWeight.w600,
              color:AppColors.accent, decoration:TextDecoration.underline, decorationColor:AppColors.accent))),
    ]));
}

class CartBadge extends StatelessWidget {
  final Widget child; final int count;
  const CartBadge({super.key, required this.child, required this.count});
  @override
  Widget build(BuildContext context) {
    if (count==0) return child;
    return Stack(clipBehavior: Clip.none, children: [
      child,
      Positioned(right:-6, top:-6,
        child: Container(padding: const EdgeInsets.all(4),
          decoration: const BoxDecoration(color:AppColors.accent, shape:BoxShape.circle),
          constraints: const BoxConstraints(minWidth:18, minHeight:18),
          child: Text(count>99?'99+':'$count',
              style: GoogleFonts.jost(fontSize:10,fontWeight:FontWeight.w700,color:Colors.white),
              textAlign: TextAlign.center))),
    ]);
  }
}

class RatingStars extends StatelessWidget {
  final double rating; final int reviewCount;
  const RatingStars({super.key, required this.rating, this.reviewCount=0});
  @override
  Widget build(BuildContext context) => Row(children: [
    ...List.generate(5, (i) {
      if (i<rating.floor()) return const Icon(Icons.star_rounded, color:AppColors.accent, size:16);
      if (i<rating) return const Icon(Icons.star_half_rounded, color:AppColors.accent, size:16);
      return const Icon(Icons.star_outline_rounded, color:AppColors.accent, size:16);
    }),
    const SizedBox(width:6),
    Text(rating.toString(), style: GoogleFonts.jost(fontSize:13,fontWeight:FontWeight.w600,color:AppColors.textDark)),
    const SizedBox(width:4),
    Text('($reviewCount)', style: GoogleFonts.jost(fontSize:12,color:AppColors.textMedium)),
  ]);
}