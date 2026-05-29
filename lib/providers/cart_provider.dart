import 'package:flutter/foundation.dart';
import '../models/cart_item.dart';
import '../models/product.dart';
import '../services/cart_service.dart';
import '../services/product_service.dart';

class CartProvider extends ChangeNotifier {
  final CartService _cartService;
  final ProductService _productService;

  List<CartItem> _items = [];
  bool _isLoading = false;
  String? _error;

  CartProvider(this._cartService, this._productService);

  List<CartItem> get items => List.unmodifiable(_items);
  bool get isLoading => _isLoading;
  String? get error => _error;

  int get itemCount => _items.fold(0, (sum, i) => sum + i.quantity);

  double get subtotal =>
      _items.fold(0.0, (sum, i) => sum + i.totalPrice);

  double get deliveryFee => subtotal > 150 ? 0 : 9.99;

  double get total => subtotal + deliveryFee;

  bool contains(String productId, String size, String color) =>
      _items.any((i) =>
          i.product.id == productId &&
          i.size == size &&
          i.color == color);

  // Load cart from Firestore
  Future<void> loadCart(String uid) async {
    _isLoading = true;
    notifyListeners();
    try {
      final rawItems = await _cartService.fetchCart(uid);
      final List<CartItem> loaded = [];

      for (final raw in rawItems) {
        final product =
            await _productService.fetchById(raw['productId'] as String);
        if (product != null) {
          loaded.add(CartItem(
            cartItemId: raw['id'] as String,
            product: product,
            size: raw['size'] as String? ?? '',
            color: raw['color'] as String? ?? '',
            quantity: raw['quantity'] as int? ?? 1,
          ));
        }
      }
      _items = loaded;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addItem(
    String uid,
    Product product,
    String size,
    String color, {
    int quantity = 1,
  }) async {
    await _cartService.addItem(
      uid: uid,
      product: product,
      size: size,
      color: color,
      quantity: quantity,
    );
    await loadCart(uid);
  }

  Future<void> removeItem(String uid, String cartItemId) async {
    await _cartService.removeItem(uid: uid, cartItemId: cartItemId);
    _items.removeWhere((i) => i.cartItemId == cartItemId);
    notifyListeners();
  }

  Future<void> updateQuantity(
      String uid, String cartItemId, int quantity) async {
    await _cartService.updateQuantity(
        uid: uid, cartItemId: cartItemId, quantity: quantity);
    if (quantity <= 0) {
      _items.removeWhere((i) => i.cartItemId == cartItemId);
    } else {
      final idx = _items.indexWhere((i) => i.cartItemId == cartItemId);
      if (idx >= 0) _items[idx].quantity = quantity;
    }
    notifyListeners();
  }

  Future<void> clearCart(String uid) async {
    await _cartService.clearCart(uid);
    _items = [];
    notifyListeners();
  }

  void clearLocal() {
    _items = [];
    notifyListeners();
  }
}
