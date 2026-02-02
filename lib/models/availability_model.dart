// models/availability_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AvailabilitySlot {
  final String slotId;
  final String veterinarianId;
  final DateTime date;
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final bool isAvailable;
  final DateTime createdAt;
  final DateTime updatedAt;

  AvailabilitySlot({
    required this.slotId,
    required this.veterinarianId,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.isAvailable,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'slotId': slotId,
      'veterinarianId': veterinarianId,
      'date': Timestamp.fromDate(date), // Store as Firestore Timestamp
      'startTime': '${startTime.hour}:${startTime.minute.toString().padLeft(2, '0')}',
      'endTime': '${endTime.hour}:${endTime.minute.toString().padLeft(2, '0')}',
      'isAvailable': isAvailable,
      'createdAt': Timestamp.fromDate(createdAt), // Store as Firestore Timestamp
      'updatedAt': Timestamp.fromDate(updatedAt), // Store as Firestore Timestamp
    };
  }

  factory AvailabilitySlot.fromMap(Map<String, dynamic> map) {
    // Handle both Timestamp and DateTime formats
    DateTime date;
    if (map['date'] is Timestamp) {
      date = (map['date'] as Timestamp).toDate();
    } else {
      date = DateTime.fromMillisecondsSinceEpoch(map['date'] ?? 0);
    }

    DateTime createdAt;
    if (map['createdAt'] is Timestamp) {
      createdAt = (map['createdAt'] as Timestamp).toDate();
    } else {
      createdAt = DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0);
    }

    DateTime updatedAt;
    if (map['updatedAt'] is Timestamp) {
      updatedAt = (map['updatedAt'] as Timestamp).toDate();
    } else {
      updatedAt = DateTime.fromMillisecondsSinceEpoch(map['updatedAt'] ?? 0);
    }

    final startTimeParts = (map['startTime'] ?? '9:00').split(':');
    final endTimeParts = (map['endTime'] ?? '17:00').split(':');
    
    return AvailabilitySlot(
      slotId: map['slotId'] ?? '',
      veterinarianId: map['veterinarianId'] ?? '',
      date: date,
      startTime: TimeOfDay(
        hour: int.parse(startTimeParts[0]),
        minute: int.parse(startTimeParts[1]),
      ),
      endTime: TimeOfDay(
        hour: int.parse(endTimeParts[0]),
        minute: int.parse(endTimeParts[1]),
      ),
      isAvailable: map['isAvailable'] ?? true,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  DateTime get startDateTime => DateTime(
    date.year,
    date.month,
    date.day,
    startTime.hour,
    startTime.minute,
  );

  DateTime get endDateTime => DateTime(
    date.year,
    date.month,
    date.day,
    endTime.hour,
    endTime.minute,
  );

  // String get formattedTime => '${startTime.format(context)} - ${endTime.format(context)}';
}