// controllers/adoption_controller.dart
import 'package:flutter/material.dart';
import 'package:pawfect_care/controllers/auth_controller.dart';
import 'package:pawfect_care/models/adoption_model.dart';
import 'package:pawfect_care/services/adoption_service.dart';

class AdoptionController with ChangeNotifier {
  final AuthController _authController = AuthController();
  final AdoptionService _adoptionService = AdoptionService();
  List<Adoption> _adoptions = [];
  bool _isLoading = false;
  String _error = '';

  List<Adoption> get adoptions => _adoptions;
  bool get isLoading => _isLoading;
  String get error => _error;

  // Create adoption request
  Future<bool> createAdoptionRequest({
    required String petId,
    required String shelterId,
    required String adopterId,
    String? notes,
  }) async {
    _isLoading = true;
    _error = '';
    notifyListeners();

    try {
      // Check if there's already a pending request
      final hasPending = await _adoptionService.hasPendingRequest(adopterId, petId);
      if (hasPending) {
        _error = 'You already have a pending request for this pet';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      // When creating adoption request, include adopter name
      final adoption = Adoption(
        adoptionId: '',
        petId: petId,
        shelterId: shelterId,
        adopterId: _authController.getUser!.id,
        adopterName: _authController.getUser!.name,
        status: 'requested',
        notes: notes,
        requestDate: DateTime.now(),
      );

      await _adoptionService.createAdoptionRequest(adoption);
      _error = '';
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to create adoption request: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Load adoption requests for shelter (one-time load)
  Future<void> loadShelterAdoptions(String shelterId) async {
    _isLoading = true;
    _error = '';
    notifyListeners();

    try {
      _adoptions = await _adoptionService.getShelterAdoptions(shelterId);
      _error = '';
    } catch (e) {
      _error = 'Failed to load adoptions: $e';
      _adoptions = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load adoption requests for adopter (one-time load)
  Future<void> loadAdopterAdoptions(String adopterId) async {
    _isLoading = true;
    _error = '';
    notifyListeners();

    try {
      _adoptions = await _adoptionService.getAdopterAdoptions(adopterId);
      _error = '';
    } catch (e) {
      _error = 'Failed to load adoptions: $e';
      _adoptions = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load adoption requests for shelter - old method (keep for compatibility)
  Future<void> loadAdoptionsForShelter(String shelterId) async {
    await loadShelterAdoptions(shelterId);
  }

  // Stream of adoption requests for shelter
  Stream<List<Adoption>> getAdoptionsForShelterStream(String shelterId) {
    return _adoptionService.getAdoptionRequestsForShelter(shelterId);
  }

  // Stream of adoption requests for adopter
  Stream<List<Adoption>> getAdoptionsForAdopterStream(String adopterId) {
    return _adoptionService.getAdoptionRequestsForAdopter(adopterId);
  }

  // Update adoption status
  Future<bool> updateAdoptionStatus(String adoptionId, String status, {String? notes}) async {
    _isLoading = true;
    _error = '';
    notifyListeners();

    try {
      await _adoptionService.updateAdoptionStatus(adoptionId, status, notes: notes);
      _error = '';
      
      // Refresh the adoptions list after update
      if (_adoptions.isNotEmpty) {
        final index = _adoptions.indexWhere((adoption) => adoption.adoptionId == adoptionId);
        if (index != -1) {
          _adoptions[index] = _adoptions[index];
        }
      }
      
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to update adoption status: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Get adoption by ID
  Future<Adoption?> getAdoptionById(String adoptionId) async {
    try {
      return await _adoptionService.getAdoptionById(adoptionId);
    } catch (e) {
      _error = 'Failed to get adoption: $e';
      notifyListeners();
      return null;
    }
  }

  // Check if user has pending request for a pet
  Future<bool> hasPendingRequest(String petId) async {
    try {
      final currentUserId = _authController.getUser?.id;
      if (currentUserId == null) return false;
      
      return await _adoptionService.hasPendingRequest(currentUserId, petId);
    } catch (e) {
      return false;
    }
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
}