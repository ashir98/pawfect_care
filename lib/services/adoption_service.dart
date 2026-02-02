// services/adoption_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pawfect_care/models/adoption_model.dart';

class AdoptionService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Create adoption request
Future<String> createAdoptionRequest(Adoption adoption) async {
  try {
    final docRef = await _firestore.collection('adoptions').add(adoption.toMap());
    await _firestore.collection('adoptions').doc(docRef.id).update({
      'adoptionId': docRef.id,
    });
    return docRef.id;
  } catch (e) {
    throw Exception('Failed to create adoption request: $e');
  }
}
  // Get adoption requests for a shelter
  Stream<List<Adoption>> getAdoptionRequestsForShelter(String shelterId) {
    return _firestore
        .collection('adoptions')
        .where('shelterId', isEqualTo: shelterId)
        .orderBy('requestDate', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Adoption.fromMap(doc.data()))
            .toList());
  }

  // Get adoption requests for an adopter
  Stream<List<Adoption>> getAdoptionRequestsForAdopter(String adopterId) {
    return _firestore
        .collection('adoptions')
        .where('adopterId', isEqualTo: adopterId)
        .orderBy('requestDate', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Adoption.fromMap(doc.data()))
            .toList());
  }



  // services/adoption_service.dart - Make sure these methods exist
Future<List<Adoption>> getShelterAdoptions(String shelterId) async {
  try {
    final querySnapshot = await _firestore
        .collection('adoptions')
        .where('shelterId', isEqualTo: shelterId)
        .orderBy('requestDate', descending: true)
        .get();

    return querySnapshot.docs
        .map((doc) => Adoption.fromMap(doc.data()))
        .toList();
  } catch (e) {
    throw Exception('Failed to get shelter adoptions: $e');
  }
}

Future<List<Adoption>> getAdopterAdoptions(String adopterId) async {
  try {
    final querySnapshot = await _firestore
        .collection('adoptions')
        .where('adopterId', isEqualTo: adopterId)
        .orderBy('requestDate', descending: true)
        .get();

    return querySnapshot.docs
        .map((doc) => Adoption.fromMap(doc.data()))
        .toList();
  } catch (e) {
    throw Exception('Failed to get adopter adoptions: $e');
  }
}

Future<bool> hasPendingRequest(String adopterId, String petId) async {
  try {
    final querySnapshot = await _firestore
        .collection('adoptions')
        .where('adopterId', isEqualTo: adopterId)
        .where('petId', isEqualTo: petId)
        .where('status', isEqualTo: 'requested')
        .limit(1)
        .get();

    return querySnapshot.docs.isNotEmpty;
  } catch (e) {
    throw Exception('Failed to check pending requests: $e');
  }
}

  // Update adoption status
  Future<void> updateAdoptionStatus(String adoptionId, String status, {String? notes}) async {
    try {
      final updateData = {
        'status': status,
        if (status == 'approved') 'approvalDate': DateTime.now().millisecondsSinceEpoch,
        if (status == 'completed') 'completionDate': DateTime.now().millisecondsSinceEpoch,
        if (notes != null) 'notes': notes,
      };

      await _firestore.collection('adoptions').doc(adoptionId).update(updateData);
    } catch (e) {
      throw Exception('Failed to update adoption status: $e');
    }
  }

  // Get adoption by ID
  Future<Adoption?> getAdoptionById(String adoptionId) async {
    try {
      final doc = await _firestore.collection('adoptions').doc(adoptionId).get();
      if (doc.exists) {
        return Adoption.fromMap(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get adoption: $e');
    }
  }

  // When creating adoption request, you'll need to pass the adopter name



}