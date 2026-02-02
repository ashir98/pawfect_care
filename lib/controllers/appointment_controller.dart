// controllers/appointment_controller.dart
import 'package:flutter/foundation.dart';
import 'package:pawfect_care/models/appointment_model.dart';
import 'package:pawfect_care/services/appointment_service.dart';

class AppointmentController with ChangeNotifier {
  final AppointmentService _appointmentService = AppointmentService();
  
  // State variables
  List<Appointment> _appointments = [];
  bool _isLoading = false;
  String _error = '';

  // Getters
  List<Appointment> get appointments => _appointments;
  bool get isLoading => _isLoading;
  String get error => _error;

  // Get requested appointments (waiting for vet confirmation)
  List<Appointment> get requestedAppointments => _appointments
      .where((appt) => appt.status == 'requested')
      .toList();

  // Get confirmed appointments (upcoming)
  List<Appointment> get confirmedAppointments => _appointments
      .where((appt) => 
          appt.status == 'confirmed' && 
          appt.dateTime.isAfter(DateTime.now()))
      .toList();

  // Get completed appointments
  List<Appointment> get completedAppointments => _appointments
      .where((appt) => appt.status == 'completed')
      .toList();

  // Get cancelled appointments
  List<Appointment> get cancelledAppointments => _appointments
      .where((appt) => appt.status == 'cancelled')
      .toList();

  // Create new appointment with slot
  Future<bool> createAppointment(Appointment appointment, String slotId) async {
    _setLoading(true);
    _error = '';

    try {
      final appointmentId = await _appointmentService.createAppointment(appointment, slotId);
      _appointments.add(Appointment(
        appointmentId: appointmentId,
        petId: appointment.petId,
        veterinarianId: appointment.veterinarianId,
        ownerId: appointment.ownerId,
        slotId: slotId,
        dateTime: appointment.dateTime,
        reason: appointment.reason,
        status: appointment.status,
        notes: appointment.notes,
        createdAt: appointment.createdAt,
        updatedAt: appointment.updatedAt,
      ));
      _error = '';
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to create appointment: $e';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Load owner appointments
  Future<void> loadOwnerAppointments() async {
    _setLoading(true);
    _error = '';

    try {
      _appointments = await _appointmentService.getOwnerAppointments();
      _error = '';
    } catch (e) {
      _error = 'Failed to load appointments: $e';
      _appointments = [];
    } finally {
      _setLoading(false);
    }
  }

  // Cancel appointment and free up the slot
  Future<bool> cancelAppointment(String appointmentId, String slotId) async {
    _setLoading(true);
    _error = '';

    try {
      await _appointmentService.cancelAppointment(appointmentId, slotId);
      final index = _appointments.indexWhere((appt) => appt.appointmentId == appointmentId);
      if (index != -1) {
        _appointments[index] = Appointment(
          appointmentId: _appointments[index].appointmentId,
          petId: _appointments[index].petId,
          veterinarianId: _appointments[index].veterinarianId,
          ownerId: _appointments[index].ownerId,
          slotId: _appointments[index].slotId,
          dateTime: _appointments[index].dateTime,
          reason: _appointments[index].reason,
          status: 'cancelled',
          notes: _appointments[index].notes,
          createdAt: _appointments[index].createdAt,
          updatedAt: DateTime.now(),
        );
      }
      _error = '';
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to cancel appointment: $e';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Update appointment status (for vet to confirm/reject)
// controllers/appointment_controller.dart
// Add this method to the AppointmentController class

// Update appointment status with vet validation
// controllers/appointment_controller.dart
// Update the updateAppointmentStatus method to handle slot synchronization
Future<bool> updateAppointmentStatus(String appointmentId, String status, String vetId) async {
  _setLoading(true);
  _error = '';

  try {
    // Get the current appointment to check slot ID
    final currentAppointment = _appointments.firstWhere(
      (appt) => appt.appointmentId == appointmentId,
      orElse: () => Appointment(
        appointmentId: '',
        petId: '',
        veterinarianId: '',
        ownerId: '',
        slotId: '',
        dateTime: DateTime.now(),
        reason: '',
        status: '',
        createdAt: DateTime.now(),
        updatedAt: null,
      ),
    );

    if (currentAppointment.appointmentId.isEmpty) {
      _error = 'Appointment not found';
      return false;
    }

    await _appointmentService.updateAppointmentStatus(appointmentId, status, vetId);
    
    // Update local state
    final index = _appointments.indexWhere((appt) => appt.appointmentId == appointmentId);
    if (index != -1) {
      _appointments[index] = Appointment(
        appointmentId: _appointments[index].appointmentId,
        petId: _appointments[index].petId,
        veterinarianId: _appointments[index].veterinarianId,
        ownerId: _appointments[index].ownerId,
        slotId: _appointments[index].slotId,
        dateTime: _appointments[index].dateTime,
        reason: _appointments[index].reason,
        status: status,
        notes: _appointments[index].notes,
        createdAt: _appointments[index].createdAt,
        updatedAt: DateTime.now(),
      );
    }
    _error = '';
    notifyListeners();
    return true;
  } catch (e) {
    _error = 'Failed to update appointment status: $e';
    return false;
  } finally {
    _setLoading(false);
  }
}

  // Get veterinarian appointments
  Future<void> loadVeterinarianAppointments(String vetId) async {
    _setLoading(true);
    _error = '';

    try {
      _appointments = await _appointmentService.getVeterinarianAppointments(vetId);
      _error = '';
    } catch (e) {
      _error = 'Failed to load veterinarian appointments: $e';
      _appointments = [];
    } finally {
      _setLoading(false);
    }
  }

  // Get appointment by ID
  Future<Appointment?> getAppointmentById(String appointmentId) async {
    _setLoading(true);
    _error = '';

    try {
      final appointment = await _appointmentService.getAppointmentById(appointmentId);
      _error = '';
      return appointment;
    } catch (e) {
      _error = 'Failed to get appointment: $e';
      return null;
    } finally {
      _setLoading(false);
    }
  }

  // Stream appointments for real-time updates
  // Stream<List<Appointment>> streamOwnerAppointments() {
  //   return _appointmentService.streamOwnerAppointments();
  // }

  // Clear error
  void clearError() {
    _error = '';
    notifyListeners();
  }

  // Helper method to set loading state
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
}