// controllers/shelter_pet_controller.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pawfect_care/models/shelter_pet_model.dart';
import 'package:pawfect_care/services/shelter_pet_service.dart';
import 'package:pawfect_care/services/image_upload_service.dart';

class ShelterPetController with ChangeNotifier {
  final ShelterPetService _petService = ShelterPetService();
  final ImageUploadService _imageUploadService = ImageUploadService();
  final ImagePicker _imagePicker = ImagePicker();
  
  String? _errorMessage;
  bool _isLoading = false;
  XFile? _selectedImage;

  String? get getErrorMessage => _errorMessage;
  bool get isLoading => _isLoading;
  XFile? get selectedImage => _selectedImage;

  // Pick image from gallery
  Future<void> pickImageFromGallery() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 800,
        maxHeight: 800,
      );

      if (image != null) {
        _selectedImage = image;
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = 'Failed to pick image from gallery: $e';
      notifyListeners();
    }
  }

  // Capture image from camera
  Future<void> captureImageFromCamera() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
        maxWidth: 800,
        maxHeight: 800,
      );

      if (image != null) {
        _selectedImage = image;
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = 'Failed to capture image: $e';
      notifyListeners();
    }
  }

  // Remove selected image
  void removeSelectedImage() {
    _selectedImage = null;
    notifyListeners();
  }

  // Upload pet image
  Future<String?> uploadPetImage(String petId) async {
    if (_selectedImage == null) return null;

    try {
      _isLoading = true;
      notifyListeners();

      final file = File(_selectedImage!.path);
      final imageUrl = await _imageUploadService.uploadImage(
        imageFile: file,
        bucketName: 'shelter-pets',
        filePath: 'pets/$petId',
        fileName: 'profile_${DateTime.now().millisecondsSinceEpoch}.jpg',
      );

      return imageUrl;
    } catch (e) {
      _errorMessage = 'Failed to upload image: $e';
      notifyListeners();
      return null;
    } finally {
      _isLoading = false;
    }
  }

  // Add pet for adoption with image upload
  Future<bool> addPetForAdoption(ShelterPetModel pet) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      String? finalPhotoUrl;
      
      // Upload image if selected
      if (_selectedImage != null) {
        final uploadedUrl = await uploadPetImage(pet.petId);
        if (uploadedUrl != null) {
          finalPhotoUrl = uploadedUrl;
        }
      }

      // Create pet with the actual image URL
      final petWithImage = ShelterPetModel(
        petId: pet.petId,
        shelterId: pet.shelterId,
        name: pet.name,
        species: pet.species,
        breed: pet.breed,
        age: pet.age,
        gender: pet.gender,
        healthStatus: pet.healthStatus,
        photoUrl: finalPhotoUrl,
        createdAt: pet.createdAt,
        adoptionStatus: pet.adoptionStatus,
      );

      await _petService.addPetForAdoption(petWithImage);
      
      // Clear selected image
      _selectedImage = null;
      
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // controllers/shelter_pet_controller.dart - Add this method
Future<ShelterPetModel?> getPetById(String petId) async {
  try {
    return await _petService.getPetById(petId);
  } catch (e) {
    _errorMessage = 'Failed to get pet details: $e';
    notifyListeners();
    return null;
  }
}

  // Get pets by shelter
  Stream<List<ShelterPetModel>> getPetsByShelter(String shelterId) {
    return _petService.getPetsByShelter(shelterId);
  }

  // Get available pets by shelter
  Stream<List<ShelterPetModel>> getAvailablePetsByShelter(String shelterId) {
    return _petService.getAvailablePetsByShelter(shelterId);
  }

  // Update pet
  Future<bool> updatePet(ShelterPetModel pet) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _petService.updatePet(pet);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Delete pet
  Future<bool> deletePet(String petId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _petService.deletePet(petId);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Mark pet as adopted
  Future<bool> markAsAdopted(String petId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _petService.markAsAdopted(petId);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}