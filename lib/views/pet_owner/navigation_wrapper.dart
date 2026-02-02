// navigation/pet_owner_navigation.dart
import 'package:flutter/material.dart';
import 'package:pawfect_care/core/theme.dart';
import 'package:pawfect_care/controllers/auth_controller.dart';
import 'package:pawfect_care/controllers/notification_controller.dart';
import 'package:pawfect_care/views/pet_owner/appointments/appointments.dart';
import 'package:pawfect_care/views/pet_owner/blogs/blog_list.dart';
import 'package:pawfect_care/views/pet_owner/pet_owner.dart';
import 'package:pawfect_care/views/pet_owner/profile/profile.dart';
import 'package:pawfect_care/views/pet_owner/shop/shop.dart';
import 'package:provider/provider.dart';
import 'package:iconsax/iconsax.dart';

class PetOwnerNavigationWrapper extends StatefulWidget {
  const PetOwnerNavigationWrapper({super.key});

  @override
  State<PetOwnerNavigationWrapper> createState() => _PetOwnerNavigationWrapperState();
}

class _PetOwnerNavigationWrapperState extends State<PetOwnerNavigationWrapper> {
  int _selectedIndex = 0;
  
  // Screens for each tab (aligned with navigation items)
  final List<Widget> _screens = [
    const PetOwnerScreen(),   // Home
    const ShopScreen(),       // Shop
    const AppointmentPage(),  // Appointments
    const BlogListPage(),     // Blogs
    const ProfileScreen(),    // Profile
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final notificationController = Provider.of<NotificationController>(context, listen: false);
      final authController = Provider.of<AuthController>(context, listen: false);
      
      if (authController.getUser != null) {
        notificationController.startListening(authController.getUser!.id);
      }
    });
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 19,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
          ),
          child: BottomNavigationBar(
            items: const <BottomNavigationBarItem>[
              BottomNavigationBarItem(
                icon: Icon(Iconsax.home_2),
                activeIcon: Icon(Iconsax.home_25),
                label: "Home",
              ),
              BottomNavigationBarItem(
                icon: Icon(Iconsax.shop),
                activeIcon: Icon(Iconsax.shop5),
                label: "Shop",
              ),
              BottomNavigationBarItem(
                icon: Icon(Iconsax.calendar_2),
                activeIcon: Icon(Iconsax.calendar_25),
                label: "Appointments",
              ),
              BottomNavigationBarItem(
                icon: Icon(Iconsax.note_text),
                activeIcon: Icon(Iconsax.note_text5),
                label: "Blogs",
              ),
              BottomNavigationBarItem(
                icon: Icon(Iconsax.profile_circle),
                activeIcon: Icon(Iconsax.profile_circle5),
                label: "Profile",
              ),
            ],
            currentIndex: _selectedIndex,
            selectedItemColor: AppTheme.primaryColor,
            unselectedItemColor: Colors.grey.shade600,
            onTap: _onItemTapped,
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.white,
            showSelectedLabels: true,
            showUnselectedLabels: true,
            selectedLabelStyle: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
            unselectedLabelStyle: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
            elevation: 0,
          ),
        ),
      ),
    );
  }
}
