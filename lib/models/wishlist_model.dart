class WishlistItem {
  final String wishlistId;
  final String userId;
  final String productId;
  final DateTime addedDate;

  WishlistItem({
    required this.wishlistId,
    required this.userId,
    required this.productId,
    required this.addedDate,
  });

  Map<String, dynamic> toMap() {
    return {
      'wishlistId': wishlistId,
      'userId': userId,
      'productId': productId,
      'addedDate': addedDate.millisecondsSinceEpoch,
    };
  }

  factory WishlistItem.fromMap(Map<String, dynamic> map) {
    return WishlistItem(
      wishlistId: map['wishlistId'] ?? '',
      userId: map['userId'] ?? '',
      productId: map['productId'] ?? '',
      addedDate: DateTime.fromMillisecondsSinceEpoch(map['addedDate'] ?? 0),
    );
  }
}