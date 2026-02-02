// controllers/availability_controller.dart
import 'package:flutter/foundation.dart';
import 'package:pawfect_care/models/availability_model.dart';
import 'package:pawfect_care/services/availability_service.dart';

class AvailabilityController with ChangeNotifier {
  final AvailabilityService _availabilityService = AvailabilityService();
  
  // State variables
  List<AvailabilitySlot> _availableSlots = [];
  bool _isLoading = false;
  String _error = '';

  // Getters
  List<AvailabilitySlot> get availableSlots => _availableSlots;
  bool get isLoading => _isLoading;
  String get error => _error;

// controllers/availability_controller.dart
// Add this method to get all slots
Future<void> getAllVeterinarianSlots(String vetId) async {
  _setLoading(true);
  _error = '';

  try {
    _availableSlots = await _availabilityService.getAllVeterinarianSlots(vetId);
    _error = '';
  } catch (e) {
    _error = 'Failed to load all available slots: $e';
    _availableSlots = [];
  } finally {
    _setLoading(false);
  }
}

// Also update the createAvailabilitySlot method to reload all slots after creation
Future<bool> createAvailabilitySlot(AvailabilitySlot slot) async {
  _setLoading(true);
  _error = '';

  try {
    await _availabilityService.createAvailabilitySlot(slot);
    _error = '';
    // Reload all slots instead of just the current date
    // final authController = ... // You'll need access to authController here
    // We'll handle this in the screen instead
    return true;
  } catch (e) {
    _error = 'Failed to create availability slot: $e';
    return false;
  } finally {
    _setLoading(false);
  }
}



// controllers/availability_controller.dart
// Add these methods to the AvailabilityController class

// Mark slot as unavailable
Future<bool> markSlotUnavailable(String slotId) async {
  _setLoading(true);
  _error = '';

  try {
    await _availabilityService.markSlotUnavailable(slotId);
    _error = '';
    
    // Update local state
    final index = _availableSlots.indexWhere((slot) => slot.slotId == slotId);
    if (index != -1) {
      _availableSlots[index] = AvailabilitySlot(
        slotId: _availableSlots[index].slotId,
        veterinarianId: _availableSlots[index].veterinarianId,
        date: _availableSlots[index].date,
        startTime: _availableSlots[index].startTime,
        endTime: _availableSlots[index].endTime,
        isAvailable: false,
        createdAt: _availableSlots[index].createdAt,
        updatedAt: DateTime.now(),
      );
    }
    notifyListeners();
    return true;
  } catch (e) {
    _error = 'Failed to mark slot unavailable: $e';
    return false;
  } finally {
    _setLoading(false);
  }
}

// Mark slot as available
Future<bool> markSlotAvailable(String slotId) async {
  _setLoading(true);
  _error = '';

  try {
    await _availabilityService.markSlotAvailable(slotId);
    _error = '';
    
    // Update local state
    final index = _availableSlots.indexWhere((slot) => slot.slotId == slotId);
    if (index != -1) {
      _availableSlots[index] = AvailabilitySlot(
        slotId: _availableSlots[index].slotId,
        veterinarianId: _availableSlots[index].veterinarianId,
        date: _availableSlots[index].date,
        startTime: _availableSlots[index].startTime,
        endTime: _availableSlots[index].endTime,
        isAvailable: true,
        createdAt: _availableSlots[index].createdAt,
        updatedAt: DateTime.now(),
      );
    }
    notifyListeners();
    return true;
  } catch (e) {
    _error = 'Failed to mark slot available: $e';
    return false;
  } finally {
    _setLoading(false);
  }
}

// controllers/availability_controller.dart
// Add this method to the AvailabilityController class

// Get slot by ID
Future<AvailabilitySlot?> getSlotById(String slotId) async {
  _setLoading(true);
  _error = '';

  try {
    final slot = await _availabilityService.getSlotById(slotId);
    _error = '';
    return slot;
  } catch (e) {
    _error = 'Failed to get slot: $e';
    return null;
  } finally {
    _setLoading(false);
  }
}


// controllers/availability_controller.dart
// Update the deleteAvailabilitySlot method
// controllers/availability_controller.dart
// Update the deleteAvailabilitySlot method to remove from local state
Future<bool> deleteAvailabilitySlot(String slotId, String vetId) async {
  _setLoading(true);
  _error = '';

  try {
    await _availabilityService.deleteAvailabilitySlot(slotId);
    _error = '';
    
    // Remove from local state immediately
    _availableSlots.removeWhere((slot) => slot.slotId == slotId);
    notifyListeners();
    
    return true;
  } catch (e) {
    _error = 'Failed to delete availability slot: $e';
    return false;
  } finally {
    _setLoading(false);
  }
}

  // Stream available slots for real-time updates
  Stream<List<AvailabilitySlot>> streamAvailableSlots(String vetId, DateTime date) {
    return _availabilityService.streamAvailableSlots(vetId, date);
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