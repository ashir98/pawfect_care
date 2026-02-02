import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pawfect_care/models/shelter_pet_model.dart';

class ShelterPetService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Add pet for adoption
  Future<void> addPetForAdoption(ShelterPetModel pet) async {
    try {
      await _firestore
          .collection('shelterPets')
          .doc(pet.petId)
          .set(pet.toMap());
    } catch (e) {
      throw Exception('Failed to add pet: $e');
    }
  }


// services/shelter_pet_service.dart - Update getPetById method
Future<ShelterPetModel?> getPetById(String petId) async {
  try {
    final doc = await _firestore.collection('shelterPets').doc(petId).get();
    if (doc.exists) {
      return ShelterPetModel.fromMap(doc.data()!);
    }
    return null;
  } catch (e) {
    throw Exception('Failed to get pet: $e');
  }
}

  // Get all pets for a specific shelter
  Stream<List<ShelterPetModel>> getPetsByShelter(String shelterId) {
    return _firestore
        .collection('shelterPets')
        .where('shelterId', isEqualTo: shelterId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ShelterPetModel.fromMap(doc.data()))
            .toList());
  }

  // Get available pets only (not adopted)
  Stream<List<ShelterPetModel>> getAvailablePetsByShelter(String shelterId) {
    return _firestore
        .collection('shelterPets')
        .where('shelterId', isEqualTo: shelterId)
        .where('adoptionStatus', isEqualTo: 'available')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ShelterPetModel.fromMap(doc.data()))
            .toList());
  }

  // Update pet details
  Future<void> updatePet(ShelterPetModel pet) async {
    try {
      await _firestore
          .collection('shelterPets')
          .doc(pet.petId)
          .update(pet.toMap());
    } catch (e) {
      throw Exception('Failed to update pet: $e');
    }
  }

  // Delete pet
  Future<void> deletePet(String petId) async {
    try {
      await _firestore.collection('shelterPets').doc(petId).delete();
    } catch (e) {
      throw Exception('Failed to delete pet: $e');
    }
  }

  // Mark pet as adopted
  Future<void> markAsAdopted(String petId) async {
    try {
      await _firestore
          .collection('shelterPets')
          .doc(petId)
          .update({
            'adoptionStatus': 'adopted',
            'updatedAt': DateTime.now().millisecondsSinceEpoch,
          });
    } catch (e) {
      throw Exception('Failed to mark pet as adopted: $e');
    }
  }
}