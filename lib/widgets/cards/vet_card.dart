import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:pawfect_care/models/user_model.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:pawfect_care/core/theme.dart';

class VetCard extends StatelessWidget {
  final UserModel vet;
  final VoidCallback onTap;
  
  const VetCard({super.key, required this.vet, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.symmetric(horizontal: 12,vertical: 5),
      color: AppTheme.primaryColor.withAlpha(20),
        elevation: 5,
        shadowColor: Colors.transparent,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            // Doctor Image with CachedNetworkImage
            ClipRRect(
              
              borderRadius: BorderRadius.circular(8),
              child: vet.photoUrl != null && vet.photoUrl!.isNotEmpty
                  ? Card(
                    elevation: 0,
                    color: Colors.white,
                    child: CachedNetworkImage(
                      
                        imageUrl: vet.photoUrl!,
                        height: 70,
                        width: 70,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          height: 70,
                          width: 70,
                          color: AppTheme.primaryColor.withOpacity(0.1),
                          child: Icon(
                            Icons.person,
                            color: AppTheme.primaryColor,
                            size: 30,
                          ),
                        ),
                        errorWidget: (context, url, error) => Container(
                          height: 70,
                          width: 70,
                          color: AppTheme.primaryColor.withOpacity(0.1),
                          child: Icon(
                            Icons.error,
                            color: AppTheme.errorColor,
                            size: 30,
                          ),
                        ),
                      ),
                  )
                  : Container(
                      height: 70,
                      width: 70,
                      color: AppTheme.primaryColor.withOpacity(0.1),
                      child: Icon(
                        Icons.person,
                        color: AppTheme.primaryColor,
                        size: 30,
                      ),
                    ),
            ),

            const SizedBox(width: 12),

            // Doctor Info
            Expanded(
              child: Column(
                spacing: 10,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Dr. ${vet.name}",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.onSurfaceColor,
                    ),
                  ),
                  Row(
                    children: [
                      Icon(Iconsax.verify5, color: AppTheme.secondaryColor,size: 16,),
                      Text(
                        "Veterinarian",
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  
                ],
              ),
            ),

            // Fees and Button
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: AppTheme.onPrimaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 8),
              ),
              onPressed: onTap,
              child: const Text(
                "Book Now",
              ),
            ),
          ],
        ),
      ),
    );
  }
}