// views/pet_owner/home_screen.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:pawfect_care/controllers/adoptable_pet_controller.dart';
import 'package:pawfect_care/controllers/adoption_controller.dart';
import 'package:pawfect_care/controllers/auth_controller.dart';
import 'package:pawfect_care/controllers/notification_controller.dart';
import 'package:pawfect_care/controllers/success_story_controller.dart';
import 'package:pawfect_care/controllers/user_controller.dart';
import 'package:pawfect_care/core/theme.dart';
import 'package:pawfect_care/helper/helper.dart';
import 'package:pawfect_care/helper/navigation.dart';
import 'package:pawfect_care/models/shelter_pet_model.dart';
import 'package:pawfect_care/models/success_story_model.dart' show SuccessStory;
import 'package:pawfect_care/models/user_model.dart';
import 'package:pawfect_care/views/pet_owner/adoptable_pets/adoptable_pet_detail.dart';
import 'package:pawfect_care/views/pet_owner/appointments/appointments.dart';
import 'package:pawfect_care/views/pet_owner/notifications/notifications.dart';
import 'package:pawfect_care/views/pet_owner/pet/pet.dart';
import 'package:pawfect_care/views/pet_owner/shop/product_detail.dart';
import 'package:pawfect_care/views/pet_owner/shop/shop.dart';
import 'package:pawfect_care/views/pet_owner/success_story/success_story_detail.dart' show SuccessStoryDetailScreen;
import 'package:pawfect_care/views/pet_owner/vet_profile/vet_profile.dart';
import 'package:pawfect_care/views/pet_owner/wishlist/wishlist.dart';
import 'package:pawfect_care/widgets/cards/adoptable_pet_card.dart';
import 'package:pawfect_care/widgets/cards/product_card.dart';
import 'package:pawfect_care/widgets/cards/vet_card.dart';
import 'package:pawfect_care/widgets/carousel.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:pawfect_care/controllers/product_controller.dart';
import 'package:pawfect_care/models/product_model.dart';

class PetOwnerScreen extends StatefulWidget {
  const PetOwnerScreen({super.key});

  @override
  State<PetOwnerScreen> createState() => _PetOwnerScreenState();
}

class _PetOwnerScreenState extends State<PetOwnerScreen> {
@override
void initState() {
  super.initState();
  // Load data when screen initializes
  WidgetsBinding.instance.addPostFrameCallback((_) {
    final productController = context.read<ProductController>();
    final userController = context.read<UserController>();
    final petController = context.read<AdoptablePetController>();
    final storyController = context.read<SuccessStoryController>();
    
    productController.loadFeaturedProducts(limit: 100);
    userController.loadPopularVeterinarians(limit: 100);
    petController.loadAdoptablePets(limit: 100);
    storyController.loadStories(); // Load success stories
  });
}

  @override
  Widget build(BuildContext context) {
    final userController = context.watch<AuthController>();
    final currentUser = userController.getUser;

    return RefreshIndicator(
      onRefresh: () async {
        final productController = context.read<ProductController>();
        final userController = context.read<UserController>();
        final petController = context.read<AdoptablePetController>();
        final storyController = context.read<SuccessStoryController>();

        
        await Future.wait([
          productController.loadFeaturedProducts(limit: 100),
          userController.loadPopularVeterinarians(limit: 100),
          petController.loadAdoptablePets(limit: 100),
          storyController.loadStories() 
        ]);
      },
      child: Scaffold(
        backgroundColor: AppTheme.backgroundColor,
        appBar: AppBar(
          surfaceTintColor: Colors.transparent,
          centerTitle: false,
          backgroundColor: Colors.white,
          foregroundColor: AppTheme.primaryColor,
          title: Image.asset("assets/images/logo_horizontal.png",width: 120,),
          elevation: 0,
          actions: [
            Consumer<NotificationController>(
  builder: (context, notificationController, child) {
    final unread = notificationController.unreadCount;

    return Padding(
      padding: const EdgeInsets.only(right: 12.0),
      child: Stack(
        alignment: Alignment.topRight,
        children: [
          IconButton(
            icon: const Icon(
              Iconsax.notification1,
              color: AppTheme.primaryColor,
              size: 30,
            ),
            onPressed: () {
              goTo(context, NotificationsScreen());
            },
          ),

          if (unread > 0)
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppTheme.secondaryColor,
                borderRadius: BorderRadius.circular(6),
              ),
              constraints: const BoxConstraints(
                minWidth: 16,
                minHeight: 16,
              ),
              child: Text(
                unread > 9 ? '9+' : unread.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
        ],
      ),
    );
  },
)

          ],
        ),
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              
              // Carousel Section
              _buildCarouselSection(),
              
              // Quick Actions Section
              _buildQuickActionsSection(context),
              
              // Products Section
              _buildSectionTitle('Featured Products'),
              _buildProductsSection(),
              
              // Adoptable Pets Section
              _buildSectionTitle('Adoptable Pets'),
              _buildAdoptablePetsSection(),
              
              
              // Veterinarians Section
              _buildSectionTitle('Top Veterinarians'),
              _buildVetsSection(),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

Widget _buildCarouselSection() {
  return Consumer<SuccessStoryController>(
    builder: (context, storyController, child) {
      if (storyController.isLoading && storyController.stories.isEmpty) {
        return Container(
          height: 210,
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: Colors.grey.shade200,
          ),
          child: const Center(child: CircularProgressIndicator()),
        );
      }

      if (storyController.error.isNotEmpty && storyController.stories.isEmpty) {
        return Container(
          height: 210,
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: Colors.grey.shade200,
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Iconsax.warning_2, color: Colors.red),
                const SizedBox(height: 8),
                Text(
                  'Failed to load stories',
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
        );
      }

      if (storyController.stories.isEmpty) {
        return Container(
          height: 210,
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: Colors.grey.shade100,
          ),
          child: const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Iconsax.heart, size: 40, color: Colors.grey),
                SizedBox(height: 8),
                Text('No success stories yet'),
              ],
            ),
          ),
        );
      }

      return AutoScrollCarousel(stories: storyController.stories);
    },
  );
}
  Widget _buildQuickActionsSection(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppTheme.primaryColor.withOpacity(0.08),
                AppTheme.secondaryColor.withOpacity(0.08),
              ],
            ),
          ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildQuickActionButton(
            icon: Iconsax.pet5,
            label: 'My Pets',
            color: AppTheme.primaryColor,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => PetListScreen(ownerId: FirebaseAuth.instance.currentUser!.uid),
                ),
              );
            },
          ),
          _buildQuickActionButton(
            icon: Iconsax.calendar5,
            label: 'Appointments',
            color: Colors.orange,
            onTap: () {
              goTo(context, AppointmentPage());
              // Navigate to appointments
            },
          ),
          _buildQuickActionButton(
            icon: Iconsax.shopping_bag5,
            label: 'Store',
            color: Colors.green,
            onTap: () {
              goTo(context, ShopScreen());  
            },
          ),
          _buildQuickActionButton(
            icon: Iconsax.heart5,
            label: 'Wishlist',
            color: Colors.red,
            onTap: () {
              goTo(context, WishListScreenStream());
              // Navigate to health records
            },
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionButton({required IconData icon, required String label, required Color color, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Column(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppTheme.onSurfaceColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: AppTheme.onBackgroundColor,
        ),
      ),
    );
  }

  Widget _buildProductsSection() {
    return Consumer<ProductController>(
      builder: (context, productController, child) {
        if (productController.isLoading && productController.featuredProducts.isEmpty) {
          return const SizedBox(
            height: 200,
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (productController.error.isNotEmpty) {
          return SizedBox(
            height: 200,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error, color: Colors.red, size: 40),
                  const SizedBox(height: 8),
                  Text(
                    'Failed to load products',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () => productController.loadFeaturedProducts(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }

        if (productController.featuredProducts.isEmpty) {
          return const SizedBox(
            height: 200,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shopping_cart, size: 40, color: Colors.grey),
                  SizedBox(height: 8),
                  Text('No products available', style: TextStyle(color: Colors.grey)),
                ],
              ),
            ),
          );
        }

        return SizedBox(
          height: 300,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: productController.featuredProducts
                .map((product) => ProductCard(
                  product: product,
                  onTap: () {
                    goTo(context, ProductDetailScreen(product: product));
                  },
                ))
                .toList(),
          ),
        );
      },
    );
  }


  Widget _buildVetsSection() {
    return Consumer<UserController>(
      builder: (context, userController, child) {
        if (userController.isLoading && userController.veterinarians.isEmpty) {
          return const SizedBox(
            height: 150,
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (userController.error.isNotEmpty) {
          return SizedBox(
            height: 150,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error, color: Colors.red, size: 40),
                  const SizedBox(height: 8),
                  Text(
                    'Failed to load veterinarians',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () => userController.loadPopularVeterinarians(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }

        if (userController.veterinarians.isEmpty) {
          return const SizedBox(
            height: 150,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.medical_services, size: 40, color: Colors.grey),
                  SizedBox(height: 8),
                  Text('No veterinarians available', style: TextStyle(color: Colors.grey)),
                ],
              ),
            ),
          );
        }

        return ListView(
          physics: NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          children: userController.veterinarians
              .map((vet) => VetCard(
                vet: vet, 
                onTap: () {
                goTo(context, VetProfileScreen(veterinarian: vet));
              },
              ))
              .toList(),
        );
      },
    );
  }

  Widget _buildAdoptablePetsSection() {
    return Consumer<AdoptablePetController>(
      builder: (context, petController, child) {
        if (!petController.hasLoaded && !petController.isLoading) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            petController.loadAdoptablePets(limit: 100);
          });
        }

        if (petController.isLoading && petController.adoptablePets.isEmpty) {
          return const SizedBox(
            height: 220,
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (petController.error.isNotEmpty) {
          return SizedBox(
            height: 220,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error, color: Colors.red, size: 40),
                  const SizedBox(height: 8),
                  Text(
                    'Failed to load pets',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () => petController.loadAdoptablePets(limit: 100),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }

        if (petController.adoptablePets.isEmpty) {
          return const SizedBox(
            height: 220,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.pets, size: 40, color: Colors.grey),
                  SizedBox(height: 8),
                  Text('No pets available for adoption', 
                      style: TextStyle(color: Colors.grey)),
                ],
              ),
            ),
          );
        }

        return SizedBox(
          height: 350,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: petController.adoptablePets
                .map((pet) => _buildAdoptablePetCard(pet))
                .toList(),
          ),
        );
      },
    );
  }

 Widget _buildAdoptablePetCard(ShelterPetModel pet) {
  return Consumer<AdoptionController>(
    builder: (context, adoptionController, child) {
      final currentUser = FirebaseAuth.instance.currentUser;
      final hasPendingRequest = adoptionController.adoptions.any((adoption) =>
          adoption.petId == pet.petId &&
          adoption.adopterId == currentUser?.uid &&
          (adoption.status == 'requested' || adoption.status == 'approved'));

      return GestureDetector(
        onTap: () {
          goTo(context, AdoptablePetDetailScreen(pet: pet));
        },
        child: AdoptablePetCard(
          pet: pet,
          onTap: hasPendingRequest
              ? null // Disable tap if request already sent
              : () => _requestAdoption(context, pet),
        ),
      );
    },
  );
}
  void _requestAdoption(BuildContext context, ShelterPetModel pet) async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return;

    final adoptionController = context.read<AdoptionController>();
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Adoption Request'),
        content: Text('Are you sure you want to request adoption for ${pet.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Request'),
          ),
        ],
      ),
    );

    if (result == true) {
      showLoading(context);
      final success = await adoptionController.createAdoptionRequest(
        petId: pet.petId,
        shelterId: pet.shelterId,
        adopterId: currentUser.uid,
        notes: 'I would love to adopt ${pet.name}!',
      );
      hideLoading(context);

      if (success) {
        showMessage(context, 'Adoption request sent successfully!');
      } else {
        showMessage(
          context,
          adoptionController.error,
          isError: true,
        );
      }
    }
  }
}