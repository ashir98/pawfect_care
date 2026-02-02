// models/success_story_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class SuccessStory {
  final String storyId;
  final String shelterId;
  final String title;
  final String description;
  final String imageUrl;
  final DateTime createdAt;
  final DateTime? updatedAt;

  SuccessStory({
    required this.storyId,
    required this.shelterId,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.createdAt,
    this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'storyId': storyId,
      'shelterId': shelterId,
      'title': title,
      'description': description,
      'imageUrl': imageUrl,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'updatedAt': updatedAt?.millisecondsSinceEpoch,
    };
  }

  factory SuccessStory.fromMap(Map<String, dynamic> map) {
    return SuccessStory(
      storyId: map['storyId'] ?? '',
      shelterId: map['shelterId'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
      updatedAt: map['updatedAt'] != null 
          ? DateTime.fromMillisecondsSinceEpoch(map['updatedAt'])
          : null,
    );
  }

  SuccessStory copyWith({
    String? storyId,
    String? shelterId,
    String? title,
    String? description,
    String? imageUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return SuccessStory(
      storyId: storyId ?? this.storyId,
      shelterId: shelterId ?? this.shelterId,
      title: title ?? this.title,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}