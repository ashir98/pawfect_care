// views/shelter/add_pet_form_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:pawfect_care/controllers/shelter_pet_controller.dart';
import 'package:pawfect_care/models/shelter_pet_model.dart';
import 'package:pawfect_care/helper/helper.dart';
import 'package:iconsax/iconsax.dart';
import 'package:pawfect_care/core/theme.dart';

class AddPetFormScreen extends StatefulWidget {
  final String shelterId;

  const AddPetFormScreen({super.key, required this.shelterId});

  @override
  State<AddPetFormScreen> createState() => _AddPetFormScreenState();
}

class _AddPetFormScreenState extends State<AddPetFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _speciesController = TextEditingController();
  final TextEditingController _breedController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _healthController = TextEditingController();
  String _gender = 'Male';

  final List<String> _genders = ['Male', 'Female'];
  final List<String> _speciesList = ['Dog', 'Cat', 'Bird', 'Rabbit', 'Other'];

  @override
  Widget build(BuildContext context) {
    var petController = Provider.of<ShelterPetController>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Add Pet for Adoption",
          style: Theme.of(context).appBarTheme.titleTextStyle,
        ),
        backgroundColor: AppTheme.primaryColor,
        actions: [
          if (petController.selectedImage != null)
            IconButton(
              icon: Icon(Iconsax.trash, color: AppTheme.onPrimaryColor),
              onPressed: () => petController.removeSelectedImage(),
              tooltip: 'Remove Photo',
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Pet Image Upload
              _buildImageSection(petController),
              const SizedBox(height: 24),

              // Pet Name
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Pet Name*',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: Icon(Iconsax.pet, color: AppTheme.primaryColor),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter pet name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Species Dropdown
              DropdownButtonFormField<String>(
                initialValue: _speciesController.text.isNotEmpty 
                    ? _speciesController.text 
                    : null,
                decoration: InputDecoration(
                  labelText: 'Species*',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: Icon(Iconsax.category, color: AppTheme.primaryColor),
                ),
                items: _speciesList.map((String species) {
                  return DropdownMenuItem<String>(
                    value: species,
                    child: Text(species),
                  );
                }).toList(),
                onChanged: (String? value) {
                  setState(() {
                    _speciesController.text = value!;
                  });
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please select species';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Breed
              TextFormField(
                controller: _breedController,
                decoration: InputDecoration(
                  labelText: 'Breed*',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: Icon(Iconsax.emoji_happy, color: AppTheme.primaryColor),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter breed';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Age
              TextFormField(
                controller: _ageController,
                decoration: InputDecoration(
                  labelText: 'Age (years)*',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: Icon(Iconsax.cake, color: AppTheme.primaryColor),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter age';
                  }
                  if (int.tryParse(value) == null) {
                    return 'Please enter a valid number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Gender Dropdown
              DropdownButtonFormField<String>(
                initialValue: _gender,
                decoration: InputDecoration(
                  labelText: 'Gender*',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: Icon(Iconsax.user, color: AppTheme.primaryColor),
                ),
                items: _genders.map((String gender) {
                  return DropdownMenuItem<String>(
                    value: gender,
                    child: Text(gender),
                  );
                }).toList(),
                onChanged: (String? value) {
                  setState(() {
                    _gender = value!;
                  });
                },
              ),
              const SizedBox(height: 16),

              // Health Status
              DropdownButtonFormField<String>(
                
                initialValue: _healthController.text.isNotEmpty 
                    ? _healthController.text 
                    : 'Healthy',
                decoration: InputDecoration(
                  labelText: 'Health Status*',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: Icon(Iconsax.health, color: AppTheme.primaryColor),
                ),
                items: ['Healthy', 'Sick', 'Critical'].map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (value) {
                  _healthController.text = value!;
                },
              ),
              const SizedBox(height: 24),

              // Error Message
              if (petController.getErrorMessage != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.errorColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.errorColor.withOpacity(0.3)),
                  ),
                  child: Text(
                    petController.getErrorMessage!,
                    style: TextStyle(
                      color: AppTheme.errorColor,
                      fontSize: 14,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),

              const SizedBox(height: 16),

              // Submit Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: petController.isLoading
                      ? null
                      : () async {
                          if (_formKey.currentState!.validate()) {
                            final pet = ShelterPetModel(
                              petId: DateTime.now().millisecondsSinceEpoch.toString(),
                              shelterId: widget.shelterId,
                              name: _nameController.text,
                              species: _speciesController.text,
                              breed: _breedController.text,
                              age: int.parse(_ageController.text),
                              gender: _gender,
                              healthStatus: _healthController.text,
                              photoUrl: '', // Will be updated after image upload
                              createdAt: DateTime.now(),
                              adoptionStatus: 'available',
                            );

                            showLoading(context);
                            final success = await petController.addPetForAdoption(pet);
                            hideLoading(context);

                            if (success) {
                              showMessage(context, 'Pet added successfully!');
                              Navigator.pop(context);
                            } else {
                              showMessage(
                                context,
                                petController.getErrorMessage ?? 'Failed to add pet',
                                isError: true,
                              );
                            }
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: AppTheme.onPrimaryColor,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 4,
                  ),
                  child: petController.isLoading
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(AppTheme.onPrimaryColor),
                          ),
                        )
                      : Text(
                          'Add Pet for Adoption',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImageSection(ShelterPetController controller) {
    return Column(
      children: [
        // Image Preview
        Container(
          width: 150,
          height: 150,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.primaryColor.withOpacity(0.3)),
            color: Colors.grey.shade100,
          ),
          child: controller.selectedImage != null
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.file(
                    File(controller.selectedImage!.path),
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: double.infinity,
                  ),
                )
              : Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Iconsax.gallery,
                        size: 40,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Add Photo',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
        ),
        const SizedBox(height: 16),

        // Upload Buttons
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton.icon(
              onPressed: () => _pickImageFromGallery(controller),
              icon: Icon(Iconsax.gallery, size: 18),
              label: Text('Gallery'),
              style: ElevatedButton.styleFrom(
                elevation: 0,
                shadowColor: Colors.transparent,
                backgroundColor: AppTheme.primaryColor.withOpacity(0.3),
                foregroundColor: AppTheme.primaryColor,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(width: 12),
            ElevatedButton.icon(
              onPressed: () => _captureImageFromCamera(controller),
              icon: Icon(Iconsax.camera, size: 18),
              label: Text('Camera'),
              style: ElevatedButton.styleFrom(
                elevation: 0,
                shadowColor: Colors.transparent,
                backgroundColor: AppTheme.secondaryColor.withOpacity(0.3),
                foregroundColor: AppTheme.secondaryColor,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _pickImageFromGallery(ShelterPetController controller) async {
    try {
      await controller.pickImageFromGallery();
    } catch (e) {
      showMessage(context, 'Failed to pick image: $e', isError: true);
    }
  }

  void _captureImageFromCamera(ShelterPetController controller) async {
    try {
      await controller.captureImageFromCamera();
    } catch (e) {
      showMessage(context, 'Failed to capture image: $e', isError: true);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _speciesController.dispose();
    _breedController.dispose();
    _ageController.dispose();
    _healthController.dispose();
    super.dispose();
  }
}