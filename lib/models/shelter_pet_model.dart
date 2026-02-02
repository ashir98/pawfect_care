class ShelterPetModel {
  final String petId;
  final String shelterId;
  final String name;
  final String species;
  final String breed;
  final int age;
  final String gender;
  final String healthStatus;
  final String? photoUrl;
  final String adoptionStatus; // 'available', 'adopted'
  final DateTime createdAt;
  final DateTime? updatedAt;

  ShelterPetModel({
    required this.petId,
    required this.shelterId,
    required this.name,
    required this.species,
    required this.breed,
    required this.age,
    required this.gender,
    required this.healthStatus,
    this.photoUrl,
    this.adoptionStatus = 'available',
    required this.createdAt,
    this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'petId': petId,
      'shelterId': shelterId,
      'name': name,
      'species': species,
      'breed': breed,
      'age': age,
      'gender': gender,
      'healthStatus': healthStatus,
      'photoUrl': photoUrl,
      'adoptionStatus': adoptionStatus,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'updatedAt': updatedAt?.millisecondsSinceEpoch,
    };
  }

  factory ShelterPetModel.fromMap(Map<String, dynamic> map) {
    return ShelterPetModel(
      petId: map['petId'] ?? '',
      shelterId: map['shelterId'] ?? '',
      name: map['name'] ?? '',
      species: map['species'] ?? '',
      breed: map['breed'] ?? '',
      age: map['age'] ?? 0,
      gender: map['gender'] ?? '',
      healthStatus: map['healthStatus'] ?? '',
      photoUrl: map['photoUrl'],
      adoptionStatus: map['adoptionStatus'] ?? 'available',
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
      updatedAt: map['updatedAt'] != null 
          ? DateTime.fromMillisecondsSinceEpoch(map['updatedAt'])
          : null,
    );
  }

  ShelterPetModel copyWith({
    String? name,
    String? species,
    String? breed,
    int? age,
    String? gender,
    String? healthStatus,
    String? photoUrl,
    String? adoptionStatus,
    DateTime? updatedAt,
  }) {
    return ShelterPetModel(
      petId: petId,
      shelterId: shelterId,
      name: name ?? this.name,
      species: species ?? this.species,
      breed: breed ?? this.breed,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      healthStatus: healthStatus ?? this.healthStatus,
      photoUrl: photoUrl ?? this.photoUrl,
      adoptionStatus: adoptionStatus ?? this.adoptionStatus,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}