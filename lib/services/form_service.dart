// services/form_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pawfect_care/models/contact_form.dart';

class FormService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  // Submit a new contact form
  Future<void> submitForm(ContactForm form) async {
    try {
      await _firestore
          .collection('shelter_forms')
          .doc(form.id)
          .set(form.toMap());
    } catch (e) {
      throw Exception('Failed to submit form: $e');
    }
  }
  
  // Get all forms for a specific shelter
  Stream<List<ContactForm>> getFormsForShelter(String shelterId) {
    return _firestore
        .collection('shelter_forms')
        .where('shelterId', isEqualTo: shelterId)
        .orderBy('submittedAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ContactForm.fromMap(doc.data()))
            .toList());
  }
  
  // Get forms by type for a shelter
  Stream<List<ContactForm>> getFormsByType(String shelterId, FormType type) {
    return _firestore
        .collection('shelter_forms')
        .where('shelterId', isEqualTo: shelterId)
        .where('formType', isEqualTo: type.name)
        .orderBy('submittedAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ContactForm.fromMap(doc.data()))
            .toList());
  }
  
  // Update form status
  Future<void> updateFormStatus(String formId, FormStatus newStatus) async {
    try {
      await _firestore
          .collection('shelter_forms')
          .doc(formId)
          .update({'status': newStatus.name});
    } catch (e) {
      throw Exception('Failed to update form status: $e');
    }
  }
  
  // Get form by ID
  Future<ContactForm?> getFormById(String formId) async {
    try {
      final doc = await _firestore
          .collection('shelter_forms')
          .doc(formId)
          .get();
      
      if (doc.exists) {
        return ContactForm.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get form: $e');
    }
  }
  
  // Delete form
  Future<void> deleteForm(String formId) async {
    try {
      await _firestore
          .collection('shelter_forms')
          .doc(formId)
          .delete();
    } catch (e) {
      throw Exception('Failed to delete form: $e');
    }
  }




   // Get forms by status for a shelter
  Stream<List<ContactForm>> getFormsByStatus(String shelterId, FormStatus status) {
    return _firestore
        .collection('shelter_forms')
        .where('shelterId', isEqualTo: shelterId)
        .where('status', isEqualTo: status.name)
        .orderBy('submittedAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ContactForm.fromMap(doc.data()))
            .toList());
  }

  // Get volunteer forms count for dashboard
  Stream<int> getVolunteerFormsCount(String shelterId) {
    return _firestore
        .collection('shelter_forms')
        .where('shelterId', isEqualTo: shelterId)
        .where('formType', isEqualTo: FormType.volunteer.name)
        .where('status', isEqualTo: FormStatus.responded.name)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }
  Stream<int> getVolunteerCountStream(String shelterId) {
    return _firestore
        .collection('shelter_forms')
        .where('shelterId', isEqualTo: shelterId)
        .where('formType', isEqualTo: FormType.volunteer.name)
        .where('status', isEqualTo: FormStatus.responded.name)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  // Update form with response
  Future<void> updateFormResponse(String formId, FormStatus newStatus, String responseNotes) async {
    try {
      await _firestore
          .collection('shelter_forms')
          .doc(formId)
          .update({
            'status': newStatus.name,
            'responseNotes': responseNotes,
            'respondedAt': DateTime.now().toIso8601String(),
          });
    } catch (e) {
      throw Exception('Failed to update form response: $e');
    }
  }
  Future<int> getVolunteerCount(String shelterId) async {
    try {
      final querySnapshot = await _firestore
          .collection('shelter_forms')
          .where('shelterId', isEqualTo: shelterId)
          .where('formType', isEqualTo: FormType.volunteer.name)
          .where('status', isEqualTo: FormStatus.responded.name) // Or FormStatus.approved if you have it
          .get();

      return querySnapshot.docs.length;
    } catch (e) {
      throw Exception('Failed to get volunteer count: $e');
    }
  }




  
}