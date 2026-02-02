import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:pawfect_care/controllers/auth_controller.dart';
import 'package:pawfect_care/controllers/form_controller.dart';
import 'package:pawfect_care/controllers/shelter_pet_controller.dart';
import 'package:pawfect_care/controllers/adoption_controller.dart';
import 'package:pawfect_care/controllers/success_story_controller.dart';
import 'package:pawfect_care/helper/helper.dart';
import 'package:pawfect_care/helper/navigation.dart';
import 'package:pawfect_care/models/shelter_pet_model.dart';
import 'package:pawfect_care/views/auth/login.dart';
import 'package:pawfect_care/views/shelter/adoptable_pets/pets.dart';
import 'package:pawfect_care/views/shelter/adoption_request/adoption_request.dart';
import 'package:pawfect_care/views/shelter/profile/shelter_profile.dart';
import 'package:pawfect_care/views/shelter/success_story/success_story.dart';
import 'package:pawfect_care/views/shelter/volunteer/shelter_volunteer.dart';
import 'package:provider/provider.dart';
import 'package:iconsax/iconsax.dart';
import 'package:pawfect_care/core/theme.dart';

class ShelterDashboardScreen extends StatefulWidget {
  const ShelterDashboardScreen({super.key});

  @override
  State<ShelterDashboardScreen> createState() => _ShelterDashboardScreenState();
}

class _ShelterDashboardScreenState extends State<ShelterDashboardScreen> {
@override
void initState() {
  super.initState();
  WidgetsBinding.instance.addPostFrameCallback((_) {
    _loadData();
    _loadVolunteerCount();
  });
}


void _loadVolunteerCount() {
  final shelterId = FirebaseAuth.instance.currentUser!.uid;
  final formController = context.read<FormController>();
  formController.loadVolunteerCount(shelterId);
}


  void _loadData() {
    final shelterId = FirebaseAuth.instance.currentUser!.uid;

    // Load shelter pets
    final petController = context.read<ShelterPetController>();
    
    // Load adoption requests
    final adoptionController = context.read<AdoptionController>();
    adoptionController.loadShelterAdoptions(shelterId);
    
    // Load success stories
    final storyController = context.read<SuccessStoryController>();
    storyController.loadStoriesByShelter(shelterId);
  }

  @override
  Widget build(BuildContext context) {
    var authController = Provider.of<AuthController>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Shelter Dashboard",
          style: Theme.of(context).appBarTheme.titleTextStyle,
        ),
        backgroundColor: AppTheme.primaryColor,
        actions: [
          IconButton(
            onPressed: () async {
              showLoading(context); 
              await authController.userLogout();

              if (authController.getErrorMessage != null) {
                hideLoading(context);
                showMessage(
                  context,
                  authController.getErrorMessage.toString(),
                  isError: true,
                );
              } else {
                hideLoading(context);
                goToAndRemoveAll(context, const LoginPage());
              }
            },
            icon: Icon(Iconsax.logout, color: AppTheme.onPrimaryColor),
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome Header
          _buildWelcomeHeader(),
          const SizedBox(height: 24),

          // Quick Stats
          _buildStatsGrid(),
          const SizedBox(height: 24),

          // Quick Access
          _buildQuickAccessGrid(),
        ],
      ),
    );
  }

  Widget _buildWelcomeHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.primaryColor.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppTheme.primaryColor,
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryColor.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(
              Iconsax.home_hashtag,
              size: 30,
              color: AppTheme.onPrimaryColor,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Welcome, Shelter Admin",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.onBackgroundColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "Manage your shelter operations efficiently",
                  style: TextStyle(
                    fontSize: 14,
                    color: AppTheme.onBackgroundColor.withOpacity(0.6),
                  ),
                ),
              ],
            ),
          ), 
        ],
      ),
    );
  }

  // In your shelter_dashboard_screen.dart - Update the _buildStatsGrid method
Widget _buildStatsGrid() {
  final shelterId = FirebaseAuth.instance.currentUser!.uid;
  
  return StreamBuilder<List<ShelterPetModel>>(
    stream: context.watch<ShelterPetController>().getAvailablePetsByShelter(shelterId),
    builder: (context, petsSnapshot) {
      return Consumer3<AdoptionController, SuccessStoryController, FormController>(
        builder: (context, adoptionController, storyController, formController, child) {
          // Get counts from different sources
          final availablePetsCount = petsSnapshot.data?.length ?? 0;
          final pendingRequestsCount = adoptionController.adoptions
              .where((adoption) => adoption.status == 'requested')
              .length;
          final successStoriesCount = storyController.stories.length;
          
          // Use StreamBuilder for real-time volunteer count
          return StreamBuilder<int>(
            stream: formController.getVolunteerCountStream(shelterId),
            builder: (context, volunteerSnapshot) {
              final volunteerCount = volunteerSnapshot.data ?? formController.volunteerCount;
              
              return GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                childAspectRatio: 1.1,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                children: [
                  _buildStatCard(
                    "Pets for Adoption", 
                    availablePetsCount.toString(), 
                    Iconsax.pet, 
                    AppTheme.primaryColor
                  ),
                  _buildStatCard(
                    "Pending Requests", 
                    pendingRequestsCount.toString(), 
                    Iconsax.document_text, 
                    AppTheme.secondaryColor
                  ),
                  _buildStatCard(
                    "Success Stories", 
                    successStoriesCount.toString(), 
                    Iconsax.heart, 
                    Colors.green
                  ),
                  _buildStatCard(
                    "Volunteers", 
                    volunteerCount.toString(), 
                    Iconsax.profile_2user, 
                    Colors.purple
                  ),
                ],
              );
            },
          );
        },
      );
    },
  );
}

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        
        borderRadius: BorderRadius.circular(16),
        
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 45,
              height: 45,
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 25, color: color),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppTheme.onBackgroundColor,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: AppTheme.onBackgroundColor.withOpacity(0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickAccessGrid() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Quick Access",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppTheme.onBackgroundColor,
          ),
        ),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          children: [
            _buildQuickAccessButton(
              Iconsax.pet, 
              "Adoption Listings", 
              AppTheme.primaryColor,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ShelterPetsListScreen(),
                  ),
                );
              },
            ),
            _buildQuickAccessButton(
              Iconsax.document_text, 
              "Adoption Requests", 
              AppTheme.secondaryColor,
              onTap: () {
                goTo(context, ShelterAdoptionRequestsScreen(shelterId: FirebaseAuth.instance.currentUser!.uid));
              },
            ),
            _buildQuickAccessButton(
              Iconsax.heart, 
              "Success Stories", 
              Colors.green,
              onTap: () {
                goTo(context, SuccessStoriesListScreen(shelterId: FirebaseAuth.instance.currentUser!.uid));
              },
            ),
            _buildQuickAccessButton(
  Iconsax.profile_2user, 
  "Volunteers/Donations", 
  Colors.purple,
  onTap: () {
    goTo(context, ShelterVolunteerDonationScreen(shelterId: FirebaseAuth.instance.currentUser!.uid));
  },
),

            // _buildQuickAccessButton(
            //   Iconsax.profile_2user, 
            //   "Volunteers/Donations", 
            //   Colors.purple,
            //   onTap: () {
            //     showMessage(context, "Volunteers/Donations feature coming soon!");
            //   },
            // ),
            _buildQuickAccessButton(
              Iconsax.profile_circle, 
              "Profile", 
              Colors.orange,
              onTap: () {
                Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ShelterProfileScreen()),
    );
              },
            ),
           
          ],
        ),
      ],
    );
  }

  Widget _buildQuickAccessButton(IconData icon, String label, Color color, {required VoidCallback onTap}) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
           
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 45,
                  height: 45,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 25, color: color),
                ),
                const SizedBox(height: 12),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.onBackgroundColor,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}