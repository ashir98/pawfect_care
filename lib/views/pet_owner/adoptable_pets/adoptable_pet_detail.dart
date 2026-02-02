// views/pet_owner/adoptable_pet_detail.dart
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:pawfect_care/models/shelter_pet_model.dart';
import 'package:pawfect_care/core/theme.dart';
import 'package:iconsax/iconsax.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'package:pawfect_care/controllers/adoption_controller.dart';
import 'package:pawfect_care/helper/helper.dart';

class AdoptablePetDetailScreen extends StatefulWidget {
  final ShelterPetModel pet;

  const AdoptablePetDetailScreen({super.key, required this.pet});

  @override
  State<AdoptablePetDetailScreen> createState() => _AdoptablePetDetailScreenState();
}

class _AdoptablePetDetailScreenState extends State<AdoptablePetDetailScreen> {
  bool _isRequestingAdoption = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.pet.name),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Pet Image
            Hero(
              tag: 'pet-image-${widget.pet.petId}',
              child: CachedNetworkImage(
                imageUrl: widget.pet.photoUrl ?? '',
                width: double.infinity,
                height: 300,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  height: 300,
                  color: Colors.grey.shade200,
                  child: const Center(child: CircularProgressIndicator()),
                ),
                errorWidget: (context, url, error) => Container(
                  height: 300,
                  color: Colors.grey.shade200,
                  child: const Icon(Iconsax.gallery_slash, size: 50),
                ),
              ),
            ),

            // Pet Details
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name and Basic Info
                  Text(
                    widget.pet.name,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Species and Breed
                  Row(
                    children: [
                      Icon(Iconsax.category, size: 18, color: Colors.grey.shade600),
                      const SizedBox(width: 8),
                      Text(
                        '${widget.pet.species} • ${widget.pet.breed}',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Age and Gender
                  Row(
                    children: [
                      Icon(Iconsax.cake, size: 18, color: Colors.grey.shade600),
                      const SizedBox(width: 8),
                      Text(
                        '${widget.pet.age} years • ${widget.pet.gender}',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Health Status
                  _buildInfoCard(
                    icon: Iconsax.health,
                    title: 'Health Status',
                    value: widget.pet.healthStatus,
                    color: _getHealthStatusColor(widget.pet.healthStatus),
                  ),
                  const SizedBox(height: 16),

                  // About Section
                  const Text(
                    'About',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _generatePetDescription(widget.pet),
                    style: TextStyle(
                      fontSize: 16,
                      height: 1.5,
                      color: Colors.grey.shade700,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Adoption Button
                  Consumer<AdoptionController>(
                    builder: (context, adoptionController, child) {
                      final currentUser = FirebaseAuth.instance.currentUser;
                      final hasPendingRequest = adoptionController.adoptions.any((adoption) =>
                          adoption.petId == widget.pet.petId &&
                          adoption.adopterId == currentUser?.uid &&
                          (adoption.status == 'requested' || adoption.status == 'approved'));

                      return SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: hasPendingRequest || _isRequestingAdoption
                              ? null
                              : () => _requestAdoption(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: _isRequestingAdoption
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                  ),
                                )
                              : Text(
                                  hasPendingRequest ? 'Adoption Requested' : 'Request Adoption',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard({required IconData icon, required String title, required String value, required Color color}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 24, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ],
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

  String _generatePetDescription(ShelterPetModel pet) {
    return '${pet.name} is a beautiful ${pet.age}-year-old ${pet.gender.toLowerCase()} ${pet.species.toLowerCase()} of ${pet.breed} breed. This lovely pet is currently ${pet.healthStatus.toLowerCase()} and looking for a forever home. ${pet.name} would make a wonderful addition to any loving family.';
  }

  Future<void> _requestAdoption(BuildContext context) async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Adoption Request'),
        content: Text('Are you sure you want to request adoption for ${widget.pet.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Request Adoption'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() {
        _isRequestingAdoption = true;
      });

      final adoptionController = context.read<AdoptionController>();
      final success = await adoptionController.createAdoptionRequest(
        petId: widget.pet.petId,
        shelterId: widget.pet.shelterId,
        adopterId: currentUser.uid,
        notes: 'I would love to adopt ${widget.pet.name}! I have a loving home ready.',
      );

      setState(() {
        _isRequestingAdoption = false;
      });

      if (success) {
        if (mounted) {
          showMessage(context, 'Adoption request sent successfully!');
          // Refresh the adoption controller to update the status
          adoptionController.loadAdopterAdoptions(currentUser.uid);
        }
      } else {
        if (mounted) {
          showMessage(
            context,
            adoptionController.error,
            isError: true,
          );
        }
      }
    }
  }
}