import 'package:flutter/foundation.dart';
import '../models/order.dart' as model;
import '../models/cart_item.dart';
import '../services/order_service.dart';

class OrderProvider extends ChangeNotifier {
  final OrderService _service;

  List<model.Order> _orders = [];
  bool _isLoading = false;
  String? _error;

  OrderProvider(this._service);

  List<model.Order> get orders => List.unmodifiable(_orders);
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get count => _orders.length;

  List<model.Order> getByStatus(model.OrderStatus status) =>
      _orders.where((o) => o.status == status).toList();

  Future<void> loadOrders(String uid) async {
    _isLoading = true;
    notifyListeners();
    try {
      _orders = await _service.fetchUserOrders(uid);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<model.Order?> placeOrder({
    required String uid,
    required List<CartItem> cartItems,
    required double total,
    required double deliveryFee,
    required String address,
    required String paymentMethod,
  }) async {
    try {
      final order = await _service.placeOrder(
        uid: uid,
        cartItems: cartItems,
        total: total,
        deliveryFee: deliveryFee,
        address: address,
        paymentMethod: paymentMethod,
      );
      _orders.insert(0, order);
      notifyListeners();
      return order;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  void clear() {
    _orders = [];
    notifyListeners();
  }
}