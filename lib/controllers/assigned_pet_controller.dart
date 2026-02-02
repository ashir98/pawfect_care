// controllers/assigned_pets_controller.dart
import 'package:flutter/foundation.dart';
import 'package:pawfect_care/models/pet_model.dart';
import 'package:pawfect_care/services/pet_service.dart';

class AssignedPetsController with ChangeNotifier {
  final PetService _petService = PetService();
  
  // State variables
  List<Pet> _assignedPets = [];
  bool _isLoading = false;
  String _error = '';

  // Getters
  List<Pet> get assignedPets => _assignedPets;
  bool get isLoading => _isLoading;
  String get error => _error;

  // Load assigned pets for veterinarian
// controllers/assigned_pets_controller.dart
// This should work fine as is - it just calls the service method
Future<void> loadAssignedPets(String vetId) async {
  _setLoading(true);
  _error = '';

  try {
    _assignedPets = await _petService.getAssignedPetsForVet(vetId);
    _error = '';
  } catch (e) {
    _error = 'Failed to load assigned pets: $e';
    _assignedPets = [];
  } finally {
    _setLoading(false);
  }
}
  // Get pet by ID
  Future<Pet?> getPetById(String petId) async {
    _setLoading(true);
    _error = '';

    try {
      final pet = await _petService.getPetById(petId);
      _error = '';
      return pet;
    } catch (e) {
      _error = 'Failed to get pet: $e';
      return null;
    } finally {
      _setLoading(false);
    }
  }

  // Clear error
  void clearError() {
    _error = '';
    notifyListeners();
  }

  // Helper method to set loading state
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
}