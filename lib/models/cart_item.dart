import 'package:cloud_firestore/cloud_firestore.dart';
import 'product.dart';

class CartItem {
  final String cartItemId;
  final Product product;
  final String size;
  final String color;
  int quantity;

  CartItem({
    required this.cartItemId,
    required this.product,
    required this.size,
    required this.color,
    this.quantity = 1,
  });

  double get totalPrice => product.price * quantity;

  String get uniqueKey => '${product.id}_${size}_$color';

  Map<String, dynamic> toFirestore() => {
        'productId': product.id,
        'productName': product.name,
        'productBrand': product.brand,
        'productImageUrl': product.imageUrl,
        'productPrice': product.price,
        'size': size,
        'color': color,
        'quantity': quantity,
      };

  factory CartItem.fromFirestore(
      DocumentSnapshot doc, Product product) {
    final data = doc.data() as Map<String, dynamic>;
    return CartItem(
      cartItemId: doc.id,
      product: product,
      size: data['size'] ?? '',
      color: data['color'] ?? '',
      quantity: data['quantity'] ?? 1,
    );
  }
}
