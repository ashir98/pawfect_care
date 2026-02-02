// views/vet/availability_screen.dart
import 'package:flutter/material.dart';
import 'package:pawfect_care/controllers/appointment_controller.dart';
import 'package:provider/provider.dart';
import 'package:pawfect_care/controllers/availability_controller.dart';
import 'package:pawfect_care/controllers/auth_controller.dart';
import 'package:pawfect_care/models/availability_model.dart';
import 'package:iconsax/iconsax.dart';
import 'package:pawfect_care/core/theme.dart';
import 'package:intl/intl.dart';

class VetAvailabilityScreen extends StatefulWidget {
  const VetAvailabilityScreen({super.key});

  @override
  State<VetAvailabilityScreen> createState() => _VetAvailabilityScreenState();
}

class _VetAvailabilityScreenState extends State<VetAvailabilityScreen> {
  late String _vetId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadAllAvailableSlots();
      _setupAppointmentListener();
    });
  }

  void _setupAppointmentListener() {
    final appointmentController = Provider.of<AppointmentController>(context, listen: false);
    appointmentController.addListener(() {
      if (mounted) {
        setState(() {});
      }
    });
  }

  void _loadAllAvailableSlots() {
    final availabilityController = Provider.of<AvailabilityController>(context, listen: false);
    final authController = Provider.of<AuthController>(context, listen: false);
    _vetId = authController.getUser?.id ?? '';
    
    if (_vetId.isNotEmpty) {
      availabilityController.getAllVeterinarianSlots(_vetId);
    }
  }

  void _showAddSlotDialog() {
    if (_vetId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please login first'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    DateTime selectedDate = DateTime.now();
    TimeOfDay startTime = const TimeOfDay(hour: 9, minute: 0);
    TimeOfDay endTime = const TimeOfDay(hour: 17, minute: 0);

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return Dialog(
            backgroundColor: AppTheme.backgroundColor,
            surfaceTintColor: AppTheme.backgroundColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Add New Availability Slot',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.onBackgroundColor,
                    ),
                  ),
                  const SizedBox(height: 20),
                  
                  // Date Picker
                  InkWell(
                    onTap: () async {
                      final pickedDate = await showDatePicker(
                        context: context,
                        initialDate: selectedDate,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (pickedDate != null) {
                        setState(() => selectedDate = pickedDate);
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Row(
                        children: [
                          Icon(Iconsax.calendar, color: AppTheme.primaryColor),
                          const SizedBox(width: 12),
                          Text(
                            '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                            style: TextStyle(
                              color: AppTheme.onBackgroundColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Start Time Picker
                  InkWell(
                    onTap: () async {
                      final pickedTime = await showTimePicker(
                        context: context,
                        initialTime: startTime,
                      );
                      if (pickedTime != null) {
                        setState(() => startTime = pickedTime);
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Row(
                        children: [
                          Icon(Iconsax.clock, color: AppTheme.primaryColor),
                          const SizedBox(width: 12),
                          Text(
                            startTime.format(context),
                            style: TextStyle(
                              color: AppTheme.onBackgroundColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // End Time Picker
                  InkWell(
                    onTap: () async {
                      final pickedTime = await showTimePicker(
                        context: context,
                        initialTime: endTime,
                      );
                      if (pickedTime != null) {
                        setState(() => endTime = pickedTime);
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Row(
                        children: [
                          Icon(Iconsax.clock, color: AppTheme.primaryColor),
                          const SizedBox(width: 12),
                          Text(
                            endTime.format(context),
                            style: TextStyle(
                              color: AppTheme.onBackgroundColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        style: TextButton.styleFrom(
                          foregroundColor: AppTheme.onBackgroundColor,
                        ),
                        child: Text('Cancel'),
                      ),
                      ElevatedButton(
                        onPressed: () async {
                          final availabilityController = Provider.of<AvailabilityController>(context, listen: false);
                          
                          final newSlot = AvailabilitySlot(
                            slotId: '',
                            veterinarianId: _vetId,
                            date: selectedDate,
                            startTime: startTime,
                            endTime: endTime,
                            isAvailable: true,
                            createdAt: DateTime.now(),
                            updatedAt: DateTime.now(),
                          );

                          final success = await availabilityController.createAvailabilitySlot(newSlot);
                          if (success) {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Availability slot added!'),
                                backgroundColor: Colors.green,
                              ),
                            );
                            _loadAllAvailableSlots();
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Failed to add slot: ${availabilityController.error}'),
                                backgroundColor: AppTheme.errorColor,
                              ),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryColor,
                          foregroundColor: AppTheme.onPrimaryColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        ),
                        child: Text('Add Slot'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final availabilityController = Provider.of<AvailabilityController>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Manage Availability',
          style: TextStyle(color: AppTheme.primaryColor),
        ),
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.primaryColor,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        actions: [
          IconButton(
            icon: Icon(Iconsax.refresh, color: AppTheme.onPrimaryColor),
            onPressed: _loadAllAvailableSlots,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _buildSlotsList(availabilityController),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddSlotDialog,
        backgroundColor: AppTheme.secondaryColor,
        foregroundColor: Colors.white,
        child: Icon(Iconsax.add),
      ),
    );
  }

  Widget _buildSlotsList(AvailabilityController controller) {
    if (controller.isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
            ),
            const SizedBox(height: 16),
            Text(
              'Loading availability slots...',
              style: TextStyle(
                color: AppTheme.onBackgroundColor.withOpacity(0.6),
              ),
            ),
          ],
        ),
      );
    }

    if (controller.error.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Iconsax.warning_2, size: 48, color: AppTheme.errorColor),
            const SizedBox(height: 16),
            Text(
              'Error loading availability',
              style: TextStyle(
                color: AppTheme.errorColor,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              controller.error,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppTheme.onBackgroundColor.withOpacity(0.6),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _loadAllAvailableSlots,
              icon: Icon(Iconsax.refresh, size: 18),
              label: Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: AppTheme.onPrimaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      );
    }

    final availableSlots = controller.availableSlots.where((slot) => slot.isAvailable).toList();
    
    if (availableSlots.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Iconsax.calendar_remove, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              'No availability slots found',
              style: TextStyle(
                fontSize: 18,
                color: AppTheme.onBackgroundColor.withOpacity(0.6),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Add slots to make yourself available for appointments',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppTheme.onBackgroundColor.withOpacity(0.5),
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: availableSlots.length,
      itemBuilder: (context, index) {
        final slot = availableSlots[index];
        return _buildSlotCard(slot, controller);
      },
    );
  }

  Widget _buildSlotCard(AvailabilitySlot slot, AvailabilityController controller) {
    final hasAppointment = _hasAppointmentForSlot(slot.slotId);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: hasAppointment ? Colors.red.withOpacity(0.1) : Colors.green.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            hasAppointment ? Iconsax.calendar_remove : Iconsax.calendar_tick,
            color: hasAppointment ? Colors.red : Colors.green,
            size: 24,
          ),
        ),
        title: Text(
          _formatDate(slot.date),
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: AppTheme.onBackgroundColor,
            fontSize: 16,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${slot.startTime.format(context)} - ${slot.endTime.format(context)}',
              style: TextStyle(
                fontSize: 14,
                color: AppTheme.onBackgroundColor.withOpacity(0.7),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              hasAppointment ? 'Booked' : 'Available',
              style: TextStyle(
                color: hasAppointment ? Colors.red : Colors.green,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ],
        ),
        trailing: !hasAppointment
            ? IconButton(
                icon: Icon(Iconsax.trash, color: AppTheme.errorColor),
                onPressed: () => _deleteSlot(slot),
              )
            : null,
      ),
    );
  }

  bool _hasAppointmentForSlot(String slotId) {
    final appointmentController = Provider.of<AppointmentController>(context, listen: false);
    return appointmentController.appointments.any((appt) => 
        appt.slotId == slotId && 
        (appt.status == 'confirmed' || appt.status == 'requested'));
  }

  String _formatDate(DateTime date) {
    return DateFormat('MMM dd, yyyy').format(date);
  }

  void _deleteSlot(AvailabilitySlot slot) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: AppTheme.backgroundColor,
        surfaceTintColor: AppTheme.backgroundColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Delete Slot',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.onBackgroundColor,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Are you sure you want to delete this availability slot?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppTheme.onBackgroundColor.withOpacity(0.7),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    style: TextButton.styleFrom(
                      foregroundColor: AppTheme.onBackgroundColor,
                    ),
                    child: Text('Cancel'),
                  ),
                  ElevatedButton(
                    onPressed: () async {
                      Navigator.pop(context);
                      final availabilityController = Provider.of<AvailabilityController>(context, listen: false);
                      
                      final success = await availabilityController.deleteAvailabilitySlot(slot.slotId, _vetId);
                      if (success) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Slot deleted successfully'),
                            backgroundColor: Colors.green,
                          ),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Failed to delete slot: ${availabilityController.error}'),
                            backgroundColor: AppTheme.errorColor,
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.errorColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text('Delete'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}