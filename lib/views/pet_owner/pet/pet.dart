import 'package:flutter/material.dart';
import 'package:pawfect_care/helper/navigation.dart';
import 'package:pawfect_care/views/pet_owner/pet/edit_pet.dart';
import 'package:pawfect_care/views/pet_owner/pet/pet_detail.dart';
import 'package:provider/provider.dart';
import 'package:pawfect_care/controllers/pet_controller.dart';
import 'package:pawfect_care/models/pet_model.dart';
import 'package:iconsax/iconsax.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../../widgets/cards/pet_card.dart';

class PetListScreen extends StatefulWidget {
  final String ownerId;

  const PetListScreen({super.key, required this.ownerId});

  @override
  State<PetListScreen> createState() => _PetListScreenState();
}

class _PetListScreenState extends State<PetListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PetController>().loadPets(widget.ownerId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'My Pets',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Iconsax.refresh),
            onPressed: () => context.read<PetController>().loadPets(widget.ownerId),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Consumer<PetController>(
        builder: (context, controller, child) {
          if (controller.isLoading && controller.pets.isEmpty) {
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
                    'Loading your pets...',
                    style: TextStyle(
                      color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600,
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
                  Icon(Iconsax.warning_2, size: 48, color: Colors.red),
                  SizedBox(height: 16),
                  Text(
                    'Error loading pets',
                    style: TextStyle(
                      color: Colors.red,
                      fontSize: 16,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    controller.error,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600,
                    ),
                  ),
                  SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () => controller.loadPets(widget.ownerId),
                    icon: Icon(Iconsax.refresh, size: 18),
                    label: Text('Try Again'),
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

          if (controller.pets.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Iconsax.pet, size: 64, color: Colors.grey.shade400),
                  SizedBox(height: 16),
                  Text(
                    'No pets added yet',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                      color: isDarkMode ? Colors.grey.shade300 : Colors.grey.shade700,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Add your first pet to get started',
                    style: TextStyle(
                      color: isDarkMode ? Colors.grey.shade500 : Colors.grey.shade600,
                    ),
                  ),
                  SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () => goTo(context, AddEditPetScreen(ownerId: widget.ownerId)),
                    icon: Icon(Iconsax.add, size: 18),
                    label: Text('Add First Pet'),
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    ),
                  ),
                ],
              ),
            );
          }

          return GridView.builder(
            padding: EdgeInsets.all(16),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,

              childAspectRatio: 0.5,
            ),
            itemCount: controller.pets.length,
            itemBuilder: (context, index) {
              final pet = controller.pets[index];
              return PetCard(
                pet: pet,
                onTap: () => goTo(context, PetDetailScreen(pet: pet)),
                onEdit: () => goTo(context, AddEditPetScreen(ownerId: widget.ownerId, pet: pet)),
                onDelete: () => _showDeleteDialog(context, controller, pet),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => goTo(context, AddEditPetScreen(ownerId: widget.ownerId)),
        backgroundColor: Theme.of(context).primaryColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(Iconsax.add, color: Colors.white),
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, PetController controller, Pet pet) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Pet', style: TextStyle(fontWeight: FontWeight.w600)),
        content: Text('Are you sure you want to delete ${pet.name}? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              final success = await controller.deletePet(pet.petId);
              if (!success && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(controller.error),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: Text('Delete'),
          ),
        ],
      ),
    );
  }
}


  Color _getHealthStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'healthy': return Colors.green;
      case 'sick': return Colors.orange;
      case 'critical': return Colors.red;
      default: return Colors.grey;
    }
  }

  Color _getHealthStatusBackgroundColor(String status) {
    switch (status.toLowerCase()) {
      case 'healthy': return Colors.green.shade100;
      case 'sick': return Colors.orange.shade100;
      case 'critical': return Colors.red.shade100;
      default: return Colors.grey.shade100;
    }
  }
