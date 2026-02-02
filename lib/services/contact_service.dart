// services/contact_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pawfect_care/models/contact_message_model.dart';

class ContactService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collectionName = 'contact_messages';

  Future<String> sendMessage(ContactMessage message) async {
    try {
      final docRef = await _firestore.collection(_collectionName).add(message.toMap());
      await _firestore.collection(_collectionName).doc(docRef.id).update({
        'id': docRef.id,
      });
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to send message: $e');
    }
  }
}