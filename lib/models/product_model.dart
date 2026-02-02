import 'package:cloud_firestore/cloud_firestore.dart';

class Product {
  final String productId;
  final String name;
  final String description;
  final double price;
  final String category; // Food, Grooming, Toys, Health
  final String imageUrl;
  final String externalStoreLink;
  final int popularity;
  final DateTime createdAt;

  Product({
    required this.productId,
    required this.name,
    required this.description,
    required this.price,
    required this.category,
    required this.imageUrl,
    required this.externalStoreLink,
    this.popularity = 0,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'name': name,
      'description': description,
      'price': price,
      'category': category,
      'imageUrl': imageUrl,
      'externalStoreLink': externalStoreLink,
      'popularity': popularity,
      // Save as Firestore Timestamp
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    DateTime createdAt;

    if (map['createdAt'] is Timestamp) {
      createdAt = (map['createdAt'] as Timestamp).toDate();
    } else if (map['createdAt'] is int) {
      createdAt = DateTime.fromMillisecondsSinceEpoch(map['createdAt']);
    } else {
      createdAt = DateTime.now();
    }

    return Product(
      productId: map['productId'] ?? '',
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      category: map['category'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      externalStoreLink: map['externalStoreLink'] ?? '',
      popularity: (map['popularity'] ?? 0).toInt(),
      createdAt: createdAt,
    );
  }
}
