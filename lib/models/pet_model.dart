class Pet {
  final String petId;
  final String ownerId;
  final String name;
  final String species; // Dog, Cat, Bird, etc.
  final String breed;
  final int age; // in years or months
  final String gender; // Male, Female
  final String photoUrl;
  final String healthStatus;
  final DateTime createdAt;

  Pet({
    required this.petId,
    required this.ownerId,
    required this.name,
    required this.species,
    required this.breed,
    required this.age,
    required this.gender,
    required this.photoUrl,
    required this.healthStatus,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'petId': petId,
      'ownerId': ownerId,
      'name': name,
      'species': species,
      'breed': breed,
      'age': age,
      'gender': gender,
      'photoUrl': photoUrl,
      'healthStatus': healthStatus,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }

  factory Pet.fromMap(Map<String, dynamic> map) {
    return Pet(
      petId: map['petId'] ?? '',
      ownerId: map['ownerId'] ?? '',
      name: map['name'] ?? '',
      species: map['species'] ?? '',
      breed: map['breed'] ?? '',
      age: map['age'] ?? 0,
      gender: map['gender'] ?? '',
      photoUrl: map['photoUrl'] ?? '',
      healthStatus: map['healthStatus'] ?? 'Healthy',
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
    );
  }
}