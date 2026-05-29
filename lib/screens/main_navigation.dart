import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../providers/wishlist_provider.dart';
import '../utils/app_theme.dart';
import '../widgets/shared_widgets.dart';
import 'home/home_screen.dart';
import 'wishlist/wishlist_screen.dart';
import 'cart/cart_screen.dart';
import 'profile/profile_screen.dart';

class MainNavigation extends StatefulWidget {
  final int initialIndex;
  const MainNavigation({super.key, this.initialIndex=0});
  @override
  State<MainNavigation> createState() => MainNavigationState();
}

class MainNavigationState extends State<MainNavigation> {
  late int _index;
  final List<Widget> _screens = const [
    HomeScreen(), WishlistScreen(), CartScreen(), ProfileScreen(),
  ];
  @override
  void initState() { super.initState(); _index = widget.initialIndex; }
  void switchTab(int i) => setState(() => _index = i);
  @override
  Widget build(BuildContext context) {
    final cartCount = context.watch<CartProvider>().itemCount;
    final wishCount = context.watch<WishlistProvider>().count;
    return Scaffold(
      body: IndexedStack(index: _index, children: _screens),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(color: AppColors.white,
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08),
              blurRadius:16, offset: const Offset(0,-4))]),
        child: SafeArea(child: Padding(
          padding: const EdgeInsets.symmetric(horizontal:8, vertical:6),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
            _NavItem(icon:Icons.home_outlined, activeIcon:Icons.home_rounded,
                label:'Home', isActive:_index==0, onTap:()=>switchTab(0)),
            _NavItem(icon:Icons.favorite_border_rounded, activeIcon:Icons.favorite_rounded,
                label:'Wishlist', isActive:_index==1, badge:wishCount, onTap:()=>switchTab(1)),
            _NavItem(icon:Icons.shopping_bag_outlined, activeIcon:Icons.shopping_bag_rounded,
                label:'Cart', isActive:_index==2, badge:cartCount, onTap:()=>switchTab(2)),
            _NavItem(icon:Icons.person_outline_rounded, activeIcon:Icons.person_rounded,
                label:'Profile', isActive:_index==3, onTap:()=>switchTab(3)),
          ]),
        )),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon, activeIcon; final String label;
  final bool isActive; final int badge; final VoidCallback onTap;
  const _NavItem({required this.icon, required this.activeIcon, required this.label,
    required this.isActive, required this.onTap, this.badge=0});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap, behavior: HitTestBehavior.opaque,
    child: AnimatedContainer(duration: const Duration(milliseconds:200),
      padding: const EdgeInsets.symmetric(horizontal:16, vertical:8),
      decoration: BoxDecoration(
        color: isActive ? AppColors.accent.withOpacity(0.12) : Colors.transparent,
        borderRadius: BorderRadius.circular(12)),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        CartBadge(count: badge,
          child: Icon(isActive?activeIcon:icon,
              color: isActive?AppColors.accent:AppColors.textLight, size:24)),
        const SizedBox(height:2),
        Text(label, style: GoogleFonts.jost(fontSize:11,
            fontWeight: isActive?FontWeight.w600:FontWeight.w400,
            color: isActive?AppColors.accent:AppColors.textLight)),
      ])),
  );
}
