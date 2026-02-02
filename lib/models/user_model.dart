// models/user_model.dart - Update the model
class UserModel {
  final String id;
  final String name;
  final String email;
  final String? phone;
  final String? photoUrl;
  final String? role;
  final DateTime createdAt;
  final List<String> volunteerShelters; // Add this field
  final Map<String, dynamic> volunteerSince; // Add this field

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.photoUrl,
    this.role,
    required this.createdAt,
    this.volunteerShelters = const [], // Initialize with empty list
    this.volunteerSince = const {}, // Initialize with empty map
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'photoUrl': photoUrl,
      'role': role,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'volunteerShelters': volunteerShelters,
      'volunteerSince': volunteerSince.map((key, value) => 
        MapEntry(key, value is DateTime ? value.millisecondsSinceEpoch : value)),
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'],
      photoUrl: map['photoUrl'],
      role: map['role'],
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
      volunteerShelters: List<String>.from(map['volunteerShelters'] ?? []),
      volunteerSince: _parseVolunteerSince(map['volunteerSince'] ?? {}),
    );
  }

  static Map<String, dynamic> _parseVolunteerSince(Map<dynamic, dynamic> volunteerSince) {
    final Map<String, dynamic> result = {};
    volunteerSince.forEach((key, value) {
      if (value is int) {
        result[key.toString()] = DateTime.fromMillisecondsSinceEpoch(value);
      } else {
        result[key.toString()] = value;
      }
    });
    return result;
  }
}