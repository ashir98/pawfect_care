// controllers/form_controller.dart
import 'package:flutter/material.dart';
import 'package:pawfect_care/models/contact_form.dart';
import 'package:pawfect_care/services/form_service.dart';

class FormController extends ChangeNotifier{
  final FormService _formService = FormService();
  String? _errorMessage;
  int _volunteerCount = 0;

  String? get getErrorMessage => _errorMessage;
  int get volunteerCount => _volunteerCount;

  // Submit a new contact form
  Future<bool> submitContactForm({
    required String shelterId,
    required String userName,
    required String userEmail,
    required String userPhone,
    required FormType formType,
    required String subject,
    required String message,
  }) async {
    try {
      _errorMessage = null;
      
      final form = ContactForm(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        shelterId: shelterId,
        userName: userName,
        userEmail: userEmail,
        userPhone: userPhone,
        formType: formType,
        subject: subject,
        message: message,
        submittedAt: DateTime.now(),
      );
      
      await _formService.submitForm(form);
      return true;
    } catch (e) {
      _errorMessage = 'Failed to submit form: $e';
      return false;
    }
  }

  // Get forms for shelter
  Stream<List<ContactForm>> getShelterForms(String shelterId) {
    try {
      _errorMessage = null;
      return _formService.getFormsForShelter(shelterId);
    } catch (e) {
      _errorMessage = 'Failed to load forms: $e';
      return Stream.value([]);
    }
  }

  // Get forms by type
  Stream<List<ContactForm>> getFormsByType(String shelterId, FormType type) {
    try {
      _errorMessage = null;
      return _formService.getFormsByType(shelterId, type);
    } catch (e) {
      _errorMessage = 'Failed to load forms: $e';
      return Stream.value([]);
    }
  }


  Future<void> loadVolunteerCount(String shelterId) async {
    try {
      _errorMessage = null;
      _volunteerCount = await _formService.getVolunteerCount(shelterId);
    } catch (e) {
      _errorMessage = 'Failed to load volunteer count: $e';
      _volunteerCount = 0;
    }
    notifyListeners();
  }

// Stream version for real-time updates
  Stream<int> getVolunteerCountStream(String shelterId) {
    try {
      _errorMessage = null;
      return _formService.getVolunteerCountStream(shelterId);
    } catch (e) {
      _errorMessage = 'Failed to load volunteer count: $e';
      return Stream.value(0);
    }
  }

  // Update form status
  Future<bool> updateFormStatus(String formId, FormStatus newStatus) async {
    try {
      _errorMessage = null;
      await _formService.updateFormStatus(formId, newStatus);
      return true;
    } catch (e) {
      _errorMessage = 'Failed to update form: $e';
      return false;
    }
  }

   Stream<List<ContactForm>> getFormsByStatus(String shelterId, FormStatus status) {
    try {
      _errorMessage = null;
      return _formService.getFormsByStatus(shelterId, status);
    } catch (e) {
      _errorMessage = 'Failed to load forms: $e';
      return Stream.value([]);
    }
  }

  // Get volunteer count for dashboard
  Stream<int> getVolunteerCount(String shelterId) {
    try {
      _errorMessage = null;
      return _formService.getVolunteerFormsCount(shelterId);
    } catch (e) {
      _errorMessage = 'Failed to load volunteer count: $e';
      return Stream.value(0);
    }
  }

  // Update form response
  Future<bool> updateFormResponse(String formId, FormStatus newStatus, String responseNotes) async {
    try {
      _errorMessage = null;
      await _formService.updateFormResponse(formId, newStatus, responseNotes);
      return true;
    } catch (e) {
      _errorMessage = 'Failed to update form: $e';
      return false;
    }
  }

   Stream<List<ContactForm>> getFormsForShelter(String shelterId) {
    try {
      _errorMessage = null;
      return _formService.getFormsForShelter(shelterId);
    } catch (e) {
      _errorMessage = 'Failed to load forms: $e';
      return Stream.value([]);
    }
  }

  // Clear error message
  void clearError() {
    _errorMessage = null;
  }
}