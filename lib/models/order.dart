import 'package:cloud_firestore/cloud_firestore.dart';

enum OrderStatus { processing, shipped, delivered, cancelled }

class OrderItem {
  final String productId;
  final String productName;
  final String productBrand;
  final String productImageUrl;
  final double productPrice;
  final String size;
  final String color;
  final int quantity;

  OrderItem({
    required this.productId,
    required this.productName,
    required this.productBrand,
    required this.productImageUrl,
    required this.productPrice,
    required this.size,
    required this.color,
    required this.quantity,
  });

  double get totalPrice => productPrice * quantity;

  factory OrderItem.fromMap(Map<String, dynamic> map) => OrderItem(
        productId: map['productId'] ?? '',
        productName: map['productName'] ?? '',
        productBrand: map['productBrand'] ?? '',
        productImageUrl: map['productImageUrl'] ?? '',
        productPrice: (map['productPrice'] ?? 0).toDouble(),
        size: map['size'] ?? '',
        color: map['color'] ?? '',
        quantity: map['quantity'] ?? 1,
      );

  Map<String, dynamic> toMap() => {
        'productId': productId,
        'productName': productName,
        'productBrand': productBrand,
        'productImageUrl': productImageUrl,
        'productPrice': productPrice,
        'size': size,
        'color': color,
        'quantity': quantity,
      };
}

class Order {
  final String id;
  final String userId;
  final List<OrderItem> items;
  final double total;
  final double deliveryFee;
  final DateTime createdAt;
  final OrderStatus status;
  final String address;
  final String paymentMethod;

  Order({
    required this.id,
    required this.userId,
    required this.items,
    required this.total,
    required this.deliveryFee,
    required this.createdAt,
    required this.status,
    required this.address,
    required this.paymentMethod,
  });

  String get statusLabel {
    switch (status) {
      case OrderStatus.processing: return 'Processing';
      case OrderStatus.shipped:    return 'Shipped';
      case OrderStatus.delivered:  return 'Delivered';
      case OrderStatus.cancelled:  return 'Cancelled';
    }
  }

  factory Order.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Order(
      id: doc.id,
      userId: data['userId'] ?? '',
      items: (data['items'] as List<dynamic>? ?? [])
          .map((e) => OrderItem.fromMap(e as Map<String, dynamic>))
          .toList(),
      total: (data['total'] ?? 0).toDouble(),
      deliveryFee: (data['deliveryFee'] ?? 0).toDouble(),
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      status: _statusFromString(data['status'] ?? 'processing'),
      address: data['address'] ?? '',
      paymentMethod: data['paymentMethod'] ?? '',
    );
  }

  Map<String, dynamic> toFirestore() => {
        'userId': userId,
        'items': items.map((e) => e.toMap()).toList(),
        'total': total,
        'deliveryFee': deliveryFee,
        'createdAt': Timestamp.fromDate(createdAt),
        'status': status.name,
        'address': address,
        'paymentMethod': paymentMethod,
      };

  static OrderStatus _statusFromString(String s) {
    switch (s) {
      case 'shipped':   return OrderStatus.shipped;
      case 'delivered': return OrderStatus.delivered;
      case 'cancelled': return OrderStatus.cancelled;
      default:          return OrderStatus.processing;
    }
  }
}
