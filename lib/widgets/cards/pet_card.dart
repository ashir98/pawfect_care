// widgets/pet_card.dart
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:pawfect_care/core/theme.dart';
import 'package:iconsax/iconsax.dart';
import 'package:pawfect_care/models/pet_model.dart';

class PetCard extends StatelessWidget {
  final Pet pet;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const PetCard({
    super.key,
    required this.pet,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 200,
      child: Card(
        color: AppTheme.primaryColor.withAlpha(20),
        elevation: 5,
        shadowColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Pet Image
                Expanded(
                  child: SizedBox(
                    width: double.infinity,
                    height: double.infinity,
                    child: Card(
                      clipBehavior: Clip.antiAliasWithSaveLayer,
                      shadowColor: Colors.transparent,
                      color: Colors.white,
                      elevation: 0,
                     child: pet.photoUrl.isNotEmpty && _isValidUrl(pet.photoUrl)
    ? CachedNetworkImage(
      width: double.infinity,
      
        imageUrl: pet.photoUrl,
        fit: BoxFit.cover,
        placeholder: (context, url) => Center(
          
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Iconsax.pet,
                color: AppTheme.primaryColor,
                size: 32,
              ),
              SizedBox(height: 4),
              Text(
                'Loading...',
                style: TextStyle(fontSize: 10),
              ),
            ],
          ),
        ),
        errorWidget: (context, url, error) {
          print('Image loading failed: $error');
          return _buildFallbackImage();
        },
      )
    : _buildFallbackImage(),
                    ),
                  ),
                ),
                
                // Pet Details
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Pet Name
                      Text(
                        pet.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.onSurfaceColor,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      
                      const SizedBox(height: 4),
                      
                      // Pet Breed and Species
                      Text(
                        '${pet.species} • ${pet.breed}',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey[600],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      
                      const SizedBox(height: 4),
                      
                      // Pet Age and Gender
                      Text(
                        '${pet.age} yrs • ${pet.gender}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[500],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      
                      const SizedBox(height: 8),
                      
                      // Health Status
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _getHealthStatusBackgroundColor(pet.healthStatus),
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
                            const SizedBox(width: 4),
                            Text(
                              pet.healthStatus,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: _getHealthStatusColor(pet.healthStatus),
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 8),
                      
                      // Options Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () => _showOptionsMenu(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryColor,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                          ),
                          child: const Text(
                            'Manage',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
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

  void _showOptionsMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Iconsax.eye, color: AppTheme.primaryColor),
              title: const Text('View Details'),
              onTap: () {
                Navigator.pop(context);
                onTap();
              },
            ),
            ListTile(
              leading: const Icon(Iconsax.edit, color: Colors.blue),
              title: const Text('Edit Pet'),
              onTap: () {
                Navigator.pop(context);
                onEdit();
              },
            ),
            ListTile(
              leading: const Icon(Iconsax.trash, color: Colors.red),
              title: const Text('Delete Pet'),
              onTap: () {
                Navigator.pop(context);
                onDelete();
              },
            ),
          ],
        ),
      ),
    );
  }


  Widget _buildFallbackImage() {
  return Center(
    child: Icon(
      Iconsax.pet,
      color: AppTheme.primaryColor,
      size: 32,
    ),
  );
}

bool _isValidUrl(String url) {
  return url.isNotEmpty && 
         url.startsWith('http') && 
         Uri.tryParse(url) != null;
}
}