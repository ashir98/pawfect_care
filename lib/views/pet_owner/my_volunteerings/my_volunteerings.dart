// views/pet_owner/volunteering/my_volunteering.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pawfect_care/controllers/user_controller.dart';
import 'package:pawfect_care/core/theme.dart';
import 'package:pawfect_care/models/user_model.dart';
import 'package:iconsax/iconsax.dart';
import 'package:cached_network_image/cached_network_image.dart';

class MyVolunteeringScreen extends StatefulWidget {
  const MyVolunteeringScreen({super.key});

  @override
  State<MyVolunteeringScreen> createState() => _MyVolunteeringScreenState();
}

class _MyVolunteeringScreenState extends State<MyVolunteeringScreen> {
  @override
  void initState() {
    super.initState();
    print('🎯 MyVolunteeringScreen: initState called');
    // Load volunteer shelters when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      print('🎯 MyVolunteeringScreen: PostFrameCallback - loading shelters');
      _loadVolunteerShelters();
    });
  }

  void _loadVolunteerShelters() {
    final userController = context.read<UserController>();
    final currentUser = userController.currentUser;
    
    print('🎯 MyVolunteeringScreen: _loadVolunteerShelters called');
    print('🎯 Current user: ${currentUser?.name}');
    print('🎯 Current user ID: ${currentUser?.id}');
    print('🎯 Volunteer shelters count: ${currentUser?.volunteerShelters.length}');
    print('🎯 Volunteer shelters IDs: ${currentUser?.volunteerShelters}');
    
    if (currentUser != null && currentUser.volunteerShelters.isNotEmpty) {
      print('🎯 Calling loadVolunteerShelters with IDs: ${currentUser.volunteerShelters}');
      userController.loadVolunteerShelters(currentUser.volunteerShelters);
    } else {
      print('🎯 No volunteer shelters to load - either no user or empty list');
    }
  }

  @override
  Widget build(BuildContext context) {
    final userController = context.watch<UserController>();
    final currentUser = userController.currentUser;

    print('🎯 MyVolunteeringScreen: build called');
    print('🎯 Current user in build: ${currentUser?.name}');
    print('🎯 isLoading: ${userController.isLoading}');
    print('🎯 shelterVolunteers count: ${userController.shelterVolunteers.length}');
    print('🎯 Error: ${userController.error}');

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.primaryColor,
        title: const Text('My Volunteering'),
        elevation: 0,
      ),
      body: currentUser == null || userController.isLoading
          ? _buildLoadingState(userController)
          : _buildVolunteeringContent(context, currentUser, userController),
    );
  }

  Widget _buildLoadingState(UserController userController) {
    print('🎯 Showing loading state');
    print('🎯 Current user in loading: ${userController.currentUser?.name}');
    print('🎯 isLoading in loading: ${userController.isLoading}');
    
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(
            'Loading volunteering data...',
            style: TextStyle(
              color: AppTheme.onBackgroundColor.withOpacity(0.6),
            ),
          ),
          if (userController.error.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              'Error: ${userController.error}',
              style: const TextStyle(color: Colors.red),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildVolunteeringContent(
    BuildContext context, 
    UserModel user, 
    UserController userController
  ) {
    final volunteerShelters = user.volunteerShelters;
    final volunteerSince = user.volunteerSince;
    final sheltersData = userController.shelterVolunteers;

    print('🎯 _buildVolunteeringContent called');
    print('🎯 User volunteerShelters: $volunteerShelters');
    print('🎯 User volunteerSince: $volunteerSince');
    print('🎯 Controller shelterVolunteers: ${sheltersData.length}');
    print('🎯 Controller isLoading: ${userController.isLoading}');

    if (volunteerShelters.isEmpty) {
      print('🎯 No volunteer shelters - showing empty state');
      return _buildEmptyState(context);
    }

    // Check if we're still loading or if data is available
    if (userController.isLoading || sheltersData.isEmpty) {
      print('🎯 Still loading or no data - showing loading');
      print('🎯 isLoading: ${userController.isLoading}');
      print('🎯 sheltersData empty: ${sheltersData.isEmpty}');
      return _buildLoadingState(userController);
    }

    print('🎯 Data loaded successfully - showing content');
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          _buildHeaderSection(user, volunteerShelters.length),
          const SizedBox(height: 24),
          
          // Volunteering Shelters List
          _buildSheltersList(sheltersData, volunteerSince),
        ],
      ),
    );
  }

  Widget _buildHeaderSection(UserModel user, int shelterCount) {
    return Container(
      padding: const EdgeInsets.all(20),
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withOpacity(0.05),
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
              Iconsax.people,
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
                  "My Volunteering",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.onBackgroundColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "You're volunteering with $shelterCount shelter(s)",
                  style: TextStyle(
                    fontSize: 14,
                    color: AppTheme.onBackgroundColor.withOpacity(0.6),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.green),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Iconsax.verify, size: 14, color: Colors.green),
                      const SizedBox(width: 6),
                      Text(
                        'Active Volunteer',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSheltersList(
    List<UserModel> sheltersData,
    Map<String, dynamic> volunteerSince,
  ) {
    print('🎯 _buildSheltersList called with ${sheltersData.length} shelters');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Shelters I Volunteer With',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppTheme.onBackgroundColor,
          ),
        ),
        const SizedBox(height: 16),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: sheltersData.length,
          itemBuilder: (context, index) {
            final shelter = sheltersData[index];
            final sinceValue = volunteerSince[shelter.id];
            final volunteerSinceDate = sinceValue is DateTime 
                ? sinceValue 
                : (sinceValue is int ? DateTime.fromMillisecondsSinceEpoch(sinceValue) : null);
            
            print('🎯 Building shelter card: ${shelter.name}');
            
            return _buildShelterCard(
              shelter: shelter,
              volunteerSince: volunteerSinceDate,
            );
          },
        ),
      ],
    );
  }

  Widget _buildShelterCard({
    required UserModel shelter,
    required DateTime? volunteerSince,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Shelter Avatar
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.primaryColor.withOpacity(0.1),
                border: Border.all(color: AppTheme.primaryColor.withOpacity(0.3)),
              ),
              child: shelter.photoUrl != null && shelter.photoUrl!.isNotEmpty
                  ? ClipOval(
                      child: CachedNetworkImage(
                        imageUrl: shelter.photoUrl!,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          color: AppTheme.primaryColor.withOpacity(0.1),
                          child: Icon(
                            Iconsax.people,
                            color: AppTheme.primaryColor,
                            size: 20,
                          ),
                        ),
                        errorWidget: (context, url, error) => Container(
                          color: AppTheme.primaryColor.withOpacity(0.1),
                          child: Icon(
                            Iconsax.people,
                            color: AppTheme.primaryColor,
                            size: 20,
                          ),
                        ),
                      ),
                    )
                  : Icon(
                      Iconsax.people,
                      color: AppTheme.primaryColor,
                      size: 20,
                    ),
            ),
            const SizedBox(width: 16),
            
            // Shelter Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    shelter.name,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.onBackgroundColor,
                    ),
                  ),
                  if (shelter.email != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      shelter.email!,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                  if (shelter.phone != null && shelter.phone!.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      shelter.phone!,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                  if (volunteerSince != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Volunteering since ${_formatDate(volunteerSince)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.green[600]!,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            
            // Status Badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Iconsax.verify, size: 12, color: Colors.green),
                  const SizedBox(width: 4),
                  Text(
                    'Active',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    print('🎯 Showing empty state');
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Iconsax.people,
                size: 50,
                color: AppTheme.primaryColor,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'No Volunteering Yet',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppTheme.onBackgroundColor,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'You haven\'t started volunteering with any shelters yet.\nContact shelters to apply as a volunteer.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: AppTheme.onPrimaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
              icon: const Icon(Iconsax.people, size: 18),
              label: const Text('Contact Shelters'),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}