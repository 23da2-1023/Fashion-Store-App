import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/order.dart' as model;
import '../models/cart_item.dart';

class OrderService {
  final CollectionReference _col;

  OrderService() : _col = FirebaseFirestore.instance.collection('orders');

  Future<model.Order> placeOrder({
    required String uid,
    required List<CartItem> cartItems,
    required double total,
    required double deliveryFee,
    required String address,
    required String paymentMethod,
  }) async {
    final orderItems = cartItems
        .map((item) => model.OrderItem(
              productId: item.product.id,
              productName: item.product.name,
              productBrand: item.product.brand,
              productImageUrl: item.product.imageUrl,
              productPrice: item.product.price,
              size: item.size,
              color: item.color,
              quantity: item.quantity,
            ))
        .toList();

    final order = model.Order(
      id: '',
      userId: uid,
      items: orderItems,
      total: total,
      deliveryFee: deliveryFee,
      createdAt: DateTime.now(),
      status: model.OrderStatus.processing,
      address: address,
      paymentMethod: paymentMethod,
    );

    final docRef = await _col.add(order.toFirestore());

    return model.Order(
      id: docRef.id,
      userId: uid,
      items: orderItems,
      total: total,
      deliveryFee: deliveryFee,
      createdAt: order.createdAt,
      status: model.OrderStatus.processing,
      address: address,
      paymentMethod: paymentMethod,
    );
  }

  Stream<List<model.Order>> ordersStream(String uid) {
    return _col
        .where('userId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => model.Order.fromFirestore(d)).toList());
  }

  Future<List<model.Order>> fetchUserOrders(String uid) async {
    final snap = await _col
        .where('userId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .get();
    return snap.docs.map((d) => model.Order.fromFirestore(d)).toList();
  }
}