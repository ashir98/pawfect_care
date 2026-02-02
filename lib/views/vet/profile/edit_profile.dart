// views/vet/edit_vet_profile.dart
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:pawfect_care/core/theme.dart';
import 'package:pawfect_care/views/pet_owner/profile/profile_image_picker.dart';
import 'package:provider/provider.dart';
import 'package:pawfect_care/controllers/user_controller.dart';

class EditVetProfilePage extends StatefulWidget {
  final String userId;

  const EditVetProfilePage({super.key, required this.userId});

  @override
  State<EditVetProfilePage> createState() => _EditVetProfilePageState();
}

class _EditVetProfilePageState extends State<EditVetProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController();
    _phoneController = TextEditingController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final controller = context.read<UserController>();
      controller.loadUserData(widget.userId);
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profile'),
      ),
      body: Consumer<UserController>(
        builder: (context, controller, child) {
          if (controller.isLoading && controller.currentUser == null) {
            return const Center(child: CircularProgressIndicator());
          }

          if (controller.currentUser != null) {
            // Initialize controllers with current values
            if (_nameController.text.isEmpty) {
              _nameController.text = controller.currentUser!.name;
            }
            if (_phoneController.text.isEmpty) {
              _phoneController.text = controller.currentUser!.phone ?? '';
            }
          }

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: ListView(
                children: [
                  // Profile Image Picker
                  ProfileImagePicker(controller: controller),
                  
                  const SizedBox(height: 24),
                  
                  // Name Field
                  TextFormField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      labelText: "Full Name",
                      prefixIcon: Icon(Iconsax.user, color: AppTheme.primaryColor),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your name';
                      }
                      return null;
                    },
                  ),
                  
                  const SizedBox(height: 16),

                  // Phone Field
                  TextFormField(
                    controller: _phoneController,
                    decoration: InputDecoration(
                      labelText: "Phone Number",
                      prefixIcon: Icon(Iconsax.call, color: AppTheme.primaryColor),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    keyboardType: TextInputType.phone,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your phone number';
                      }
                      if (value.length < 10) {
                        return 'Please enter a valid phone number';
                      }
                      return null;
                    },
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Error Message
                  if (controller.error.isNotEmpty)
                    Text(
                      controller.error,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  
                  const SizedBox(height: 16),
                  
                  // Save Button
                  ElevatedButton(
                    onPressed: controller.isLoading ? null : _saveProfile,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: controller.isLoading
                        ? const CircularProgressIndicator()
                        : const Text('Save Changes'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    final controller = context.read<UserController>();
    String? photoUrl;

    // Upload new image if selected
    if (controller.selectedImage != null) {
      photoUrl = await controller.uploadProfileImage();
      if (photoUrl == null) return; // Upload failed
    }

    final success = await controller.updateProfile(
      name: _nameController.text,
      phone: _phoneController.text,
      photoUrl: photoUrl,
    );

    if (success && mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated successfully'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }
}