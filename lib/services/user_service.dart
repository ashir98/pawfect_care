// services/user_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pawfect_care/models/user_model.dart';

class UserService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collectionName = 'users';

  // Get all veterinarians
  Future<List<UserModel>> getAllVeterinarians() async {
    try {
      final querySnapshot = await _firestore
          .collection(_collectionName)
          .where('role', isEqualTo: 'Veterinarian')
          .orderBy('name')
          .get();

      return querySnapshot.docs
          .map((doc) => UserModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Failed to get veterinarians: $e');
    }
  }

  // Get popular veterinarians (you can add rating system later)
  Future<List<UserModel>> getPopularVeterinarians({int limit = 10}) async {
    try {
      final querySnapshot = await _firestore
          .collection(_collectionName)
          .where('role', isEqualTo: 'Veterinarian')
          .limit(limit)
          .get();

      return querySnapshot.docs
          .map((doc) => UserModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Failed to get popular veterinarians: $e');
    }
  }



  // Get user by ID
  Future<UserModel?> getUserById(String userId) async {
    try {
      final doc = await _firestore.collection(_collectionName).doc(userId).get();
      if (doc.exists) {
        return UserModel.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get user: $e');
    }
  }




  // services/user_service.dart - Add these methods
// Get veterinarian by ID
Future<UserModel?> getVeterinarianById(String vetId) async {
  try {
    final doc = await _firestore.collection(_collectionName).doc(vetId).get();
    if (doc.exists) {
      final data = doc.data()!;
      if (data['role'] == 'veterinarian') {
        return UserModel.fromMap(data);
      }
    }
    return null;
  } catch (e) {
    throw Exception('Failed to get veterinarian: $e');
  }
}

// Update veterinarian profile
Future<void> updateVeterinarianProfile(String vetId, Map<String, dynamic> updates) async {
  try {
    await _firestore
        .collection(_collectionName)
        .doc(vetId)
        .update({
          ...updates,
          'updatedAt': DateTime.now().millisecondsSinceEpoch,
        });
  } catch (e) {
    throw Exception('Failed to update veterinarian profile: $e');
  }
}





  // Update user profile
  Future<void> updateUserProfile(String userId, Map<String, dynamic> updates) async {
    try {
      await _firestore
          .collection(_collectionName)
          .doc(userId)
          .update({
            ...updates,
            'updatedAt': DateTime.now().millisecondsSinceEpoch,
          });
    } catch (e) {
      throw Exception('Failed to update user profile: $e');
    }
  }

  // Update profile photo URL
  Future<void> updateProfilePhoto(String userId, String photoUrl) async {
    try {
      await _firestore
          .collection(_collectionName)
          .doc(userId)
          .update({
            'photoUrl': photoUrl,
            'updatedAt': DateTime.now().millisecondsSinceEpoch,
          });
    } catch (e) {
      throw Exception('Failed to update profile photo: $e');
    }
  }

  // Add to UserService class
Future<List<UserModel>> getAllShelters() async {
  try {
    final querySnapshot = await _firestore
        .collection(_collectionName)
        .where('role', isEqualTo: 'Animal Shelter')
        .orderBy('name')
        .get();

    return querySnapshot.docs
        .map((doc) => UserModel.fromMap(doc.data()))
        .toList();
  } catch (e) {
    throw Exception('Failed to get shelters: $e');
  }
}





Future<List<UserModel>> getSheltersByIds(List<String> shelterIds) async {
    try {
      if (shelterIds.isEmpty) return [];

      final querySnapshot = await _firestore
          .collection(_collectionName)
          .where('id', whereIn: shelterIds)
          .get();

      return querySnapshot.docs
          .map((doc) => UserModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Failed to get shelters: $e');
    }
  }

  // Stream of shelters by IDs
  Stream<List<UserModel>> getSheltersByIdsStream(List<String> shelterIds) {
    if (shelterIds.isEmpty) {
      return Stream.value([]);
    }

    return _firestore
        .collection(_collectionName)
        .where('id', whereIn: shelterIds)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => UserModel.fromMap(doc.data()))
            .toList());
  }
}