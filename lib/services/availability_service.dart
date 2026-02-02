// services/availability_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pawfect_care/models/availability_model.dart';

class AvailabilityService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collectionName = 'availability_slots';

  // Create availability slot
Future<String> createAvailabilitySlot(AvailabilitySlot slot) async {
    try {
      final docRef = await _firestore.collection(_collectionName).add(slot.toMap());
      await _firestore.collection(_collectionName).doc(docRef.id).update({
        'slotId': docRef.id,
      });
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to create availability slot: $e');
    }
  }
// services/availability_service.dart
// Add this method to get all veterinarian slots
// services/availability_service.dart
// Add this method to get all slots for a veterinarian
Future<List<AvailabilitySlot>> getAllVeterinarianSlots(String vetId) async {
  try {
    final querySnapshot = await _firestore
        .collection(_collectionName)
        .where('veterinarianId', isEqualTo: vetId)
        .orderBy('date', descending: false)
        .orderBy('startTime')
        .get();

    return querySnapshot.docs
        .map((doc) => AvailabilitySlot.fromMap(doc.data()))
        .toList();
  } catch (e) {
    throw Exception('Failed to get all availability slots: $e');
  }
}


// The deleteAvailabilitySlot method should already exist, but ensure it works properly
Future<void> deleteAvailabilitySlot(String slotId) async {
  try {
    await _firestore.collection(_collectionName).doc(slotId).delete();
  } catch (e) {
    throw Exception('Failed to delete availability slot: $e');
  }
}

  // Update availability slot
  Future<void> updateAvailabilitySlot(AvailabilitySlot slot) async {
    try {
      await _firestore
          .collection(_collectionName)
          .doc(slot.slotId)
          .update(slot.toMap());
    } catch (e) {
      throw Exception('Failed to update availability slot: $e');
    }
  }


  // services/availability_service.dart (add this method)
Future<void> markSlotAvailable(String slotId) async {
  try {
    await _firestore
        .collection(_collectionName)
        .doc(slotId)
        .update({
          'isAvailable': true,
          'updatedAt': DateTime.now().millisecondsSinceEpoch,
        });
  } catch (e) {
    throw Exception('Failed to mark slot available: $e');
  }
}


  // Mark slot as unavailable (when booked)
Future<void> markSlotUnavailable(String slotId) async {
  try {
    await _firestore
        .collection(_collectionName)
        .doc(slotId)
        .update({
          'isAvailable': false,
          'updatedAt': DateTime.now().millisecondsSinceEpoch,
        });
  } catch (e) {
    throw Exception('Failed to mark slot unavailable: $e');
  }
}

// services/availability_service.dart
// Ensure the getSlotById method works correctly
Future<AvailabilitySlot?> getSlotById(String slotId) async {
  try {
    final doc = await _firestore.collection(_collectionName).doc(slotId).get();
    if (doc.exists) {
      return AvailabilitySlot.fromMap(doc.data()!);
    }
    return null;
  } catch (e) {
    throw Exception('Failed to get slot: $e');
  }
}

  // Get available slots for a date range
  Future<List<AvailabilitySlot>> getAvailableSlots(String vetId, DateTime startDate, DateTime endDate) async {
    try {
      final querySnapshot = await _firestore
          .collection(_collectionName)
          .where('veterinarianId', isEqualTo: vetId)
          .where('date', isGreaterThanOrEqualTo: startDate.millisecondsSinceEpoch)
          .where('date', isLessThanOrEqualTo: endDate.millisecondsSinceEpoch)
          .where('isAvailable', isEqualTo: true)
          .orderBy('date')
          .orderBy('startTime')
          .get();

      return querySnapshot.docs
          .map((doc) => AvailabilitySlot.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Failed to get available slots: $e');
    }
  }



  // services/availability_service.dart

  // Stream available slots for real-time updates
  Stream<List<AvailabilitySlot>> streamAvailableSlots(String vetId, DateTime date) {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59);
    
    return _firestore
        .collection(_collectionName)
        .where('veterinarianId', isEqualTo: vetId)
        .where('date', isGreaterThanOrEqualTo: startOfDay.millisecondsSinceEpoch)
        .where('date', isLessThanOrEqualTo: endOfDay.millisecondsSinceEpoch)
        .where('isAvailable', isEqualTo: true)
        .orderBy('date')
        .orderBy('startTime')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => AvailabilitySlot.fromMap(doc.data()))
            .toList());
  }
}