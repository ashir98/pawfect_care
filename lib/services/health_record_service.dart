// services/health_record_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pawfect_care/models/health_record_model.dart';

class HealthRecordService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collectionName = 'pet_health_records';

  // Create a new health record
  Future<String> createHealthRecord(HealthRecord record) async {
    try {
      final docRef = await _firestore.collection(_collectionName).add(record.toMap());
      await _firestore.collection(_collectionName).doc(docRef.id).update({
        'recordId': docRef.id,
      });
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to create health record: $e');
    }
  }

  // Get health records for a pet
  Future<List<HealthRecord>> getPetHealthRecords(String petId) async {
    try {
      final querySnapshot = await _firestore
          .collection(_collectionName)
          .where('petId', isEqualTo: petId)
          .orderBy('visitDate', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => HealthRecord.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Failed to get pet health records: $e');
    }
  }

  // Get health records created by a veterinarian
  Future<List<HealthRecord>> getVeterinarianHealthRecords(String vetId) async {
    try {
      final querySnapshot = await _firestore
          .collection(_collectionName)
          .where('veterinarianId', isEqualTo: vetId)
          .orderBy('visitDate', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => HealthRecord.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Failed to get veterinarian health records: $e');
    }
  }

  // Get health record by ID
  Future<HealthRecord?> getHealthRecordById(String recordId) async {
    try {
      final doc = await _firestore.collection(_collectionName).doc(recordId).get();
      if (doc.exists) {
        return HealthRecord.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get health record: $e');
    }
  }

  // Update health record
  Future<void> updateHealthRecord(HealthRecord record) async {
    try {
      await _firestore
          .collection(_collectionName)
          .doc(record.recordId)
          .update(record.toMap());
    } catch (e) {
      throw Exception('Failed to update health record: $e');
    }
  }

  // Delete health record
  Future<void> deleteHealthRecord(String recordId) async {
    try {
      await _firestore.collection(_collectionName).doc(recordId).delete();
    } catch (e) {
      throw Exception('Failed to delete health record: $e');
    }
  }
}