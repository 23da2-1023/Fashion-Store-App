import 'package:flutter/material.dart';
import '../models/product.dart';
import '../screens/splash_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/main_navigation.dart';
import '../screens/product/product_listing_screen.dart';
import '../screens/product/product_details_screen.dart';
import '../screens/cart/cart_screen.dart';
import '../screens/checkout/checkout_screen.dart';
import '../screens/checkout/checkout_payment_screen.dart';
import '../screens/checkout/checkout_review_screen.dart';
import '../screens/wishlist/wishlist_screen.dart';
import '../screens/search_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/profile/edit_profile_screen.dart';
import '../screens/profile/change_password_screen.dart';
import '../screens/profile/orders_screen.dart';
import '../screens/profile/settings_screen.dart';
import '../screens/profile/help_screen.dart';

class AppRouter {
  static const String splash         = '/';
  static const String login          = '/login';
  static const String register       = '/register';
  static const String home           = '/home';
  static const String productListing = '/products';
  static const String productDetails = '/product-details';
  static const String cart           = '/cart';
  static const String checkout       = '/checkout';
  static const String checkoutPay    = '/checkout/payment';
  static const String checkoutReview = '/checkout/review';
  static const String wishlist       = '/wishlist';
  static const String search         = '/search';
  static const String profile        = '/profile';
  static const String editProfile    = '/edit-profile';
  static const String changePassword = '/change-password';
  static const String orders         = '/orders';
  static const String settings       = '/settings';
  static const String help           = '/help';

  static Route<dynamic> generateRoute(RouteSettings s) {
    switch (s.name) {
      case splash:         return _fade(const SplashScreen());
      case login:          return _slide(const LoginScreen());
      case register:       return _up(const RegisterScreen());
      case home:           return _fade(const MainNavigation());
      case productListing: return _up(ProductListingScreen(category: s.arguments as String? ?? 'All'));
      case productDetails: return _up(ProductDetailsScreen(product: s.arguments as Product));
      case cart:           return _up(const CartScreen());
      case checkout:       return _up(const CheckoutScreen());
      case checkoutPay: {
        final a = s.arguments as Map<String,dynamic>;
        return _up(CheckoutPaymentScreen(
            deliveryFee: a['deliveryFee'] as double,
            address: a['address'] as String));
      }
      case checkoutReview: {
        final a = s.arguments as Map<String,dynamic>;
        return _up(CheckoutReviewScreen(
            deliveryFee: a['deliveryFee'] as double,
            address: a['address'] as String,
            paymentMethod: a['paymentMethod'] as String));
      }
      case wishlist:       return _up(const WishlistScreen());
      case search:         return _up(const SearchScreen());
      case profile:        return _slide(const ProfileScreen());
      case editProfile:    return _up(const EditProfileScreen());
      case changePassword: return _up(const ChangePasswordScreen());
      case orders:         return _up(const OrdersScreen());
      case AppRouter.settings: return _up(const SettingsScreen());
      case help:           return _up(const HelpScreen());
      default:             return _fade(const SplashScreen());
    }
  }

  static PageRouteBuilder _fade(Widget p) => PageRouteBuilder(
    pageBuilder:(_,__,___)=>p,
    transitionsBuilder:(_,a,__,child)=>FadeTransition(opacity:a,child:child),
    transitionDuration: const Duration(milliseconds:300));

  static PageRouteBuilder _slide(Widget p) => PageRouteBuilder(
    pageBuilder:(_,__,___)=>p,
    transitionsBuilder:(_,a,__,child)=>SlideTransition(
      position:Tween(begin: const Offset(1,0),end:Offset.zero)
          .chain(CurveTween(curve:Curves.easeOutCubic)).animate(a),child:child),
    transitionDuration: const Duration(milliseconds:320));

  static PageRouteBuilder _up(Widget p) => PageRouteBuilder(
    pageBuilder:(_,__,___)=>p,
    transitionsBuilder:(_,a,__,child)=>FadeTransition(opacity:a,
      child:SlideTransition(position:Tween(begin: const Offset(0,0.08),end:Offset.zero)
          .chain(CurveTween(curve:Curves.easeOutCubic)).animate(a),child:child)),
    transitionDuration: const Duration(milliseconds:320));
}
