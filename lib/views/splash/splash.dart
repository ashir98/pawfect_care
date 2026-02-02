import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:flutter/animation.dart';
import 'package:pawfect_care/core/theme.dart';
import 'package:provider/provider.dart';
import 'package:pawfect_care/controllers/auth_controller.dart';
import 'package:pawfect_care/views/auth/login.dart';
import 'package:pawfect_care/views/pet_owner/navigation_wrapper.dart';
import 'package:pawfect_care/views/vet/vet.dart';
import 'package:pawfect_care/views/shelter/shelter.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.5, curve: Curves.elasticOut),
      ),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.3, 1.0, curve: Curves.easeIn),
      ),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.5),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.5, 1.0, curve: Curves.easeOut),
      ),
    );

    _controller.forward();

    // Wait for animations to complete and check auth status
    Future.delayed(const Duration(seconds: 3), () {
      _navigateToNextScreen();
    });
  }

  void _navigateToNextScreen() {
    final authController = Provider.of<AuthController>(context, listen: false);
    
    if (authController.isInitializing) {
      // If still initializing, wait a bit more
      Future.delayed(const Duration(milliseconds:1000), () {
        _navigateToNextScreen();
      });
      return;
    }

    if (authController.getUser == null) {
      // Navigate to login if not authenticated
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
      );
    } else {
      // Navigate to appropriate dashboard based on role
      final role = authController.getUser!.role?.toLowerCase();
      Widget nextScreen;
      
      if (role == "pet owner") {
        nextScreen = const PetOwnerNavigationWrapper();
      } else if (role == "veterinarian") {
        nextScreen = const VetDashboardScreen();
      } else {
        nextScreen = const ShelterDashboardScreen();
      }

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => nextScreen),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppTheme.primaryColor.withOpacity(0.02),
              AppTheme.backgroundColor,
            ],
          ),
        ),
        child: Center(
          child: Column(
            spacing: 100,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Animated Logo
              ScaleTransition(
                scale: _scaleAnimation,
                child: Image.asset('assets/images/logo_vert_tag.png',width: 250,height: 250,)
              ),
              
              // Loading Indicator
              FadeTransition(
                opacity: _fadeAnimation,
                child: Container(
                  width: 40,
                  height: 40,
                  padding: const EdgeInsets.all(8),
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
                    strokeWidth: 3,
                  ),
                ),
              ),
              
            
            ],
          ),
        ),
      ),
    );
  }
}