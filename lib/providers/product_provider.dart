import 'package:flutter/foundation.dart';
import 'package:order_up/models/product_model.dart';
import 'package:order_up/services/product_service.dart';

class ProductProvider with ChangeNotifier {
  final ProductService _productService = ProductService();

  List<ProductModel> _products = [];
  List<ProductModel> _popularProducts = [];
  List<String> _categories = [];
  List<String> _configuredCategories = [];
  String _selectedCategory = 'All';
  bool _isLoading = false;

  List<ProductModel> get allProducts => List.unmodifiable(_products);
  List<ProductModel> get products =>
      filterByCategory(_products, _selectedCategory);
  List<ProductModel> get popularProducts {
    if (_selectedCategory.trim().toLowerCase() == 'all') {
      return List.unmodifiable(_popularProducts);
    }
    return filterByCategory(_products, _selectedCategory);
  }

  List<String> get categories => List.unmodifiable(_categories);
  String get selectedCategory => _selectedCategory;
  bool get isLoading => _isLoading;

  static List<ProductModel> filterByCategory(
    List<ProductModel> products,
    String category,
  ) {
    final normalizedCategory = category.trim().toLowerCase();
    if (normalizedCategory == 'all') return List.unmodifiable(products);

    return products
        .where(
          (product) =>
              product.category.trim().toLowerCase() == normalizedCategory,
        )
        .toList();
  }

  static List<String> mergeCategories(
    List<String> configuredCategories,
    List<ProductModel> products,
  ) {
    final categories = <String>[];
    final seen = <String>{};

    void addCategory(String value) {
      final category = value.trim();
      final normalized = category.toLowerCase();
      if (category.isNotEmpty && normalized != 'all' && seen.add(normalized)) {
        categories.add(category);
      }
    }

    for (final category in configuredCategories) {
      addCategory(category);
    }

    final productCategories =
        products
            .map((product) => product.category.trim())
            .where((category) => category.isNotEmpty)
            .toSet()
            .toList()
          ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    for (final category in productCategories) {
      addCategory(category);
    }

    return ['All', ...categories];
  }

  void _refreshCategories() {
    _categories = mergeCategories(_configuredCategories, _products);
  }

  ProductProvider() {
    _loadData();
  }

  void _loadData() {
    _isLoading = true;
    notifyListeners();

    _productService.getProducts().listen((products) {
      _products = products;
      _refreshCategories();
      _isLoading = false;
      notifyListeners();
    });

    _productService.getPopularProducts().listen((products) {
      _popularProducts = products;
      notifyListeners();
    });

    _productService.getCategories().listen((categories) {
      _configuredCategories = categories;
      _refreshCategories();
      notifyListeners();
    });
  }

  void setSelectedCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  Future<ProductModel?> getProductById(String id) async {
    return await _productService.getProductById(id);
  }
}
