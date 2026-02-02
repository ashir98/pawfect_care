import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:pawfect_care/core/theme.dart';
import 'package:iconsax/iconsax.dart';
import 'package:pawfect_care/models/shelter_pet_model.dart';

class AdoptablePetCard extends StatelessWidget {
  final ShelterPetModel pet;
  final void Function()? onTap;
  
  const AdoptablePetCard({
    super.key, 
    required this.pet, 
    required this.onTap
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 200,
      child: Card(
        color: AppTheme.primaryColor.withAlpha(20),
        elevation: 2,
        shadowColor: AppTheme.primaryColor.withAlpha(20),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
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
                    child: pet.photoUrl != null && pet.photoUrl!.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: pet.photoUrl!,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Center(
                            child: Icon(
                              Iconsax.pet,
                              color: AppTheme.primaryColor,
                              size: 32,
                            ),
                          ),
                          errorWidget: (context, url, error) => Center(
                            child: Icon(
                              Iconsax.pet,
                              color: AppTheme.errorColor,
                              size: 32,
                            ),
                          ),
                        )
                      : Center(
                          child: Icon(
                            Iconsax.pet,
                            color: AppTheme.primaryColor,
                            size: 32,
                          ),
                        ),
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
                    
                    // Adopt Me Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: onTap,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.secondaryColor,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                        child: const Text(
                          'Adopt Me',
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
    );
  }
}