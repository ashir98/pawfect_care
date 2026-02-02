// views/pet_owner/profile_screen.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:pawfect_care/controllers/auth_controller.dart';
import 'package:pawfect_care/controllers/user_controller.dart';
import 'package:pawfect_care/core/theme.dart';
import 'package:pawfect_care/helper/helper.dart';
import 'package:pawfect_care/helper/navigation.dart';
import 'package:pawfect_care/models/user_model.dart';
import 'package:pawfect_care/views/auth/login.dart';
import 'package:pawfect_care/views/contact_us/contact_us.dart';
import 'package:pawfect_care/views/feedback/feed_back.dart';
import 'package:pawfect_care/views/pet_owner/my_volunteerings/my_volunteerings.dart';
import 'package:pawfect_care/views/pet_owner/notifications/notifications.dart';
import 'package:pawfect_care/views/pet_owner/pet/pet.dart';
import 'package:pawfect_care/views/pet_owner/profile/edit_profile.dart';
import 'package:pawfect_care/views/pet_owner/shelter_contact_form.dart';
import 'package:pawfect_care/views/pet_owner/wishlist/wishlist.dart';
import 'package:pawfect_care/views/splash/splash.dart';
import 'package:provider/provider.dart';
import 'package:iconsax/iconsax.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userController = context.watch<UserController>();
    final currentUser = userController.currentUser ?? context.watch<AuthController>().getUser;
    
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.primaryColor,
        title: const Text('Profile', style: TextStyle(color: AppTheme.primaryColor)),
        elevation: 0,
      ),
      body: currentUser == null 
          ? _buildLoadingState()
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Profile Header
                  _buildProfileHeader(currentUser, context),
                  const SizedBox(height: 32),
                  
                  // Account Settings
                  _buildSectionTitle('Account Settings'),
                  _buildSettingsList(context, currentUser),
                  
                  const SizedBox(height: 24),
                  
                  // App Information
                  _buildSectionTitle('App Information'),
                  _buildAppInfoList(context, currentUser),
                  
                  const SizedBox(height: 32),
                  
                  // Logout Button
                  _buildLogoutButton(context),
                ],
              ),
            ),
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: CircularProgressIndicator(),
    );
  }

  Widget _buildProfileHeader(UserModel user, BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Profile Avatar
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppTheme.primaryColor,
                width: 3,
              ),
            ),
            child: ClipOval(
              child: user.photoUrl != null && user.photoUrl!.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: user.photoUrl!,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        color: AppTheme.primaryColor.withOpacity(0.1),
                        child: Icon(
                          Iconsax.user,
                          color: AppTheme.primaryColor,
                          size: 40,
                        ),
                      ),
                      errorWidget: (context, url, error) => Container(
                        color: AppTheme.primaryColor.withOpacity(0.1),
                        child: Icon(
                          Iconsax.user,
                          color: AppTheme.primaryColor,
                          size: 40,
                        ),
                      ),
                    )
                  : Container(
                      color: AppTheme.primaryColor.withOpacity(0.1),
                      child: Icon(
                        Iconsax.user,
                        color: AppTheme.primaryColor,
                        size: 40,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 16),
          
          // User Name
          Text(
            user.name ?? 'Pet Owner',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppTheme.onBackgroundColor,
            ),
          ),
          const SizedBox(height: 4),
          
          // User Email
          Text(
            user.email ?? 'No email provided',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 16),
          
          // Edit Profile Button
          ElevatedButton.icon(
            onPressed: () {
              goTo(context, EditProfilePage(userId: user.id));
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: AppTheme.onPrimaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
            icon: const Icon(Iconsax.edit_2, size: 18),
            label: const Text('Edit Profile'),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppTheme.primaryColor,
          ),
        ),
      ),
    );
  }

  Widget _buildSettingsList(BuildContext context, UserModel user) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildListTile(
            icon: Iconsax.pet,
            title: 'My Pets',
            onTap: () {
              goTo(context, PetListScreen(ownerId: user.id));
            },
          ),
          _buildDivider(),
          _buildListTile(
            icon: Iconsax.notification,
            title: 'Notifications',
            onTap: () {
              goTo(context, const NotificationsScreen());
            },
          ),
          
          _buildDivider(),
          _buildListTile(
            icon: Iconsax.heart,
            title: 'My Wishlist',
            onTap: () {
              goTo(context, const WishListScreenStream());
            },
          ),


          // _buildDivider(),
          // _buildListTile(
          //   icon: Iconsax.heart,
          //   title: 'My Volunteering',
          //   onTap: () {
          //     goTo(context, const MyVolunteeringScreen());
          //   },
          // ),
          _buildDivider(),
          _buildListTile(
            icon: Iconsax.people,
            title: 'Contact Shelters',
            onTap: () {
              goTo(context, ShelterContactFormsScreen());
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAppInfoList(BuildContext context, UserModel currentUser) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildListTile(
            icon: Iconsax.message_question,
            title: 'Feedback',
            onTap: () {
              goTo(context, FeedbackPage(
                userId: currentUser.id, 
                userName: currentUser.name, 
                userEmail: currentUser.email
              ));
            },
          ),
          _buildDivider(),
          _buildListTile(
            icon: Iconsax.info_circle,
            title: 'Contact us',
            onTap: () {
              goTo(context, ContactUsPage());
            },
          ),
          
        ],
      ),
    );
  }

  Widget _buildListTile({required IconData icon, required String title, required VoidCallback onTap}) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppTheme.primaryColor.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: AppTheme.primaryColor, size: 20),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: AppTheme.onSurfaceColor,
        ),
      ),
      trailing: Icon(Iconsax.arrow_right_3, color: Colors.grey[400], size: 20),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    );
  }

  Widget _buildDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Divider(
        height: 1,
        thickness: 1,
        color: Colors.grey[200],
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    return Consumer<AuthController>(
      builder: (context, authController, child) => SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: () async {
            final shouldLogout = await showDialog<bool>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Logout'),
                content: const Text('Are you sure you want to logout?'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Cancel'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text('Logout', style: TextStyle(color: Colors.red)),
                  ),
                ],
              ),
            );
            
            if (shouldLogout == true) {
              final authController = context.read<AuthController>();
  final userController = context.read<UserController>();
              showLoading(context); 
              await authController.userLogout();
              userController.clearUserData();
      
              if (authController.getErrorMessage != null) {
                hideLoading(context);
                showMessage(
                  context,
                  authController.getErrorMessage.toString(),
                  isError: true,
                );
              } else {
                hideLoading(context);
                goToAndRemoveAll(context, const SplashScreen());
              }
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red.shade50,
            foregroundColor: Colors.red,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          ),
          icon: const Icon(Iconsax.logout, size: 20),
          label: const Text(
            'Logout',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}