// controllers/health_record_controller.dart
import 'package:flutter/foundation.dart';
import 'package:pawfect_care/models/health_record_model.dart';
import 'package:pawfect_care/services/health_record_service.dart';

class HealthRecordController with ChangeNotifier {
  final HealthRecordService _healthRecordService = HealthRecordService();
  
  // State variables
  List<HealthRecord> _healthRecords = [];
  bool _isLoading = false;
  String _error = '';

  // Getters
  List<HealthRecord> get healthRecords => _healthRecords;
  bool get isLoading => _isLoading;
  String get error => _error;

  // Create health record
  Future<bool> createHealthRecord(HealthRecord record) async {
    _setLoading(true);
    _error = '';

    try {
      final recordId = await _healthRecordService.createHealthRecord(record);
      _healthRecords.add(HealthRecord(
        recordId: recordId,
        petId: record.petId,
        veterinarianId: record.veterinarianId,
        visitDate: record.visitDate,
        recordType: record.recordType,
        diagnosis: record.diagnosis,
        prescription: record.prescription,
        notes: record.notes,
        nextDueDate: record.nextDueDate,
        fileUrls: record.fileUrls,
      ));
      _error = '';
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to create health record: $e';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Load health records for a pet
  Future<void> loadPetHealthRecords(String petId) async {
    _setLoading(true);
    _error = '';

    try {
      _healthRecords = await _healthRecordService.getPetHealthRecords(petId);
      _error = '';
    } catch (e) {
      _error = 'Failed to load pet health records: $e';
      _healthRecords = [];
    } finally {
      _setLoading(false);
    }
  }

  // Load health records created by veterinarian
  Future<void> loadVeterinarianHealthRecords(String vetId) async {
    _setLoading(true);
    _error = '';

    try {
      _healthRecords = await _healthRecordService.getVeterinarianHealthRecords(vetId);
      _error = '';
    } catch (e) {
      _error = 'Failed to load veterinarian health records: $e';
      _healthRecords = [];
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