import 'package:flutter/material.dart';
import 'package:pawfect_care/helper/navigation.dart';
import 'package:pawfect_care/views/pet_owner/shop/product_detail.dart';
import 'package:pawfect_care/views/pet_owner/shop/shop.dart';
import 'package:provider/provider.dart';
import 'package:pawfect_care/controllers/product_controller.dart';
import 'package:pawfect_care/services/wishlist_service.dart';
import 'package:pawfect_care/models/wishlist_model.dart';
import 'package:pawfect_care/models/product_model.dart';
import 'package:iconsax/iconsax.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';

class WishListScreenStream extends StatelessWidget {
  const WishListScreenStream({super.key});

  @override
  Widget build(BuildContext context) {
    final wishlistService = WishlistService();
    final productController = context.read<ProductController>();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'My Wishlist',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
      ),
      body: StreamBuilder<List<WishlistItem>>(
        stream: wishlistService.streamUserWishlist(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Theme.of(context).primaryColor
                    ),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Loading your wishlist...',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Iconsax.warning_2, size: 48, color: Colors.red),
                  SizedBox(height: 16),
                  Text(
                    'Error loading wishlist',
                    style: TextStyle(color: Colors.red, fontSize: 16),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Please try again later',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),
            );
          }

          final wishlistItems = snapshot.data ?? [];
          
          if (wishlistItems.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Iconsax.heart, size: 64, color: Colors.grey.shade400),
                  SizedBox(height: 16),
                  Text(
                    'Your wishlist is empty',
                    style: TextStyle(fontSize: 18, color: Colors.grey.shade600),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Start adding products you love!',
                    style: TextStyle(color: Colors.grey.shade500),
                  ),
                  SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () {
                      goTo(context, ShopScreen());
                    },
                    icon: Icon(Iconsax.shop, size: 18),
                    label: Text('Browse Products'),
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: wishlistItems.length,
            itemBuilder: (context, index) {
              final wishlistItem = wishlistItems[index];
              final product = productController.products.firstWhere(
                (product) => product.productId == wishlistItem.productId,
                orElse: () => Product(
                  productId: '',
                  name: 'Product not found',
                  description: '',
                  price: 0,
                  category: '',
                  imageUrl: '',
                  externalStoreLink: '',
                  createdAt: DateTime.now(),
                ),
              );

              return WishlistItemCard(
                product: product,
                wishlistItem: wishlistItem,
                onTap: () {
                  goTo(context, ProductDetailScreen(product: product));
                },
                onRemove: () {
                  wishlistService.removeFromWishlist(wishlistItem.wishlistId);
                },
              );
            },
          );
        },
      ),
    );
  }
}

class WishlistItemCard extends StatelessWidget {
  final Product product;
  final WishlistItem wishlistItem;
  final VoidCallback onRemove;
  final VoidCallback onTap;

  const WishlistItemCard({
    super.key,
    required this.product,
    required this.wishlistItem,
    required this.onRemove,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Product Image
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.grey.shade100,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: product.imageUrl.isNotEmpty 
                      ? CachedNetworkImage(
                          imageUrl: product.imageUrl,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Center(
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Theme.of(context).primaryColor
                              ),
                            ),
                          ),
                          errorWidget: (context, url, error) => Center(
                            child: Icon(
                              Iconsax.gallery_slash,
                              size: 24,
                              color: Colors.grey.shade400,
                            ),
                          ),
                        )
                      : Center(
                          child: Icon(
                            Iconsax.image,
                            size: 24,
                            color: Colors.grey.shade400,
                          ),
                        ),
                  ),
                ),
                
                const SizedBox(width: 16),
                
                // Product Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade800,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      
                      const SizedBox(height: 4),
                      
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Theme.of(context).primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          product.category,
                          style: TextStyle(
                            fontSize: 12,
                            color: Theme.of(context).primaryColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 8),
                      
                      Text(
                        '\$${product.price.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.green.shade700,
                        ),
                      ),
                      
                      const SizedBox(height: 8),
                      
                      Row(
                        children: [
                          Icon(Iconsax.calendar, size: 14, color: Colors.grey.shade500),
                          SizedBox(width: 4),
                          Text(
                            'Added ${_formatDate(wishlistItem.addedDate)}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                
                // Remove Button
                IconButton(
                  onPressed: onRemove,
                  icon: Icon(Iconsax.trash, color: Colors.red),
                  tooltip: 'Remove from wishlist',
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.red.shade50,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.inDays == 0) {
      return 'today';
    } else if (difference.inDays == 1) {
      return 'yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return DateFormat('MMM dd, yyyy').format(date);
    }
  }
}