// widgets/profile_image_picker.dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:pawfect_care/controllers/user_controller.dart';

class ProfileImagePicker extends StatelessWidget {
  final UserController controller;

  const ProfileImagePicker({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Stack(
        children: [
          // Profile Image
          CircleAvatar(
            radius: 60,
            backgroundColor: Colors.grey[300],
            backgroundImage: _getProfileImage(),
            child: controller.isLoading
                ? const CircularProgressIndicator()
                : null,
          ),
          
          // Edit Button
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor,
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: const Icon(Iconsax.camera, color: Colors.white),
                onPressed: controller.isLoading ? null : () => _showImagePickerOptions(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  ImageProvider? _getProfileImage() {
    if (controller.selectedImage != null) {
      return FileImage(File(controller.selectedImage!.path));
    } else if (controller.currentUser?.photoUrl != null) {
      return NetworkImage(controller.currentUser!.photoUrl!);
    }
    return null;
  }

  void _showImagePickerOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.photo_library),
            title: const Text('Choose from Gallery'),
            onTap: () {
              Navigator.pop(context);
              controller.pickImage();
            },
          ),
          
        ],
      ),
    );
  }
}