class HealthRecord {
  final String recordId;
  final String petId;
  final String veterinarianId;
  final DateTime visitDate;
  final String recordType; // Vaccination, Deworming, Allergy, General
  final String diagnosis;
  final String prescription;
  final String? notes;
  final DateTime nextDueDate;
  final List<String>? fileUrls; // X-rays, test reports

  HealthRecord({
    required this.recordId,
    required this.petId,
    required this.veterinarianId,
    required this.visitDate,
    required this.recordType,
    required this.diagnosis,
    required this.prescription,
    this.notes,
    required this.nextDueDate,
    this.fileUrls,
  });

  Map<String, dynamic> toMap() {
    return {
      'recordId': recordId,
      'petId': petId,
      'veterinarianId': veterinarianId,
      'visitDate': visitDate.millisecondsSinceEpoch,
      'recordType': recordType,
      'diagnosis': diagnosis,
      'prescription': prescription,
      'notes': notes,
      'nextDueDate': nextDueDate.millisecondsSinceEpoch,
      'fileUrls': fileUrls,
    };
  }

  factory HealthRecord.fromMap(Map<String, dynamic> map) {
    return HealthRecord(
      recordId: map['recordId'] ?? '',
      petId: map['petId'] ?? '',
      veterinarianId: map['veterinarianId'] ?? '',
      visitDate: DateTime.fromMillisecondsSinceEpoch(map['visitDate'] ?? 0),
      recordType: map['recordType'] ?? '',
      diagnosis: map['diagnosis'] ?? '',
      prescription: map['prescription'] ?? '',
      notes: map['notes'],
      nextDueDate: DateTime.fromMillisecondsSinceEpoch(map['nextDueDate'] ?? 0),
      fileUrls: List<String>.from(map['fileUrls'] ?? []),
    );
  }
}