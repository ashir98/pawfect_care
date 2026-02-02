// views/shelter/profile/shelter_profile_image_picker.dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:pawfect_care/controllers/user_controller.dart';

class ShelterProfileImagePicker extends StatelessWidget {
  final UserController controller;

  const ShelterProfileImagePicker({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Stack(
        children: [
          // Profile Image
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.grey.shade300,
                width: 3,
              ),
            ),
            child: ClipOval(
              child: _getProfileImage(),
            ),
          ),
          
          // Edit Button
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: IconButton(
                icon: const Icon(Iconsax.camera, color: Colors.white, size: 18),
                onPressed: controller.isLoading ? null : () => _showImagePickerOptions(context),
              ),
            ),
          ),

          // Loading Overlay
          if (controller.isLoading)
            Positioned.fill(
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.black54,
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _getProfileImage() {
    if (controller.selectedImage != null) {
      return Image.file(
        File(controller.selectedImage!.path),
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
      );
    } else if (controller.currentUser?.photoUrl != null && 
               controller.currentUser!.photoUrl!.isNotEmpty) {
      return Image.network(
        controller.currentUser!.photoUrl!,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (context, error, stackTrace) {
          return _buildPlaceholderIcon();
        },
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Center(
            child: CircularProgressIndicator(
              value: loadingProgress.expectedTotalBytes != null
                  ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                  : null,
            ),
          );
        },
      );
    } else {
      return _buildPlaceholderIcon();
    }
  }

  Widget _buildPlaceholderIcon() {
    return Container(
      color: Colors.grey.shade200,
      child: const Center(
        child: Icon(
          Iconsax.building,
          size: 40,
          color: Colors.grey,
        ),
      ),
    );
  }

  void _showImagePickerOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Iconsax.gallery),
              title: const Text('Choose from Gallery'),
              onTap: () {
                Navigator.pop(context);
                controller.pickImage();
              },
            ),
            ListTile(
              leading: const Icon(Iconsax.camera),
              title: const Text('Take a Photo'),
              onTap: () {
                Navigator.pop(context);
                // You can add camera functionality here if needed
                controller.pickImage();
              },
            ),
          ],
        ),
      ),
    );
  }
}