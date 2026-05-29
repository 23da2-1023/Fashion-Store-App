import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../services/product_service.dart';

class ProductProvider extends ChangeNotifier {
  final ProductService _service;

  List<Product> _all = [];
  List<Product> _filtered = [];
  List<String> _categories = ['All'];
  String _selectedCategory = 'All';
  String _searchQuery = '';
  String _sortBy = 'Featured';
  bool _isLoading = false;
  String? _error;

  ProductProvider(this._service);

  List<Product> get products => _filtered;
  List<Product> get featuredProducts =>
      _all.where((p) => p.isFeatured).toList();
  List<String> get categories => _categories;
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  String get sortBy => _sortBy;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> init() async {
    _isLoading = true;
    notifyListeners();
    try {
      _all = await _service.fetchAll();
      _categories = await _service.fetchCategories();
      _applyFilters();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setCategory(String category) {
    _selectedCategory = category;
    _applyFilters();
  }

  void setSearch(String query) {
    _searchQuery = query;
    _applyFilters();
  }

  void setSortBy(String sort) {
    _sortBy = sort;
    _applyFilters();
  }

  void _applyFilters() {
    var list = List<Product>.from(_all);

    // Category filter
    if (_selectedCategory != 'All') {
      list = list.where((p) => p.category == _selectedCategory).toList();
    }

    // Search filter
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      list = list.where((p) =>
          p.name.toLowerCase().contains(q) ||
          p.brand.toLowerCase().contains(q) ||
          p.category.toLowerCase().contains(q) ||
          p.tags.any((t) => t.toLowerCase().contains(q))).toList();
    }

    // Sort
    switch (_sortBy) {
      case 'Price: Low to High':
        list.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'Price: High to Low':
        list.sort((a, b) => b.price.compareTo(a.price));
        break;
      case 'Best Rating':
        list.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case 'Newest':
        list = [...list.where((p) => p.isNew), ...list.where((p) => !p.isNew)];
        break;
    }

    _filtered = list;
    notifyListeners();
  }

  Future<void> refresh() => init();
}
