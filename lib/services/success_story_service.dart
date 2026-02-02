// services/success_story_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pawfect_care/models/success_story_model.dart';

class SuccessStoryService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collectionName = 'successStories';

  // Create a new success story
  Future<String> createSuccessStory(SuccessStory story) async {
    try {
      final docRef = await _firestore.collection(_collectionName).add(story.toMap());
      await _firestore.collection(_collectionName).doc(docRef.id).update({
        'storyId': docRef.id,
      });
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to create success story: $e');
    }
  }


  // services/success_story_service.dart - Add this method
// Get all success stories (not filtered by shelter)
Future<List<SuccessStory>> getAllStories({int limit = 10}) async {
  try {
    final querySnapshot = await _firestore
        .collection(_collectionName)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .get();

    return querySnapshot.docs
        .map((doc) => SuccessStory.fromMap(doc.data()))
        .toList();
  } catch (e) {
    throw Exception('Failed to get success stories: $e');
  }
}

  // Get all success stories for a shelter
  Future<List<SuccessStory>> getStoriesByShelter(String shelterId) async {
    try {
      final querySnapshot = await _firestore
          .collection(_collectionName)
          .where('shelterId', isEqualTo: shelterId)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => SuccessStory.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Failed to get success stories: $e');
    }
  }

  // Stream of success stories for real-time updates
  Stream<List<SuccessStory>> streamStoriesByShelter(String shelterId) {
    return _firestore
        .collection(_collectionName)
        .where('shelterId', isEqualTo: shelterId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => SuccessStory.fromMap(doc.data()))
            .toList());
  }

  // Get a specific story by ID
  Future<SuccessStory?> getStoryById(String storyId) async {
    try {
      final doc = await _firestore.collection(_collectionName).doc(storyId).get();
      if (doc.exists) {
        return SuccessStory.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get success story: $e');
    }
  }

  // Update a success story
  Future<void> updateSuccessStory(SuccessStory story) async {
    try {
      await _firestore
          .collection(_collectionName)
          .doc(story.storyId)
          .update(story.toMap());
    } catch (e) {
      throw Exception('Failed to update success story: $e');
    }
  }

  // Delete a success story
  Future<void> deleteSuccessStory(String storyId) async {
    try {
      await _firestore.collection(_collectionName).doc(storyId).delete();
    } catch (e) {
      throw Exception('Failed to delete success story: $e');
    }
  }
}