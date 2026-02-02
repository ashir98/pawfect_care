// views/vet/assigned_pets/assigned_pets_screen.dart
import 'package:flutter/material.dart';
import 'package:pawfect_care/controllers/appointment_controller.dart';
import 'package:pawfect_care/controllers/assigned_pet_controller.dart';
import 'package:pawfect_care/views/pet_owner/pet/pet_detail.dart';
import 'package:pawfect_care/views/vet/pets/assigned_pets_detail.dart';
import 'package:provider/provider.dart';
import 'package:pawfect_care/controllers/auth_controller.dart';
import 'package:pawfect_care/models/pet_model.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:iconsax/iconsax.dart';
import 'package:pawfect_care/core/theme.dart';

class AssignedPetsScreen extends StatefulWidget {
  const AssignedPetsScreen({super.key});

  @override
  State<AssignedPetsScreen> createState() => _AssignedPetsScreenState();
}

class _AssignedPetsScreenState extends State<AssignedPetsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadAssignedPets();
      _setupAppointmentListener();
    });
  }

  void _loadAssignedPets() {
    final assignedPetsController = Provider.of<AssignedPetsController>(context, listen: false);
    final authController = Provider.of<AuthController>(context, listen: false);
    final vetId = authController.getUser?.id ?? '';
    
    if (vetId.isNotEmpty) {
      assignedPetsController.loadAssignedPets(vetId);
    }
  }

  void _setupAppointmentListener() {
    final appointmentController = Provider.of<AppointmentController>(context, listen: false);
    appointmentController.addListener(() {
      if (mounted) {
        _loadAssignedPets();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final assignedPetsController = Provider.of<AssignedPetsController>(context);

    return Scaffold(
      appBar: AppBar(
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        title: Text(
          'Assigned Pets',
          style: TextStyle(color: AppTheme.primaryColor,),
        ),
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.primaryColor,
      ),
      body: _buildBody(assignedPetsController),
    );
  }

  Widget _buildBody(AssignedPetsController controller) {
    if (controller.isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
            ),
            SizedBox(height: 16),
            Text(
              'Loading assigned pets...',
              style: TextStyle(
                color: AppTheme.onBackgroundColor.withOpacity(0.6),
              ),
            ),
          ],
        ),
      );
    }

    if (controller.error.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Iconsax.warning_2, size: 48, color: AppTheme.errorColor),
            SizedBox(height: 16),
            Text(
              'Error loading pets',
              style: TextStyle(
                color: AppTheme.errorColor,
                fontSize: 16,
              ),
            ),
            SizedBox(height: 8),
            Text(
              controller.error,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppTheme.onBackgroundColor.withOpacity(0.6),
              ),
            ),
            SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _loadAssignedPets,
              icon: Icon(Iconsax.refresh, size: 18),
              label: Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: AppTheme.onPrimaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (controller.assignedPets.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Iconsax.pet, size: 64, color: Colors.grey.shade400),
            SizedBox(height: 16),
            Text(
              'No assigned pets yet',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppTheme.onBackgroundColor.withOpacity(0.7),
              ),
            ),
            SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                'Pets will appear here after you confirm appointments with them',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppTheme.onBackgroundColor.withOpacity(0.5),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        _loadAssignedPets();
      },
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: controller.assignedPets.length,
        itemBuilder: (context, index) {
          final pet = controller.assignedPets[index];
          return PetCard(pet: pet);
        },
      ),
    );
  }
}

class PetCard extends StatelessWidget {
  final Pet pet;

  const PetCard({super.key, required this.pet});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => AssignedPetDetailScreen(pet: pet),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Pet Avatar
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppTheme.primaryColor.withOpacity(0.2), width: 2),
                  ),
                  child: ClipOval(
                    child: pet.photoUrl.isNotEmpty
                        ? CachedNetworkImage(
                            imageUrl: pet.photoUrl,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Center(
                              child: Icon(
                                Iconsax.pet,
                                size: 24,
                                color: AppTheme.primaryColor.withOpacity(0.5),
                              ),
                            ),
                            errorWidget: (context, url, error) => Center(
                              child: Icon(
                                Iconsax.pet,
                                size: 24,
                                color: AppTheme.primaryColor.withOpacity(0.5),
                              ),
                            ),
                          )
                        : Center(
                            child: Icon(
                              Iconsax.pet,
                              size: 24,
                              color: AppTheme.primaryColor.withOpacity(0.5),
                            ),
                          ),
                  ),
                ),
                
                SizedBox(width: 16),
                
                // Pet Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pet.name,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.onBackgroundColor,
                        ),
                      ),
                      SizedBox(height: 4),
                      
                      Row(
                        children: [
                          Icon(Iconsax.category, size: 14, color: Colors.grey),
                          SizedBox(width: 4),
                          Text(
                            '${pet.species} • ${pet.breed}',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppTheme.onBackgroundColor.withOpacity(0.7),
                            ),
                          ),
                        ],
                      ),
                      
                      SizedBox(height: 4),
                      
                      Row(
                        children: [
                          Icon(Iconsax.cake, size: 14, color: Colors.grey),
                          SizedBox(width: 4),
                          Text(
                            '${pet.age} years',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppTheme.onBackgroundColor.withOpacity(0.7),
                            ),
                          ),
                          SizedBox(width: 12),
                          Icon(
                            pet.gender.toLowerCase() == 'male' ? Iconsax.man : Iconsax.woman,
                            size: 14,
                            color: Colors.grey,
                          ),
                          SizedBox(width: 4),
                          Text(
                            pet.gender,
                            style: TextStyle(
                              fontSize: 13,
                              color: AppTheme.onBackgroundColor.withOpacity(0.7),
                            ),
                          ),
                        ],
                      ),
                      
                      SizedBox(height: 8),
                      
                      // Health Status
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _getHealthStatusColor(pet.healthStatus).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Iconsax.health,
                              size: 12,
                              color: _getHealthStatusColor(pet.healthStatus),
                            ),
                            SizedBox(width: 4),
                            Text(
                              pet.healthStatus,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: _getHealthStatusColor(pet.healthStatus),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Chevron Icon
                Icon(
                  Iconsax.arrow_right_3,
                  size: 20,
                  color: AppTheme.onBackgroundColor.withOpacity(0.5),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _getHealthStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'healthy':
        return Colors.green;
      case 'sick':
        return Colors.orange;
      case 'critical':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}