import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/order_provider.dart';
import 'providers/product_provider.dart';
import 'providers/wishlist_provider.dart';
import 'services/auth_service.dart';
import 'services/cart_service.dart';
import 'services/order_service.dart';
import 'services/product_service.dart';
import 'utils/app_theme.dart';
import 'utils/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));

  runApp(const StyleHubApp());
}

class StyleHubApp extends StatelessWidget {
  const StyleHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    final authService    = AuthService();
    final productService = ProductService();
    final cartService    = CartService();
    final orderService   = OrderService();

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider(authService)),
        ChangeNotifierProvider(create: (_) => ProductProvider(productService)..init()),
        ChangeNotifierProvider(create: (_) => CartProvider(cartService, productService)),
        ChangeNotifierProvider(create: (_) => WishlistProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider(orderService)),
      ],
      child: _AppWithAuthWatcher(),
    );
  }
}

class _AppWithAuthWatcher extends StatefulWidget {
  @override
  State<_AppWithAuthWatcher> createState() => _AppWithAuthWatcherState();
}

class _AppWithAuthWatcherState extends State<_AppWithAuthWatcher> {
  String? _lastUid;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final auth = context.watch<AuthProvider>();

    if (auth.isAuthenticated && auth.uid.isNotEmpty && auth.uid != _lastUid) {
      _lastUid = auth.uid;
      context.read<CartProvider>().loadCart(auth.uid);
      context.read<OrderProvider>().loadOrders(auth.uid);
    } else if (!auth.isAuthenticated && _lastUid != null) {
      _lastUid = null;
      context.read<CartProvider>().clearLocal();
      context.read<OrderProvider>().clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'The Style Hub',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      initialRoute: AppRouter.splash,
      onGenerateRoute: AppRouter.generateRoute,
    );
  }
}