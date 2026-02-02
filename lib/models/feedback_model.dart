// models/feedback_model.dart
class FeedbackModel {
  final String id;
  final String userId;
  final String userName;
  final String email;
  final String type; // 'suggestion', 'bug', 'complaint', 'compliment'
  final String message;
  final int rating; // 1-5 stars
  final DateTime createdAt;
  final String? response;
  final DateTime? respondedAt;

  FeedbackModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.email,
    required this.type,
    required this.message,
    required this.rating,
    required this.createdAt,
    this.response,
    this.respondedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'email': email,
      'type': type,
      'message': message,
      'rating': rating,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'response': response,
      'respondedAt': respondedAt?.millisecondsSinceEpoch,
    };
  }

  factory FeedbackModel.fromMap(Map<String, dynamic> map) {
    return FeedbackModel(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      email: map['email'] ?? '',
      type: map['type'] ?? 'suggestion',
      message: map['message'] ?? '',
      rating: map['rating'] ?? 5,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
      response: map['response'],
      respondedAt: map['respondedAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['respondedAt'])
          : null,
    );
  }
}