// controllers/adoptable_pet_controller.dart
import 'package:flutter/material.dart';
import 'package:pawfect_care/models/shelter_pet_model.dart';
import 'package:pawfect_care/services/adoptable_pet_service.dart';

class AdoptablePetController with ChangeNotifier {
  final AdoptablePetService _petService = AdoptablePetService();
  List<ShelterPetModel> _adoptablePets = [];
  bool _isLoading = false;
  String _error = '';
  bool _hasLoaded = false; // Add this flag

  List<ShelterPetModel> get adoptablePets => _adoptablePets;
  bool get isLoading => _isLoading;
  String get error => _error;
  bool get hasLoaded => _hasLoaded; // Add this getter

  // Load adoptable pets
  Future<void> loadAdoptablePets({int limit = 4}) async {
    if (_hasLoaded && _adoptablePets.isNotEmpty) return; // Don't reload if already loaded
    
    _isLoading = true;
    _error = '';
    notifyListeners();

    try {
      final pets = await _petService.getAdoptablePetsPaginated(limit: limit);
      _adoptablePets = pets;
      _hasLoaded = true; // Mark as loaded
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = 'Failed to load adoptable pets: $e';
      _hasLoaded = true; // Even if error, mark as loaded to prevent retries
      notifyListeners();
    }
  }

  // Stream of adoptable pets (real-time updates)
  Stream<List<ShelterPetModel>> getAdoptablePetsStream({int limit = 4}) {
    return _petService.getAdoptablePets(limit: limit);
  }

  void clearError() {
    _error = '';
    notifyListeners();
  }

  // Reset the loaded state if needed
  void reset() {
    _hasLoaded = false;
    _adoptablePets = [];
    notifyListeners();
  }
}