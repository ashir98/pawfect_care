// models/appointment_model.dart (updated)
class Appointment {
  final String appointmentId;
  final String petId;
  final String veterinarianId;
  final String ownerId;
  final String slotId; // NEW: Reference to the availability slot
  final DateTime dateTime;
  final String reason;
  final String status; // 'requested', 'confirmed', 'cancelled', 'completed', 'rescheduled'
  final String? notes;
  final DateTime createdAt;
  final DateTime? updatedAt;

  Appointment({
    required this.appointmentId,
    required this.petId,
    required this.veterinarianId,
    required this.ownerId,
    required this.slotId, // NEW
    required this.dateTime,
    required this.reason,
    required this.status,
    this.notes,
    required this.createdAt,
    this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'appointmentId': appointmentId,
      'petId': petId,
      'veterinarianId': veterinarianId,
      'ownerId': ownerId,
      'slotId': slotId, // NEW
      'dateTime': dateTime.millisecondsSinceEpoch,
      'reason': reason,
      'status': status,
      'notes': notes,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'updatedAt': updatedAt?.millisecondsSinceEpoch,
    };
  }

  factory Appointment.fromMap(Map<String, dynamic> map) {
    return Appointment(
      appointmentId: map['appointmentId'] ?? '',
      petId: map['petId'] ?? '',
      veterinarianId: map['veterinarianId'] ?? '',
      ownerId: map['ownerId'] ?? '',
      slotId: map['slotId'] ?? '', // NEW
      dateTime: DateTime.fromMillisecondsSinceEpoch(map['dateTime'] ?? 0),
      reason: map['reason'] ?? '',
      status: map['status'] ?? 'requested',
      notes: map['notes'],
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
      updatedAt: map['updatedAt'] != null 
          ? DateTime.fromMillisecondsSinceEpoch(map['updatedAt'])
          : null,
    );
  }
}