import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pawfect_care/models/pet_model.dart';
import 'package:pawfect_care/models/shelter_pet_model.dart';
import 'package:pawfect_care/services/image_upload_service.dart';
import 'package:pawfect_care/services/pet_service.dart';

class PetController with ChangeNotifier {
  final PetService _petService = PetService();
  final ImageUploadService _imageUploadService = ImageUploadService();
  
  // State variables
  List<Pet> _pets = [];
  bool _isLoading = false;
  String _error = '';
  Pet? _selectedPet;
  final ImagePicker _imagePicker = ImagePicker();


  
  // Add this state variable
  XFile? _selectedImage;

  // Getter for selected image
  XFile? get selectedImage => _selectedImage;

  // Getters
  List<Pet> get pets => _pets;
  bool get isLoading => _isLoading;
  String get error => _error;
  Pet? get selectedPet => _selectedPet;

  // Load all pets for a specific owner
  Future<void> loadPets(String ownerId) async {
    _setLoading(true);
    _error = '';

    try {
      _pets = await _petService.getPetsByOwner(ownerId);
      _error = '';
    } catch (e) {
      _error = 'Failed to load pets: $e';
      _pets = [];
    } finally {
      _setLoading(false);
    }
  }

  // Stream pets for real-time updates
  Stream<List<Pet>> streamPets(String ownerId) {
    return _petService.streamPetsByOwner(ownerId);
  }

  
  // Add this method to your existing PetController class
Future<bool> transferPetFromShelter(ShelterPetModel shelterPet, String newOwnerId) async {
  _isLoading = true;
  _error = '';
  notifyListeners();

  try {
    final pet = await _petService.transferPetFromShelter(shelterPet, newOwnerId);
    
    // Add the transferred pet to local list
    _pets.add(pet);
    
    _error = '';
    notifyListeners();
    return true;
  } catch (e) {
    _error = 'Failed to transfer pet: $e';
    notifyListeners();
    return false;
  } finally {
    _isLoading = false;
  }
}

  
  // Delete a pet
  Future<bool> deletePet(String petId) async {
    _setLoading(true);
    _error = '';

    try {
      await _petService.deletePet(petId);
      
      // Remove the pet from our local list
      _pets.removeWhere((pet) => pet.petId == petId);
      
      // If this was the selected pet, clear selection
      if (_selectedPet?.petId == petId) {
        _selectedPet = null;
      }
      
      _error = '';
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to delete pet: $e';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Get a specific pet by ID
  Future<Pet?> getPetById(String petId) async {
    _setLoading(true);
    _error = '';

    try {
      final pet = await _petService.getPetById(petId);
      _selectedPet = pet;
      _error = '';
      return pet;
    } catch (e) {
      _error = 'Failed to get pet: $e';
      _selectedPet = null;
      return null;
    } finally {
      _setLoading(false);
    }
  }


  // Method to pick image
  Future<void> pickImage() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 800,
      );

      if (image != null) {
        _selectedImage = image;
        notifyListeners();
      }
    } catch (e) {
      _error = 'Failed to pick image: $e';
      notifyListeners();
    }
  }

  // Method to remove selected image
  void removeSelectedImage() {
    _selectedImage = null;
    notifyListeners();
  }

  // Method to upload pet image
  Future<String?> uploadPetImage(String petId) async {
    if (_selectedImage == null) return null;

    try {
      _setLoading(true);
      
      final file = File(_selectedImage!.path);
      final imageUrl = await _imageUploadService.uploadImage(
        imageFile: file,
        bucketName: 'pet-images',
        filePath: 'pets/$petId',
        fileName: 'profile_${DateTime.now().millisecondsSinceEpoch}.jpg',
      );

      return imageUrl;
    } catch (e) {
      _error = 'Failed to upload image: $e';
      return null;
    } finally {
      _setLoading(false);
    }
  }

  // Update the addPet method to handle image upload
  Future<bool> addPet(Pet pet) async {
    _setLoading(true);
    _error = '';

    try {
      final petId = await _petService.createPet(pet);
      
      // Upload image if selected
      String? finalPhotoUrl = pet.photoUrl;
      if (_selectedImage != null) {
        final uploadedUrl = await uploadPetImage(petId);
        if (uploadedUrl != null) {
          finalPhotoUrl = uploadedUrl;
          
          // Update the pet with the actual image URL
          await _petService.updatePet(Pet(
            petId: petId,
            ownerId: pet.ownerId,
            name: pet.name,
            species: pet.species,
            breed: pet.breed,
            age: pet.age,
            gender: pet.gender,
            photoUrl: uploadedUrl,
            healthStatus: pet.healthStatus,
            createdAt: pet.createdAt,
          ));
        }
      }

      // Add the new pet to our local list with the generated ID
      _pets.add(Pet(
        petId: petId,
        ownerId: pet.ownerId,
        name: pet.name,
        species: pet.species,
        breed: pet.breed,
        age: pet.age,
        gender: pet.gender,
        photoUrl: finalPhotoUrl,
        healthStatus: pet.healthStatus,
        createdAt: pet.createdAt,
      ));
      
      // Clear selected image
      _selectedImage = null;
      
      _error = '';
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to add pet: $e';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Update the updatePet method to handle image upload
  Future<bool> updatePet(Pet pet) async {
    _setLoading(true);
    _error = '';

    try {
      String? finalPhotoUrl = pet.photoUrl;
      
      // Upload new image if selected
      if (_selectedImage != null) {
        final uploadedUrl = await uploadPetImage(pet.petId);
        if (uploadedUrl != null) {
          finalPhotoUrl = uploadedUrl;
        }
      }

      // Create updated pet with potentially new photo URL
      final updatedPet = Pet(
        petId: pet.petId,
        ownerId: pet.ownerId,
        name: pet.name,
        species: pet.species,
        breed: pet.breed,
        age: pet.age,
        gender: pet.gender,
        photoUrl: finalPhotoUrl,
        healthStatus: pet.healthStatus,
        createdAt: pet.createdAt,
      );

      await _petService.updatePet(updatedPet);
      
      // Update the pet in our local list
      final index = _pets.indexWhere((p) => p.petId == pet.petId);
      if (index != -1) {
        _pets[index] = updatedPet;
      }
      
      // If this is the selected pet, update it too
      if (_selectedPet?.petId == pet.petId) {
        _selectedPet = updatedPet;
      }
      
      // Clear selected image
      _selectedImage = null;
      
      _error = '';
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to update pet: $e';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Filter pets by species
  Future<List<Pet>> filterPetsBySpecies(String ownerId, String species) async {
    _setLoading(true);
    _error = '';

    try {
      final filteredPets = await _petService.getPetsBySpecies(ownerId, species);
      _error = '';
      return filteredPets;
    } catch (e) {
      _error = 'Failed to filter pets: $e';
      return [];
    } finally {
      _setLoading(false);
    }
  }

  // Search pets by name
  Future<List<Pet>> searchPets(String ownerId, String query) async {
    _setLoading(true);
    _error = '';

    try {
      final searchResults = await _petService.searchPets(ownerId, query);
      _error = '';
      return searchResults;
    } catch (e) {
      _error = 'Failed to search pets: $e';
      return [];
    } finally {
      _setLoading(false);
    }
  }

  // Select a pet for detailed view/edit
  void selectPet(Pet pet) {
    _selectedPet = pet;
    notifyListeners();
  }

  // Clear selected pet
  void clearSelectedPet() {
    _selectedPet = null;
    notifyListeners();
  }

  // Clear error message
  void clearError() {
    _error = '';
    notifyListeners();
  }

  // Helper method to set loading state
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  // Check if a pet exists with the given name for the owner
  bool petExists(String ownerId, String petName) {
    return _pets.any((pet) => 
      pet.ownerId == ownerId && 
      pet.name.toLowerCase() == petName.toLowerCase()
    );
  }

  // Get pets count
  int get petsCount => _pets.length;

  // Get pets by health status
  List<Pet> getPetsByHealthStatus(String status) {
    return _pets.where((pet) => pet.healthStatus == status).toList();
  }
}