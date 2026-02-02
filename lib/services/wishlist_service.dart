// services/wishlist_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:pawfect_care/models/wishlist_model.dart';

class WishlistService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final String _collectionName = 'wishlist';

  // Add product to wishlist
  Future<String> addToWishlist(String productId) async {
    try {
      final userId = _auth.currentUser!.uid;
      final docRef = await _firestore.collection(_collectionName).add({
        'userId': userId,
        'productId': productId,
        'addedDate': DateTime.now().millisecondsSinceEpoch,
      });
      
      await _firestore.collection(_collectionName).doc(docRef.id).update({
        'wishlistId': docRef.id,
      });
      
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to add to wishlist: $e');
    }
  }

  // Remove product from wishlist
  Future<void> removeFromWishlist(String wishlistId) async {
    try {
      await _firestore.collection(_collectionName).doc(wishlistId).delete();
    } catch (e) {
      throw Exception('Failed to remove from wishlist: $e');
    }
  }

  // Get user's wishlist items
  Future<List<WishlistItem>> getUserWishlist() async {
    try {
      final userId = _auth.currentUser!.uid;
      final querySnapshot = await _firestore
          .collection(_collectionName)
          .where('userId', isEqualTo: userId)
          .orderBy('addedDate', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => WishlistItem.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Failed to get wishlist: $e');
    }
  }

  // Check if product is in wishlist
  Future<WishlistItem?> isProductInWishlist(String productId) async {
    try {
      final userId = _auth.currentUser!.uid;
      final querySnapshot = await _firestore
          .collection(_collectionName)
          .where('userId', isEqualTo: userId)
          .where('productId', isEqualTo: productId)
          .limit(1)
          .get();

      if (querySnapshot.docs.isEmpty) return null;
      
      return WishlistItem.fromMap(querySnapshot.docs.first.data());
    } catch (e) {
      throw Exception('Failed to check wishlist: $e');
    }
  }

  // Stream user's wishlist items
  Stream<List<WishlistItem>> streamUserWishlist() {
    final userId = _auth.currentUser!.uid;
    return _firestore
        .collection(_collectionName)
        .where('userId', isEqualTo: userId)
        .orderBy('addedDate', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => WishlistItem.fromMap(doc.data()))
            .toList());
  }

  // Stream to check if specific product is in wishlist
  Stream<WishlistItem?> streamWishlistStatus(String productId) {
    final userId = _auth.currentUser!.uid;
    return _firestore
        .collection(_collectionName)
        .where('userId', isEqualTo: userId)
        .where('productId', isEqualTo: productId)
        .limit(1)
        .snapshots()
        .map((snapshot) {
          if (snapshot.docs.isEmpty) return null;
          return WishlistItem.fromMap(snapshot.docs.first.data());
        });
  }

  // Remove product from wishlist by productId
  Future<void> removeFromWishlistByProductId(String productId) async {
    try {
      final userId = _auth.currentUser!.uid;
      final querySnapshot = await _firestore
          .collection(_collectionName)
          .where('userId', isEqualTo: userId)
          .where('productId', isEqualTo: productId)
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        await _firestore.collection(_collectionName).doc(querySnapshot.docs.first.id).delete();
      }
    } catch (e) {
      throw Exception('Failed to remove from wishlist: $e');
    }
  }
}