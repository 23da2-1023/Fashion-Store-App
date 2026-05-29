import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/product_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/app_router.dart';
import '../../widgets/shared_widgets.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PageController _bannerCtrl = PageController();
  int _bannerPage = 0;

  final List<Map<String, dynamic>> _banners = [
    {'title':'New Season','subtitle':'Spring / Summer 2025','tag':'Shop Now','category':'All','color':const Color(0xFF0F766E),'imageUrl':'https://images.unsplash.com/photo-1558171813-5b8e9a0b1fac?w=900&q=80'},
    {'title':'Up to 40% Off','subtitle':'Exclusive Sale','tag':'View Deals','category':'All','color':const Color(0xFF7C3AED),'imageUrl':'https://images.unsplash.com/photo-1490481651871-ab68de25d43d?w=900&q=80'},
    {'title':'New Arrivals','subtitle':'Premium Outerwear','tag':'Explore','category':'Outerwear','color':const Color(0xFF065F46),'imageUrl':'https://images.unsplash.com/photo-1548624313-0396c75e4b1a?w=900&q=80'},
  ];

  @override
  void initState() {
    super.initState();
    _startScroll();
  }

  void _startScroll() {
    Future.delayed(const Duration(seconds: 3), () {
      if (!mounted) return;
      final next = (_bannerPage + 1) % _banners.length;
      _bannerCtrl.animateToPage(next,
          duration: const Duration(milliseconds: 500), curve: Curves.easeInOut);
      _startScroll();
    });
  }

  @override
  void dispose() {
    _bannerCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final products = context.watch<ProductProvider>();
    final cartCount = context.watch<CartProvider>().itemCount;
    final featured = products.featuredProducts;
    final cats = products.categories;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(slivers: [
        SliverAppBar(
          floating: true,
          backgroundColor: AppColors.primary,
          title: Text('THE STYLE HUB',
              style: GoogleFonts.cormorantGaramond(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.white,
                  letterSpacing: 2)),
          actions: [
            IconButton(
                icon: const Icon(Icons.search_rounded, color: AppColors.white),
                onPressed: () => Navigator.pushNamed(context, AppRouter.search)),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: CartBadge(
                count: cartCount,
                child: IconButton(
                    icon: const Icon(Icons.notifications_none_rounded,
                        color: AppColors.white),
                    onPressed: () {}),
              ),
            ),
          ],
        ),
        SliverToBoxAdapter(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Hello, ${auth.userName.split(' ').first} 👋',
                    style: GoogleFonts.jost(
                        fontSize: 14, color: AppColors.textMedium)),
                Text('Discover your style',
                    style: GoogleFonts.cormorantGaramond(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark)),
              ]),
            ),
            const SizedBox(height: 20),

            // ── Banner ──────────────────────────────────────────────────────
            SizedBox(
              height: 200,
              child: PageView.builder(
                controller: _bannerCtrl,
                onPageChanged: (i) => setState(() => _bannerPage = i),
                itemCount: _banners.length,
                itemBuilder: (_, i) => _BannerCard(
                  banner: _banners[i],
                  onTap: () => Navigator.pushNamed(
                      context, AppRouter.productListing,
                      arguments: _banners[i]['category'] as String),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _banners.length,
                  (i) => AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: _bannerPage == i ? 20 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: _bannerPage == i
                          ? AppColors.accent
                          : AppColors.textLight,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),

            // ── Categories ──────────────────────────────────────────────────
            SectionHeader(
              title: 'Categories',
              actionText: 'See All',
              onAction: () => Navigator.pushNamed(
                  context, AppRouter.productListing,
                  arguments: 'All'),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 46,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: cats.length,
                itemBuilder: (_, i) {
                  final cat = cats[i];
                  final sel = cat == products.selectedCategory;
                  return GestureDetector(
                    onTap: () =>
                        context.read<ProductProvider>().setCategory(cat),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 10),
                      decoration: BoxDecoration(
                        color: sel ? AppColors.primary : AppColors.white,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                            color: sel
                                ? AppColors.primary
                                : AppColors.divider),
                      ),
                      child: Text(cat,
                          style: GoogleFonts.jost(
                              fontSize: 13,
                              fontWeight: sel
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                              color: sel
                                  ? AppColors.white
                                  : AppColors.textMedium)),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),

            // ── Featured ────────────────────────────────────────────────────
            SectionHeader(
              title: 'Featured',
              actionText: 'View All',
              onAction: () => Navigator.pushNamed(
                  context, AppRouter.productListing,
                  arguments: 'All'),
            ),
            const SizedBox(height: 14),
            products.isLoading
                ? const SizedBox(
                    height: 240,
                    child: Center(
                        child: CircularProgressIndicator(
                            color: AppColors.primary)))
                : SizedBox(
                    height: 240,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: featured.length,
                      itemBuilder: (_, i) => SizedBox(
                        width: 175,
                        child: Padding(
                          padding:
                              const EdgeInsets.symmetric(horizontal: 6),
                          child: ProductCard(
                            product: featured[i],
                            heroTagSuffix: 'featured',  // ← fix hero conflict
                            onTap: () => Navigator.pushNamed(
                                context, AppRouter.productDetails,
                                arguments: featured[i]),
                          ),
                        ),
                      ),
                    ),
                  ),
            const SizedBox(height: 24),

            // ── Promo Banner ────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                        color: AppColors.primary.withOpacity(0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 8))
                  ],
                ),
                child: Row(children: [
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                                color: AppColors.accent.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(20)),
                            child: Text('MEMBERS EXCLUSIVE',
                                style: GoogleFonts.jost(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.accent,
                                    letterSpacing: 1)),
                          ),
                          const SizedBox(height: 8),
                          Text('Free Shipping\nOver \$150',
                              style: GoogleFonts.cormorantGaramond(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.white,
                                  height: 1.2)),
                          const SizedBox(height: 8),
                          Text('Code: STYLEHUB',
                              style: GoogleFonts.jost(
                                  fontSize: 12,
                                  color:
                                      AppColors.white.withOpacity(0.7))),
                        ]),
                  ),
                  const Icon(Icons.local_shipping_outlined,
                      color: AppColors.white, size: 56),
                ]),
              ),
            ),
            const SizedBox(height: 24),

            // ── All Products header ─────────────────────────────────────────
            SectionHeader(
              title: products.selectedCategory == 'All'
                  ? 'All Products'
                  : products.selectedCategory,
              actionText: 'Filter',
              onAction: () => Navigator.pushNamed(
                  context, AppRouter.productListing,
                  arguments: products.selectedCategory),
            ),
            const SizedBox(height: 14),
          ]),
        ),

        // ── Products Grid ───────────────────────────────────────────────────
        products.isLoading
            ? const SliverToBoxAdapter(
                child: SizedBox(
                    height: 200,
                    child: Center(
                        child: CircularProgressIndicator(
                            color: AppColors.primary))))
            : products.products.isEmpty
                ? const SliverToBoxAdapter(
                    child: EmptyStateWidget(
                        icon: Icons.search_off_rounded,
                        title: 'No Products Found',
                        subtitle: 'Try a different category'))
                : SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverGrid(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                              childAspectRatio: 0.62),  // ← slightly taller cells
                      delegate: SliverChildBuilderDelegate(
                        (_, i) => ProductCard(
                          product: products.products[i],
                          heroTagSuffix: 'grid',  // ← fix hero conflict
                          onTap: () => Navigator.pushNamed(
                              context, AppRouter.productDetails,
                              arguments: products.products[i]),
                        ),
                        childCount: products.products.length,
                      ),
                    ),
                  ),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ]),
    );
  }
}

class _BannerCard extends StatelessWidget {
  final Map<String, dynamic> banner;
  final VoidCallback onTap;
  const _BannerCard({required this.banner, required this.onTap});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(fit: StackFit.expand, children: [
            Image.network(banner['imageUrl'] as String,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    Container(color: AppColors.primary)),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    (banner['color'] as Color).withOpacity(0.85),
                    Colors.transparent
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(banner['subtitle'] as String,
                      style: GoogleFonts.jost(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Colors.white.withOpacity(0.8),
                          letterSpacing: 2)),
                  const SizedBox(height: 4),
                  Text(banner['title'] as String,
                      style: GoogleFonts.cormorantGaramond(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          height: 1.1)),
                  const SizedBox(height: 14),
                  GestureDetector(
                    onTap: onTap,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                          color: AppColors.accent,
                          borderRadius: BorderRadius.circular(20)),
                      child: Text(banner['tag'] as String,
                          style: GoogleFonts.jost(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ),
          ]),
        ),
      );
}