// services/feedback_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pawfect_care/models/feedback_model.dart';

class FeedbackService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collectionName = 'feedbacks';

  Future<String> submitFeedback(FeedbackModel feedback) async {
    try {
      final docRef = await _firestore.collection(_collectionName).add(feedback.toMap());
      await _firestore.collection(_collectionName).doc(docRef.id).update({
        'id': docRef.id,
      });
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to submit feedback: $e');
    }
  }

  Future<List<FeedbackModel>> getUserFeedbacks(String userId) async {
    try {
      final querySnapshot = await _firestore
          .collection(_collectionName)
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => FeedbackModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Failed to get feedbacks: $e');
    }
  }
}