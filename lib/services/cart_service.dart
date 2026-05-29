import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product.dart';

class CartService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference _cartCol(String uid) =>
      _db.collection('users').doc(uid).collection('cart');

  // Real-time cart stream
  Stream<List<Map<String, dynamic>>> cartStream(String uid) {
    return _cartCol(uid).snapshots().map((snap) =>
        snap.docs.map((d) => {'id': d.id, ...d.data() as Map<String, dynamic>}).toList());
  }

  // Add or update item
  Future<void> addItem({
    required String uid,
    required Product product,
    required String size,
    required String color,
    int quantity = 1,
  }) async {
    final key = '${product.id}_${size}_$color';
    final docRef = _cartCol(uid).doc(key);
    final doc = await docRef.get();

    if (doc.exists) {
      final current = (doc.data() as Map<String, dynamic>)['quantity'] ?? 0;
      await docRef.update({'quantity': current + quantity});
    } else {
      await docRef.set({
        'productId': product.id,
        'productName': product.name,
        'productBrand': product.brand,
        'productImageUrl': product.imageUrl,
        'productPrice': product.price,
        'size': size,
        'color': color,
        'quantity': quantity,
        'addedAt': FieldValue.serverTimestamp(),
      });
    }
  }

  // Remove item
  Future<void> removeItem({
    required String uid,
    required String cartItemId,
  }) async {
    await _cartCol(uid).doc(cartItemId).delete();
  }

  // Update quantity
  Future<void> updateQuantity({
    required String uid,
    required String cartItemId,
    required int quantity,
  }) async {
    if (quantity <= 0) {
      await removeItem(uid: uid, cartItemId: cartItemId);
    } else {
      await _cartCol(uid).doc(cartItemId).update({'quantity': quantity});
    }
  }

  // Clear entire cart
  Future<void> clearCart(String uid) async {
    final snap = await _cartCol(uid).get();
    final batch = _db.batch();
    for (final doc in snap.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  // Fetch cart once
  Future<List<Map<String, dynamic>>> fetchCart(String uid) async {
    final snap = await _cartCol(uid).orderBy('addedAt').get();
    return snap.docs
        .map((d) => {'id': d.id, ...d.data() as Map<String, dynamic>})
        .toList();
  }
}
