// controllers/wishlist_controller.dart
import 'package:flutter/foundation.dart';
import 'package:pawfect_care/models/wishlist_model.dart';
import 'package:pawfect_care/services/wishlist_service.dart';

class WishlistController with ChangeNotifier {
  final WishlistService _wishlistService = WishlistService();
  
  // State variables
  List<WishlistItem> _wishlistItems = [];
  bool _isLoading = false;
  String _error = '';

  // Getters
  List<WishlistItem> get wishlistItems => _wishlistItems;
  bool get isLoading => _isLoading;
  String get error => _error;

  // Add product to wishlist
  Future<bool> addToWishlist(String productId) async {
    _setLoading(true);
    _error = '';

    try {
      await _wishlistService.addToWishlist(productId);
      _error = '';
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to add to wishlist: $e';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Remove product from wishlist
  Future<bool> removeFromWishlist(String wishlistId) async {
    _setLoading(true);
    _error = '';

    try {
      await _wishlistService.removeFromWishlist(wishlistId);
      _wishlistItems.removeWhere((item) => item.wishlistId == wishlistId);
      _error = '';
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to remove from wishlist: $e';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Remove product from wishlist by productId
  Future<bool> removeFromWishlistByProductId(String productId) async {
    _setLoading(true);
    _error = '';

    try {
      await _wishlistService.removeFromWishlistByProductId(productId);
      _wishlistItems.removeWhere((item) => item.productId == productId);
      _error = '';
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to remove from wishlist: $e';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Load user's wishlist
  Future<void> loadUserWishlist() async {
    _setLoading(true);
    _error = '';

    try {
      _wishlistItems = await _wishlistService.getUserWishlist();
      _error = '';
    } catch (e) {
      _error = 'Failed to load wishlist: $e';
      _wishlistItems = [];
    } finally {
      _setLoading(false);
    }
  }

  // Check if product is in wishlist
  Future<bool> isProductInWishlist(String productId) async {
    try {
      final item = await _wishlistService.isProductInWishlist(productId);
      return item != null;
    } catch (e) {
      return false;
    }
  }

  // Stream user's wishlist items
  Stream<List<WishlistItem>> streamUserWishlist() {
    return _wishlistService.streamUserWishlist();
  }

  // Stream to check if specific product is in wishlist
  Stream<bool> streamWishlistStatus(String productId) {
    return _wishlistService.streamWishlistStatus(productId)
        .map((item) => item != null);
  }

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