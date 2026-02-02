import 'dart:io';

import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pawfect_care/core/theme.dart';
import 'package:pawfect_care/helper/navigation.dart';
import 'package:provider/provider.dart';
import 'package:pawfect_care/controllers/pet_controller.dart';
import 'package:pawfect_care/models/pet_model.dart';

class AddEditPetScreen extends StatefulWidget {
  final String ownerId;
  final Pet? pet;

  const AddEditPetScreen({super.key, required this.ownerId, this.pet});

  @override
  State<AddEditPetScreen> createState() => _AddEditPetScreenState();
}

class _AddEditPetScreenState extends State<AddEditPetScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _speciesController = TextEditingController();
  final _breedController = TextEditingController();
  final _ageController = TextEditingController();
  final _healthStatusController = TextEditingController();

  String _gender = 'Male';
  String _photoUrl = '';

  @override
  void initState() {
    super.initState();
    if (widget.pet != null) {
      _nameController.text = widget.pet!.name;
      _speciesController.text = widget.pet!.species;
      _breedController.text = widget.pet!.breed;
      _ageController.text = widget.pet!.age.toString();
      _gender = widget.pet!.gender;
      _healthStatusController.text = widget.pet!.healthStatus;
      _photoUrl = widget.pet!.photoUrl;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _speciesController.dispose();
    _breedController.dispose();
    _ageController.dispose();
    _healthStatusController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: AppTheme.onPrimaryColor,
        title: Text(widget.pet == null ? 'Add Pet' : 'Edit Pet'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildPhotoSection(context),
              const SizedBox(height: 20),
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Pet Name',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: Icon(Iconsax.pet, color: AppTheme.primaryColor),
                  filled: true,
                  fillColor: AppTheme.surfaceColor,
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter pet name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _speciesController,
                decoration: InputDecoration(
                  labelText: 'Species',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: Icon(Iconsax.category, color: AppTheme.primaryColor),
                  filled: true,
                  fillColor: AppTheme.surfaceColor,
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter species';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _breedController,
                decoration: InputDecoration(
                  labelText: 'Breed',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: Icon(Iconsax.category, color: AppTheme.primaryColor),
                  filled: true,
                  fillColor: AppTheme.surfaceColor,
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter breed';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _ageController,
                decoration: InputDecoration(
                  labelText: 'Age (years)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: Icon(Iconsax.cake, color: AppTheme.primaryColor),
                  filled: true,
                  fillColor: AppTheme.surfaceColor,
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
              DropdownButtonFormField<String>(
                initialValue: _gender,
                decoration: InputDecoration(
                  labelText: 'Gender',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: Icon(Iconsax.user, color: AppTheme.primaryColor),
                  filled: true,
                  fillColor: AppTheme.surfaceColor,
                ),
                items: ['Male', 'Female'].map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _gender = value!;
                  });
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _healthStatusController.text.isNotEmpty 
                    ? _healthStatusController.text 
                    : 'Healthy',
                decoration: InputDecoration(
                  labelText: 'Health Status',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: Icon(Iconsax.health, color: AppTheme.primaryColor),
                  filled: true,
                  fillColor: AppTheme.surfaceColor,
                ),
                items: ['Healthy', 'Sick', 'Critical'].map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (value) {
                  _healthStatusController.text = value!;
                },
              ),
              const SizedBox(height: 24),
              Consumer<PetController>(
                builder: (context, controller, child) {
                  return SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: controller.isLoading ? null : _submitForm,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor,
                        foregroundColor: AppTheme.onPrimaryColor,
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: controller.isLoading
                          ? SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppTheme.onPrimaryColor,
                              ),
                            )
                          : Text(
                              widget.pet == null ? 'Add Pet' : 'Update Pet',
                              style: TextStyle(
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
      ),
    );
  }

  Widget _buildPhotoSection(BuildContext context) {
    return Consumer<PetController>(
      builder: (context, controller, child) {
        final hasSelectedImage = controller.selectedImage != null;
        final hasExistingImage = _photoUrl.isNotEmpty;
        
        return Column(
          children: [
            Stack(
              children: [
                CircleAvatar(
                  radius: 60,
                  backgroundColor: AppTheme.surfaceColor,
                  backgroundImage: hasSelectedImage
                      ? FileImage(File(controller.selectedImage!.path))
                      : hasExistingImage
                          ? NetworkImage(_photoUrl)
                          : null,
                  child: !hasSelectedImage && !hasExistingImage
                      ? Icon(Iconsax.camera, size: 40, color: AppTheme.primaryColor.withOpacity(0.5))
                      : null,
                ),
                if (controller.isLoading)
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(60),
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
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: controller.isLoading ? null : () => _pickImage(context),
                  icon: Icon(Iconsax.camera, size: 18),
                  label: Text('Choose Photo'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: AppTheme.onPrimaryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                if (hasSelectedImage || hasExistingImage)
                  const SizedBox(width: 8),
                if (hasSelectedImage || hasExistingImage)
                  ElevatedButton.icon(
                    onPressed: controller.isLoading ? null : () => _removeImage(context),
                    icon: Icon(Iconsax.trash, size: 18),
                    label: Text('Remove'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.errorColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }

  Future<void> _pickImage(BuildContext context) async {
    final controller = context.read<PetController>();
    await controller.pickImage();
  }

  void _removeImage(BuildContext context) {
    final controller = context.read<PetController>();
    controller.removeSelectedImage();
    setState(() {
      _photoUrl = '';
    });
  }

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      final controller = context.read<PetController>();
      
      final pet = Pet(
        petId: widget.pet?.petId ?? '',
        ownerId: widget.ownerId,
        name: _nameController.text,
        species: _speciesController.text,
        breed: _breedController.text,
        age: int.parse(_ageController.text),
        gender: _gender,
        photoUrl: _photoUrl,
        healthStatus: _healthStatusController.text,
        createdAt: widget.pet?.createdAt ?? DateTime.now(),
      );

      bool success;
      if (widget.pet == null) {
        success = await controller.addPet(pet);
      } else {
        success = await controller.updatePet(pet);
      }

      if (success && context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.pet == null 
                ? 'Pet added successfully' 
                : 'Pet updated successfully'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      } else if (!success && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(controller.error),
            backgroundColor: AppTheme.errorColor,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    }
  }
}