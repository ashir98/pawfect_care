// views/pet_owner/shop_screen.dart
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:pawfect_care/core/theme.dart';
import 'package:pawfect_care/helper/navigation.dart';
import 'package:pawfect_care/views/pet_owner/shop/product_detail.dart';
import 'package:pawfect_care/widgets/cards/product_card.dart';
import 'package:provider/provider.dart';
import 'package:pawfect_care/controllers/product_controller.dart';
import 'package:pawfect_care/models/product_model.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:iconsax/iconsax.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  String _searchQuery = '';
  String _sortOption = 'Newest';
  String _selectedCategory = 'All';

  final List<String> _categories = [
    'All',
    'Food',
    'Grooming',
    'Toys',
    'Health',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ProductController>(context, listen: false).loadAllProducts();
    });
  }

  @override
  Widget build(BuildContext context) {
    var productController = Provider.of<ProductController>(context);
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    List<Product> filteredProducts = productController.products.where((p) {
      final matchesSearch = p.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          p.description.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesCategory =
          _selectedCategory == 'All' || p.category == _selectedCategory;
      return matchesSearch && matchesCategory;
    }).toList();

    // Apply sorting
    switch (_sortOption) {
      case 'Price: Low to High':
        filteredProducts.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'Price: High to Low':
        filteredProducts.sort((a, b) => b.price.compareTo(a.price));
        break;
      case 'Popularity':
        filteredProducts.sort((a, b) => b.popularity.compareTo(a.popularity));
        break;
      default:
        filteredProducts.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }

    return Scaffold(
      backgroundColor: isDarkMode ? Colors.grey.shade900 : Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Pet Shop',
          style: TextStyle(
            color:AppTheme.primaryColor,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Iconsax.filter, color: Theme.of(context).primaryColor),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                builder: (context) {
                  return Container(
                    padding: EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Sort By',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 15),
                        ...['Newest', 'Price: Low to High', 'Price: High to Low', 'Popularity']
                            .map((option) => ListTile(
                                  leading: Icon(
                                    _sortOption == option ? Iconsax.toggle_on_circle5: Iconsax.toggle_on_circle,
                                    color: _sortOption == option ? Theme.of(context).primaryColor : Colors.grey,
                                  ),
                                  title: Text(option),
                                  onTap: () {
                                    setState(() {
                                      _sortOption = option;
                                    });
                                    Navigator.pop(context);
                                  },
                                ))
                            ,
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // 🔍 Search bar
          Container(
            margin: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDarkMode ? Colors.grey.shade800 : Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search for pet products...',
                prefixIcon: Icon(Iconsax.search_normal, color: Colors.grey),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
              onChanged: (val) {
                setState(() {
                  _searchQuery = val;
                });
              },
            ),
          ),

          // 🏷️ Category filter
          SizedBox(
            height: 50,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final category = _categories[index];
                final isSelected = _selectedCategory == category;
                return FilterChip(
                  label: Text(
                    category,
                    style: TextStyle(
                      color: isSelected ? Colors.white : Theme.of(context).primaryColor,
                    ),
                  ),
                  selected: isSelected,
                  onSelected: (_) {
                    setState(() {
                      _selectedCategory = category;
                    });
                  },
                  backgroundColor: isDarkMode ? Colors.grey.shade800 : Colors.grey.shade100,
                  selectedColor: Theme.of(context).primaryColor,
                  checkmarkColor: Colors.white,
                  shape: StadiumBorder(
                    side: BorderSide(
                      color: isSelected ? Colors.transparent : Theme.of(context).primaryColor,
                      width: 1,
                    ),
                  ),
                );
              },
            ),
          ),

          SizedBox(height: 16),

          // Results count and sort indicator
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${filteredProducts.length} products found',
                  style: TextStyle(
                    color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600,
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      builder: (context) {
                        return Container(
                          padding: EdgeInsets.all(20),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Sort By',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 15),
                              ...['Newest', 'Price: Low to High', 'Price: High to Low', 'Popularity']
                                  .map((option) => ListTile(
                                        leading: Icon(
                                          _sortOption == option ? Iconsax.toggle_on_circle5: Iconsax.toggle_on_circle,
                                          color: _sortOption == option ? Theme.of(context).primaryColor : Colors.grey,
                                        ),
                                        title: Text(option),
                                        onTap: () {
                                          setState(() {
                                            _sortOption = option;
                                          });
                                          Navigator.pop(context);
                                        },
                                      ))
                                  ,
                            ],
                          ),
                        );
                      },
                    );
                  },
                  child: Row(
                    children: [
                      Text(
                        _sortOption,
                        style: TextStyle(
                          color: Theme.of(context).primaryColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(Iconsax.arrow_down_1, size: 16, color: Theme.of(context).primaryColor),
                    ],
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 16),

          // 🛍️ Product list/grid
          Expanded(
            child: productController.isLoading
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).primaryColor),
                        ),
                        SizedBox(height: 16),
                        Text(
                          'Loading pet products...',
                          style: TextStyle(
                            color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  )
                : filteredProducts.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Iconsax.box_search, size: 64, color: Colors.grey.shade400),
                            SizedBox(height: 16),
                            Text(
                              'No products found',
                              style: TextStyle(
                                fontSize: 18,
                                color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Try adjusting your search or filters',
                              style: TextStyle(
                                color: isDarkMode ? Colors.grey.shade500 : Colors.grey.shade500,
                              ),
                            ),
                          ],
                        ),
                      )
                    : GridView.builder(
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,

                          childAspectRatio: 0.65,
                        ),
                        itemCount: filteredProducts.length,
                        itemBuilder: (context, index) {
                          final product = filteredProducts[index];
                          return GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ProductDetailScreen(product: product),
                                ),
                              );
                            },
                            child: ProductCard(product: product, onTap: () {
                              goTo(context, ProductDetailScreen(product: product));
                            },)
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}