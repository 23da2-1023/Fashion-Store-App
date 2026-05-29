import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product.dart';

class ProductService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final CollectionReference _col;

  ProductService() : _col = FirebaseFirestore.instance.collection('products');

  // One-time seed — runs only if products collection is empty
  Future<void> seedProducts(List<Product> products) async {
    final batch = _db.batch();
    for (final product in products) {
      final ref = _col.doc(product.id);
      batch.set(ref, product.toFirestore());
    }
    await batch.commit();
  }

  // Fetch all products (real-time stream)
  Stream<List<Product>> productsStream() {
    return _col
        .orderBy('isFeatured', descending: true)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => Product.fromFirestore(d)).toList());
  }

  // Fetch all products (one-time)
  Future<List<Product>> fetchAll() async {
    final snap = await _col.get();
    return snap.docs.map((d) => Product.fromFirestore(d)).toList();
  }

  // Fetch by category
  Future<List<Product>> fetchByCategory(String category) async {
    if (category == 'All') return fetchAll();
    final snap =
        await _col.where('category', isEqualTo: category).get();
    return snap.docs.map((d) => Product.fromFirestore(d)).toList();
  }

  // Fetch featured products
  Future<List<Product>> fetchFeatured() async {
    final snap = await _col
        .where('isFeatured', isEqualTo: true)
        .limit(6)
        .get();
    return snap.docs.map((d) => Product.fromFirestore(d)).toList();
  }

  // Fetch single product
  Future<Product?> fetchById(String id) async {
    final doc = await _col.doc(id).get();
    if (!doc.exists) return null;
    return Product.fromFirestore(doc);
  }

  // Search products by name (client-side filter)
  Future<List<Product>> search(String query) async {
    final all = await fetchAll();
    final q = query.toLowerCase();
    return all.where((p) {
      return p.name.toLowerCase().contains(q) ||
          p.brand.toLowerCase().contains(q) ||
          p.category.toLowerCase().contains(q) ||
          p.tags.any((t) => t.toLowerCase().contains(q));
    }).toList();
  }

  // Fetch unique categories from Firestore
  Future<List<String>> fetchCategories() async {
    final snap = await _col.get();
    final cats = snap.docs
        .map((d) => (d.data() as Map<String, dynamic>)['category'] as String)
        .toSet()
        .toList();
    cats.sort();
    return ['All', ...cats];
  }
}