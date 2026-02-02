// models/adoption_model.dart
class Adoption {
  final String adoptionId;
  final String petId;
  final String shelterId;
  final String adopterId;
  final String adopterName; // Add this field
  final String status; // 'requested', 'approved', 'rejected', 'completed'
  final String? notes;
  final DateTime requestDate;
  final DateTime? approvalDate;
  final DateTime? completionDate;

  Adoption({
    required this.adoptionId,
    required this.petId,
    required this.shelterId,
    required this.adopterId,
    required this.adopterName, // Add this
    required this.status,
    this.notes,
    required this.requestDate,
    this.approvalDate,
    this.completionDate,
  });

  Map<String, dynamic> toMap() {
    return {
      'adoptionId': adoptionId,
      'petId': petId,
      'shelterId': shelterId,
      'adopterId': adopterId,
      'adopterName': adopterName, // Add this
      'status': status,
      'notes': notes,
      'requestDate': requestDate.millisecondsSinceEpoch,
      'approvalDate': approvalDate?.millisecondsSinceEpoch,
      'completionDate': completionDate?.millisecondsSinceEpoch,
    };
  }

  factory Adoption.fromMap(Map<String, dynamic> map) {
    return Adoption(
      adoptionId: map['adoptionId'] ?? '',
      petId: map['petId'] ?? '',
      shelterId: map['shelterId'] ?? '',
      adopterId: map['adopterId'] ?? '',
      adopterName: map['adopterName'] ?? 'Unknown User', // Add this
      status: map['status'] ?? 'requested',
      notes: map['notes'],
      requestDate: DateTime.fromMillisecondsSinceEpoch(map['requestDate'] ?? 0),
      approvalDate: map['approvalDate'] != null 
          ? DateTime.fromMillisecondsSinceEpoch(map['approvalDate'])
          : null,
      completionDate: map['completionDate'] != null 
          ? DateTime.fromMillisecondsSinceEpoch(map['completionDate'])
          : null,
    );
  }
}