// services/adoptable_pet_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pawfect_care/models/shelter_pet_model.dart';

class AdoptablePetService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get all available pets for adoption (from all shelters)
  Stream<List<ShelterPetModel>> getAdoptablePets({int limit = 10}) {
    return _firestore
        .collection('shelterPets')
        .where('adoptionStatus', isEqualTo: 'available')
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .handleError((error) {
          print('Error fetching adoptable pets: $error');
          return Stream.value([]); // Return empty list on error
        })
        .map((snapshot) => snapshot.docs
            .map((doc) {
              try {
                return ShelterPetModel.fromMap(doc.data() as Map<String, dynamic>);
              } catch (e) {
                print('Error parsing pet data: $e');
                return null;
              }
            })
            .where((pet) => pet != null)
            .cast<ShelterPetModel>()
            .toList());
  }

  // Get adoptable pets with pagination
  Future<List<ShelterPetModel>> getAdoptablePetsPaginated({
    int limit = 10,
    DocumentSnapshot? lastDocument,
  }) async {
    try {
      Query query = _firestore
          .collection('shelterPets')
          .where('adoptionStatus', isEqualTo: 'available')
          .orderBy('createdAt', descending: true)
          .limit(limit);

      if (lastDocument != null) {
        query = query.startAfterDocument(lastDocument);
      }

      final snapshot = await query.get();
      return snapshot.docs
          .map((doc) {
            try {
              return ShelterPetModel.fromMap(doc.data() as Map<String, dynamic>);
            } catch (e) {
              print('Error parsing pet data: $e');
              return null;
            }
          })
          .where((pet) => pet != null)
          .cast<ShelterPetModel>()
          .toList();
    } catch (e) {
      print('Error fetching adoptable pets: $e');
      return []; // Return empty list on error
    }
  }
}