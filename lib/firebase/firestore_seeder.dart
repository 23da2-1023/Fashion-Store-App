import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreSeeder {
  static final _db = FirebaseFirestore.instance;

  static Future<void> seed() async {
    final batch = _db.batch();
    for (final p in _products()) {
      final ref = _db.collection('products').doc(p['id'] as String);
      batch.set(ref, p);
    }
    await batch.commit();
  }

  static List<Map<String, dynamic>> _products() => [
    {
      'id': 'p001', 'name': 'Silk Drape Blouse', 'brand': 'ÉLITE',
      'description': 'A luxuriously soft silk-blend blouse with a fluid drape silhouette. Perfect for both evening events and casual chic styling.',
      'price': 89.99, 'originalPrice': 129.99, 'category': 'Tops',
      'imageUrl': 'https://images.unsplash.com/photo-1564257631407-4deb1f99d992?w=800&q=80',
      'additionalImages': ['https://images.unsplash.com/photo-1551163943-3f7253a97e78?w=800&q=80'],
      'sizes': ['XS','S','M','L','XL'], 'colors': ['Ivory','Blush','Sage'],
      'rating': 4.8, 'reviewCount': 124, 'isNew': false, 'isFeatured': true, 'stock': 15,
      'tags': ['silk','blouse','elegant'],
    },
    {
      'id': 'p002', 'name': 'Linen Wrap Top', 'brand': 'TERRA',
      'description': 'Crafted from premium Belgian linen, this wrap top offers breathable comfort with understated elegance.',
      'price': 64.99, 'originalPrice': null, 'category': 'Tops',
      'imageUrl': 'https://images.unsplash.com/photo-1467043237213-65f2da53396f?w=800&q=80',
      'additionalImages': [], 'sizes': ['XS','S','M','L'], 'colors': ['White','Tan','Terracotta'],
      'rating': 4.6, 'reviewCount': 87, 'isNew': true, 'isFeatured': false, 'stock': 22,
      'tags': ['linen','wrap','minimalist'],
    },
    {
      'id': 'p003', 'name': 'Midnight Velvet Dress', 'brand': 'NOIR',
      'description': 'Exquisite velvet midi dress with a fitted bodice and A-line skirt. The rich texture makes it an unforgettable statement piece.',
      'price': 189.99, 'originalPrice': 249.99, 'category': 'Dresses',
      'imageUrl': 'https://images.unsplash.com/photo-1595777457583-95e059d581b8?w=800&q=80',
      'additionalImages': [], 'sizes': ['XS','S','M','L','XL'],
      'colors': ['Midnight Blue','Emerald','Burgundy'],
      'rating': 4.9, 'reviewCount': 256, 'isNew': false, 'isFeatured': true, 'stock': 8,
      'tags': ['velvet','midi','formal'],
    },
    {
      'id': 'p004', 'name': 'Floral Maxi Dress', 'brand': 'BLOOM',
      'description': 'A flowing maxi dress adorned with a delicate floral print. The lightweight chiffon fabric moves beautifully.',
      'price': 114.99, 'originalPrice': null, 'category': 'Dresses',
      'imageUrl': 'https://images.unsplash.com/photo-1572804013427-4d7ca7268217?w=800&q=80',
      'additionalImages': [], 'sizes': ['XS','S','M','L'],
      'colors': ['Rose Garden','Meadow','Coastal'],
      'rating': 4.7, 'reviewCount': 198, 'isNew': true, 'isFeatured': true, 'stock': 12,
      'tags': ['floral','maxi','summer'],
    },
    {
      'id': 'p005', 'name': 'Slim Oxford Shirt', 'brand': 'CREST',
      'description': 'A refined Oxford-weave shirt tailored in a modern slim fit.',
      'price': 79.99, 'originalPrice': 99.99, 'category': 'Men',
      'imageUrl': 'https://images.unsplash.com/photo-1607345366928-199ea26cfe3e?w=800&q=80',
      'additionalImages': [], 'sizes': ['S','M','L','XL','XXL'],
      'colors': ['Sky Blue','White','Charcoal'],
      'rating': 4.5, 'reviewCount': 143, 'isNew': false, 'isFeatured': false, 'stock': 30,
      'tags': ['shirt','oxford','formal'],
    },
    {
      'id': 'p006', 'name': 'Tailored Chino Pants', 'brand': 'CREST',
      'description': 'Premium stretch-cotton chinos with a clean tapered leg.',
      'price': 94.99, 'originalPrice': null, 'category': 'Men',
      'imageUrl': 'https://images.unsplash.com/photo-1624378439575-d8705ad7ae80?w=800&q=80',
      'additionalImages': [], 'sizes': ['28','30','32','34','36'],
      'colors': ['Stone','Khaki','Navy'],
      'rating': 4.4, 'reviewCount': 89, 'isNew': false, 'isFeatured': false, 'stock': 25,
      'tags': ['chino','pants','casual'],
    },
    {
      'id': 'p007', 'name': 'Gold Chain Necklace', 'brand': 'AURUM',
      'description': 'An 18k gold-plated chain necklace with a classic link design.',
      'price': 44.99, 'originalPrice': 59.99, 'category': 'Accessories',
      'imageUrl': 'https://images.unsplash.com/photo-1611085583191-a3b181a88401?w=800&q=80',
      'additionalImages': [], 'sizes': ['One Size'],
      'colors': ['Gold','Rose Gold','Silver'],
      'rating': 4.8, 'reviewCount': 312, 'isNew': false, 'isFeatured': true, 'stock': 50,
      'tags': ['necklace','gold','jewelry'],
    },
    {
      'id': 'p008', 'name': 'Structured Tote Bag', 'brand': 'CRAFT',
      'description': 'A meticulously crafted structured tote in full-grain leather.',
      'price': 224.99, 'originalPrice': 299.99, 'category': 'Accessories',
      'imageUrl': 'https://images.unsplash.com/photo-1548036328-c9fa89d128fa?w=800&q=80',
      'additionalImages': [], 'sizes': ['One Size'],
      'colors': ['Camel','Black','Tan'],
      'rating': 4.9, 'reviewCount': 178, 'isNew': false, 'isFeatured': true, 'stock': 10,
      'tags': ['bag','leather','tote'],
    },
    {
      'id': 'p009', 'name': 'Cashmere Blend Coat', 'brand': 'ÉLITE',
      'description': 'A sumptuously soft cashmere-blend long coat with a clean modern silhouette.',
      'price': 349.99, 'originalPrice': 449.99, 'category': 'Outerwear',
      'imageUrl': 'https://images.unsplash.com/photo-1548624313-0396c75e4b1a?w=800&q=80',
      'additionalImages': [], 'sizes': ['XS','S','M','L','XL'],
      'colors': ['Camel','Charcoal','Cream'],
      'rating': 4.9, 'reviewCount': 89, 'isNew': false, 'isFeatured': true, 'stock': 6,
      'tags': ['coat','cashmere','winter'],
    },
    {
      'id': 'p010', 'name': 'Oversized Denim Jacket', 'brand': 'INDIGO',
      'description': 'A vintage-inspired oversized denim jacket in heavyweight cotton.',
      'price': 119.99, 'originalPrice': null, 'category': 'Outerwear',
      'imageUrl': 'https://images.unsplash.com/photo-1551537482-f2075a1d41f2?w=800&q=80',
      'additionalImages': [], 'sizes': ['XS','S','M','L','XL'],
      'colors': ['Mid Wash','Dark Wash','Light Wash'],
      'rating': 4.6, 'reviewCount': 134, 'isNew': true, 'isFeatured': false, 'stock': 18,
      'tags': ['denim','jacket','casual'],
    },
    {
      'id': 'p011', 'name': 'Leather Block Heels', 'brand': 'STRIDE',
      'description': 'Elegant block-heel pumps crafted from full-grain leather.',
      'price': 159.99, 'originalPrice': 199.99, 'category': 'Footwear',
      'imageUrl': 'https://images.unsplash.com/photo-1543163521-1bf539c55dd2?w=800&q=80',
      'additionalImages': [], 'sizes': ['5','6','7','8','9','10'],
      'colors': ['Black','Nude','Cognac'],
      'rating': 4.7, 'reviewCount': 201, 'isNew': false, 'isFeatured': false, 'stock': 14,
      'tags': ['heels','leather','formal'],
    },
    {
      'id': 'p012', 'name': 'Minimalist Sneakers', 'brand': 'STRIDE',
      'description': 'Clean, minimal low-top sneakers in premium tumbled leather.',
      'price': 129.99, 'originalPrice': null, 'category': 'Footwear',
      'imageUrl': 'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=800&q=80',
      'additionalImages': [], 'sizes': ['5','6','7','8','9','10','11'],
      'colors': ['White','Chalk','Bone'],
      'rating': 4.8, 'reviewCount': 445, 'isNew': true, 'isFeatured': true, 'stock': 20,
      'tags': ['sneakers','minimal','casual'],
    },
  ];
}
