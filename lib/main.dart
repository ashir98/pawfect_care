import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pawfect_care/controllers/adoptable_pet_controller.dart';
import 'package:pawfect_care/controllers/adoption_controller.dart';
import 'package:pawfect_care/controllers/appointment_controller.dart';
import 'package:pawfect_care/controllers/auth_controller.dart';
import 'package:pawfect_care/controllers/availability_controller.dart';
import 'package:pawfect_care/controllers/form_controller.dart';
import 'package:pawfect_care/controllers/health_record_controller.dart';
import 'package:pawfect_care/controllers/notification_controller.dart';
import 'package:pawfect_care/controllers/pet_controller.dart';
import 'package:pawfect_care/controllers/product_controller.dart';
import 'package:pawfect_care/controllers/shelter_pet_controller.dart';
import 'package:pawfect_care/controllers/success_story_controller.dart';
import 'package:pawfect_care/controllers/user_controller.dart';
import 'package:pawfect_care/controllers/assigned_pet_controller.dart';
import 'package:pawfect_care/controllers/wishlist_controller.dart';
import 'package:pawfect_care/core/theme.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:pawfect_care/views/splash/splash.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Initialize Supabase
  await Supabase.initialize(
    url: 'https://veliovbdqsvdsexlrzht.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InZlbGlvdmJkcXN2ZHNleGxyemh0Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTc4MTk0NTAsImV4cCI6MjA3MzM5NTQ1MH0.0lkNU-jnymKYmmMAbn9wm_O3xWfsXb560VpNr69BspY',
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthController()),
        ChangeNotifierProvider(create: (_) => HealthRecordController()),
        ChangeNotifierProvider(create: (_) => ProductController()),
        ChangeNotifierProvider(create: (_) => UserController()),
        ChangeNotifierProvider(create: (_) => AppointmentController()),
        ChangeNotifierProvider(create: (_) => WishlistController(), lazy: false),
        ChangeNotifierProvider(create: (_) => PetController()),
        ChangeNotifierProvider(create: (_) => AvailabilityController()),
        ChangeNotifierProvider(create: (_) => NotificationController()), 
        ChangeNotifierProvider(create: (_) => HealthRecordController()), 
        ChangeNotifierProvider(create: (_) => AssignedPetsController()),
        ChangeNotifierProvider(create: (_) => ShelterPetController()),
        ChangeNotifierProvider(create: (_) => AdoptablePetController()),
        ChangeNotifierProvider(create: (_) => AdoptionController()),
        ChangeNotifierProvider(create: (_) => SuccessStoryController()),
        ChangeNotifierProvider(create: (_) => FormController()),
      ],
      child: MyApp(),
    )
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      home: SplashScreen(),
    );
  }
}