// controllers/product_controller.dart
import 'package:flutter/foundation.dart';
import 'package:pawfect_care/models/product_model.dart';
import 'package:pawfect_care/services/product_service.dart';

class ProductController with ChangeNotifier {
  final ProductService _productService = ProductService();
  
  // State variables
  List<Product> _products = [];
  bool _isLoading = false;
  String _error = '';
  List<Product> _featuredProducts = [];

  // Getters
  List<Product> get products => _products;
  bool get isLoading => _isLoading;
  String get error => _error;
  List<Product> get featuredProducts => _featuredProducts;

  // Load all products
  Future<void> loadAllProducts() async {
    _setLoading(true);
    _error = '';

    try {
      _products = await _productService.getAllProducts();
      _error = '';
    } catch (e) {
      _error = 'Failed to load products: $e';
      _products = [];
    } finally {
      _setLoading(false);
    }
  }

  // Load products by category
  Future<void> loadProductsByCategory(String category) async {
    _setLoading(true);
    _error = '';

    try {
      _products = await _productService.getProductsByCategory(category);
      _error = '';
    } catch (e) {
      _error = 'Failed to load products: $e';
      _products = [];
    } finally {
      _setLoading(false);
    }
  }

  // Load featured products (popular ones)
  Future<void> loadFeaturedProducts({int limit = 4}) async {
    _setLoading(true);
    _error = '';

    try {
      _featuredProducts = await _productService.getPopularProducts(limit: limit);
      _error = '';
    } catch (e) {
      print(e.toString());
      _error = 'Failed to load featured products: $e';
      _featuredProducts = [];
    } finally {
      _setLoading(false);
    }
  }

  // Stream products for real-time updates
  Stream<List<Product>> streamAllProducts() {
    return _productService.streamAllProducts();
  }

  // Stream products by category
  Stream<List<Product>> streamProductsByCategory(String category) {
    return _productService.streamProductsByCategory(category);
  }

  // Get products by category
  List<Product> getProductsByCategory(String category) {
    return _products.where((product) => product.category == category).toList();
  }

  // Get food products
  List<Product> get foodProducts => getProductsByCategory('Food');

  // Get grooming products
  List<Product> get groomingProducts => getProductsByCategory('Grooming');

  // Get toys products
  List<Product> get toysProducts => getProductsByCategory('Toys');

  // Get health products
  List<Product> get healthProducts => getProductsByCategory('Health');

  // Clear error
  void clearError() {
    _error = '';
    notifyListeners();
  }

  // Helper method to set loading state
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
}