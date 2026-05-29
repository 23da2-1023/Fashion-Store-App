import 'package:cloud_firestore/cloud_firestore.dart';

class Product {
  final String id;
  final String name;
  final String brand;
  final String description;
  final double price;
  final double? originalPrice;
  final String category;
  final String imageUrl;
  final List<String> additionalImages;
  final List<String> sizes;
  final List<String> colors;
  final double rating;
  final int reviewCount;
  final bool isNew;
  final bool isFeatured;
  final int stock;
  final List<String> tags;

  Product({
    required this.id,
    required this.name,
    required this.brand,
    required this.description,
    required this.price,
    this.originalPrice,
    required this.category,
    required this.imageUrl,
    this.additionalImages = const [],
    this.sizes = const [],
    this.colors = const [],
    this.rating = 0,
    this.reviewCount = 0,
    this.isNew = false,
    this.isFeatured = false,
    this.stock = 0,
    this.tags = const [],
  });

  factory Product.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Product(
      id: doc.id,
      name: data['name'] ?? '',
      brand: data['brand'] ?? '',
      description: data['description'] ?? '',
      price: (data['price'] ?? 0).toDouble(),
      originalPrice: data['originalPrice'] != null
          ? (data['originalPrice']).toDouble()
          : null,
      category: data['category'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      additionalImages:
          List<String>.from(data['additionalImages'] ?? []),
      sizes: List<String>.from(data['sizes'] ?? []),
      colors: List<String>.from(data['colors'] ?? []),
      rating: (data['rating'] ?? 0).toDouble(),
      reviewCount: data['reviewCount'] ?? 0,
      isNew: data['isNew'] ?? false,
      isFeatured: data['isFeatured'] ?? false,
      stock: data['stock'] ?? 0,
      tags: List<String>.from(data['tags'] ?? []),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'name': name,
        'brand': brand,
        'description': description,
        'price': price,
        'originalPrice': originalPrice,
        'category': category,
        'imageUrl': imageUrl,
        'additionalImages': additionalImages,
        'sizes': sizes,
        'colors': colors,
        'rating': rating,
        'reviewCount': reviewCount,
        'isNew': isNew,
        'isFeatured': isFeatured,
        'stock': stock,
        'tags': tags,
      };

  double get discountPercent {
    if (originalPrice == null || originalPrice! <= price) return 0;
    return ((originalPrice! - price) / originalPrice! * 100).roundToDouble();
  }

  bool get hasDiscount => originalPrice != null && originalPrice! > price;
}
