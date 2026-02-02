// services/appointment_service.dart (updated)
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:pawfect_care/models/appointment_model.dart';
import 'package:pawfect_care/models/notification_model.dart';
import 'package:pawfect_care/services/availability_service.dart';
import 'package:pawfect_care/services/notification_service.dart';

class AppointmentService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final AvailabilityService _availabilityService = AvailabilityService();
  final NotificationService _notificationService = NotificationService(); // Add this
  final String _collectionName = 'appointments';

  // Create new appointment with availability check
// services/appointment_service.dart
// Update the createAppointment method to prevent double-booking
// services/appointment_service.dart
// Add debug logging to understand what's happening
Future<String> createAppointment(Appointment appointment, String slotId) async {
  try {
    print('Checking slot availability for slot: $slotId');
    
    // First check if the slot is still available
    final slot = await _availabilityService.getSlotById(slotId);
    
    if (slot == null) {
      print('Slot not found: $slotId');
      throw Exception('Time slot not found');
    }
    
    if (!slot.isAvailable) {
      print('Slot is not available: $slotId');
      throw Exception('This time slot is no longer available. Please choose another time.');
    }
    
    // Check for any ACTIVE appointments for this slot
    print('Checking for existing appointments for slot: $slotId');
    final existingAppointments = await getAppointmentsBySlotId(slotId);
    final activeAppointments = existingAppointments.where((appt) => 
        appt.status == 'requested' || appt.status == 'confirmed').toList();
    
    print('Found ${activeAppointments.length} active appointments for slot: $slotId');
    if (activeAppointments.isNotEmpty) {
      print('Active appointments: ${activeAppointments.map((a) => '${a.appointmentId} (${a.status})').join(', ')}');
      throw Exception('This time slot is already booked. Please choose another time.');
    }
    
    // Then mark the slot as unavailable and create appointment
    print('Marking slot as unavailable: $slotId');
    await _availabilityService.markSlotUnavailable(slotId);
    
    // Then create the appointment
    print('Creating appointment for slot: $slotId');
    final docRef = await _firestore.collection(_collectionName).add(appointment.toMap());
    await _firestore.collection(_collectionName).doc(docRef.id).update({
      'appointmentId': docRef.id,
      'slotId': slotId,
    });
    
    print('Appointment created successfully: ${docRef.id}');
    return docRef.id;
  } catch (e) {
    print('Error creating appointment: $e');
    throw Exception('Failed to create appointment: $e');
  }
}
  // Get appointments for pet owner
  Future<List<Appointment>> getOwnerAppointments() async {
    try {
      final userId = _auth.currentUser!.uid;
      final querySnapshot = await _firestore
          .collection(_collectionName)
          .where('ownerId', isEqualTo: userId)
          .orderBy('dateTime', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => Appointment.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Failed to get appointments: $e');
    }
  }

  // Get appointments by status
  Future<List<Appointment>> getAppointmentsByStatus(String status) async {
    try {
      final userId = _auth.currentUser!.uid;
      final querySnapshot = await _firestore
          .collection(_collectionName)
          .where('ownerId', isEqualTo: userId)
          .where('status', isEqualTo: status)
          .orderBy('dateTime', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => Appointment.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Failed to get appointments by status: $e');
    }
  }

// services/appointment_service.dart
// Update the updateAppointmentStatus method to handle slot status
Future<void> updateAppointmentStatus(String appointmentId, String status, String vetId) async {
  try {
    // First verify the appointment belongs to this vet
    final appointmentDoc = await _firestore.collection(_collectionName).doc(appointmentId).get();
    if (!appointmentDoc.exists) {
      throw Exception('Appointment not found');
    }

    final appointmentData = appointmentDoc.data();
    if (appointmentData?['veterinarianId'] != vetId) {
      throw Exception('Unauthorized: Appointment does not belong to this veterinarian');
    }

    final String slotId = appointmentData!['slotId'];
    final String petId = appointmentData['petId'];
    final String currentStatus = appointmentData['status'];

    // Handle slot status changes
    await _handleSlotStatusChange(slotId, currentStatus, status);

    // Handle pet assignment based on status
    await _handlePetAssignment(petId, vetId, currentStatus, status);

    // Update appointment status
    await _firestore
        .collection(_collectionName)
        .doc(appointmentId)
        .update({
          'status': status,
          'updatedAt': DateTime.now().millisecondsSinceEpoch,
        });

    // Send notification to the pet owner
    await _sendAppointmentStatusNotification(
      appointmentData['ownerId'],
      appointmentId,
      status,
      appointmentData['veterinarianId'],
    );
  } catch (e) {
    throw Exception('Failed to update appointment status: $e');
  }
}
// services/appointment_service.dart
// Remove the VetPetService and simplify the _handlePetAssignment method
Future<void> _handlePetAssignment(String petId, String vetId, String oldStatus, String newStatus) async {
  // No action needed here since we're filtering by appointment status
  // The getAssignedPetsForVet method will automatically handle the filtering
  
  print('Pet $petId status updated: $oldStatus -> $newStatus for vet $vetId');
  // No need to create/delete relationships since we're querying appointments directly
}
// Helper method to handle slot status changes
// services/appointment_service.dart
// The _handleSlotStatusChange method looks correct:
// services/appointment_service.dart
// Update the _handleSlotStatusChange method
Future<void> _handleSlotStatusChange(String slotId, String oldStatus, String newStatus) async {
  final availabilityService = AvailabilityService();
  
  // If appointment is being confirmed, DELETE the slot (not just mark as unavailable)
   if (oldStatus != 'confirmed' && newStatus == 'confirmed') {
    await availabilityService.markSlotUnavailable(slotId); // Just mark as unavailable, don't delete
  }
  // If appointment is being cancelled or rejected, mark slot as available
  else if ((oldStatus == 'confirmed' || oldStatus == 'requested') && 
           (newStatus == 'cancelled' || newStatus == 'rejected')) {
    await availabilityService.markSlotAvailable(slotId);
  }
  
  // If appointment is being completed, keep slot as unavailable (historical record)
  // No action needed for completed status
}

  // Cancel appointment and free up the slot
  // services/appointment_service.dart
// Update the cancelAppointment method
Future<void> cancelAppointment(String appointmentId, String slotId) async {
  try {
    // First, try to free up the slot if it exists
    try {
      await _availabilityService.markSlotAvailable(slotId);
    } catch (e) {
      // If slot doesn't exist, log it but continue with cancellation
      print('Slot not found during cancellation: $slotId - $e');
      // Don't throw error - we still want to cancel the appointment
    }
    
    // Then cancel the appointment
    await _firestore
        .collection(_collectionName)
        .doc(appointmentId)
        .update({
          'status': 'cancelled',
          'updatedAt': DateTime.now().millisecondsSinceEpoch,
        });
  } catch (e) {
    throw Exception('Failed to cancel appointment: $e');
  }
}




  

  // services/appointment_service.dart
// Add this method to get appointments by slot ID
// services/appointment_service.dart
// Update the getAppointmentsBySlotId method
Future<List<Appointment>> getAppointmentsBySlotId(String slotId) async {
  try {
    final querySnapshot = await _firestore
        .collection(_collectionName)
        .where('slotId', isEqualTo: slotId)
        .where('status', whereIn: ['requested', 'confirmed']) // Only check active appointments
        .get();

    return querySnapshot.docs
        .map((doc) => Appointment.fromMap(doc.data()))
        .toList();
  } catch (e) {
    throw Exception('Failed to get appointments by slot ID: $e');
  }
}
// Add this method to get user's appointments for a specific vet
Future<List<Appointment>> getUserAppointmentsForVet(String userId, String vetId) async {
  try {
    final querySnapshot = await _firestore
        .collection(_collectionName)
        .where('ownerId', isEqualTo: userId)
        .where('veterinarianId', isEqualTo: vetId)
        .get();

    return querySnapshot.docs
        .map((doc) => Appointment.fromMap(doc.data()))
        .toList();
  } catch (e) {
    throw Exception('Failed to get user appointments for vet: $e');
  }
}

  // Get veterinarian's appointments
  Future<List<Appointment>> getVeterinarianAppointments(String vetId) async {
    try {
      final querySnapshot = await _firestore
          .collection(_collectionName)
          .where('veterinarianId', isEqualTo: vetId)
          .orderBy('dateTime', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => Appointment.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Failed to get veterinarian appointments: $e');
    }
  }

  // Get appointment by ID
  Future<Appointment?> getAppointmentById(String appointmentId) async {
    try {
      final doc = await _firestore.collection(_collectionName).doc(appointmentId).get();
      if (doc.exists) {
        return Appointment.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get appointment: $e');
    }
  }


  // services/appointment_service.dart
// Add this method to the AppointmentService class

// Update appointment status with vet validation
// Helper method to send appointment status notification
  Future<void> _sendAppointmentStatusNotification(
    String ownerId,
    String appointmentId,
    String status,
    String vetId,
  ) async {
    try {
      String title;
      String message;

      switch (status) {
        case 'confirmed':
          title = 'Appointment Approved!';
          message = 'Your appointment request has been approved by the veterinarian.';
          break;
        case 'cancelled':
          title = 'Appointment Rejected';
          message = 'Your appointment request has been rejected by the veterinarian.';
          break;
        case 'completed':
          title = 'Appointment Completed';
          message = 'Your appointment has been marked as completed.';
          break;
        default:
          return; // Don't send notification for other statuses
      }

      final notification = AppNotification(
        notificationId: '',
        userId: ownerId,
        title: title,
        message: message,
        type: 'Appointment',
        isRead: false,
        createdAt: DateTime.now(),
        data: {
          'appointmentId': appointmentId,
          'status': status,
          'vetId': vetId,
          'action': 'view_appointment',
        },
      );

      await _notificationService.createNotification(notification);
    } catch (e) {
      print('Failed to send notification: $e');
      // Don't throw error here - the appointment update should still succeed
    }
  }


  
}