// views/vet/appointments/appointments_screen.dart
import 'package:flutter/material.dart';
import 'package:pawfect_care/views/vet/health_record/add_health_record.dart';
import 'package:provider/provider.dart';
import 'package:pawfect_care/controllers/appointment_controller.dart';
import 'package:pawfect_care/controllers/auth_controller.dart';
import 'package:pawfect_care/models/appointment_model.dart';
import 'package:pawfect_care/services/pet_service.dart';
import 'package:pawfect_care/services/user_service.dart';
import 'package:intl/intl.dart';
import 'package:iconsax/iconsax.dart';
import 'package:pawfect_care/core/theme.dart';

class VetAppointmentsScreen extends StatefulWidget {
  const VetAppointmentsScreen({super.key});

  @override
  State<VetAppointmentsScreen> createState() => _VetAppointmentsScreenState();
}

class _VetAppointmentsScreenState extends State<VetAppointmentsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final List<String> _tabTitles = ['Pending', 'Confirmed', 'Completed', 'Cancelled', 'All'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabTitles.length, vsync: this);
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadAppointments();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _loadAppointments() {
    final appointmentController = Provider.of<AppointmentController>(context, listen: false);
    final authController = Provider.of<AuthController>(context, listen: false);
    final vetId = authController.getUser?.id ?? '';
    
    if (vetId.isNotEmpty) {
      appointmentController.loadVeterinarianAppointments(vetId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        
        title: Text(
          'Manage Appointments',
          style: TextStyle(color: AppTheme.primaryColor,),

        ),
        backgroundColor: Colors.white,
        shadowColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        foregroundColor: AppTheme.primaryColor,
        bottom: TabBar(
          dividerColor: Colors.transparent,
          tabAlignment: TabAlignment.start,
          controller: _tabController,
          isScrollable: true,
          indicatorColor: AppTheme.onPrimaryColor,
          labelColor: AppTheme.onPrimaryColor,
          unselectedLabelColor: AppTheme.onPrimaryColor.withOpacity(0.7),
          tabs: _tabTitles.map((title) => Tab(
            child: Text(
              title,
              style: TextStyle(fontWeight: FontWeight.w500,color: AppTheme.primaryColor,),
            ),
          )).toList(),
        ),
      ),
      body: Consumer<AppointmentController>(
        builder: (context, appointmentController, child) {
          if (appointmentController.isLoading && appointmentController.appointments.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Loading appointments...',
                    style: TextStyle(
                      color: AppTheme.onBackgroundColor.withOpacity(0.6),
                    ),
                  ),
                ],
              ),
            );
          }

          if (appointmentController.error.isNotEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Iconsax.warning_2, size: 48, color: AppTheme.errorColor),
                  SizedBox(height: 16),
                  Text(
                    'Error loading appointments',
                    style: TextStyle(
                      color: AppTheme.errorColor,
                      fontSize: 16,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    appointmentController.error,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppTheme.onBackgroundColor.withOpacity(0.6),
                    ),
                  ),
                  SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _loadAppointments,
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

          return TabBarView(
            controller: _tabController,
            children: _tabTitles.map((title) {
              List<Appointment> appointments;
              String emptyMessage;
              bool showActions = false;
              
              switch (title) {
                case 'Pending':
                  appointments = appointmentController.requestedAppointments;
                  emptyMessage = 'No pending appointments';
                  showActions = true;
                  break;
                case 'Confirmed':
                  appointments = appointmentController.confirmedAppointments;
                  emptyMessage = 'No confirmed appointments';
                  break;
                case 'Completed':
                  appointments = appointmentController.completedAppointments;
                  emptyMessage = 'No completed appointments';
                  break;
                case 'Cancelled':
                  appointments = appointmentController.cancelledAppointments;
                  emptyMessage = 'No cancelled appointments';
                  break;
                default:
                  appointments = appointmentController.appointments;
                  emptyMessage = 'No appointments found';
              }
              
              return _buildAppointmentList(
                appointments: appointments,
                emptyMessage: emptyMessage,
                showActions: showActions,
              );
            }).toList(),
          );
        },
      ),
    );
  }

  Widget _buildAppointmentList({
    required List<Appointment> appointments,
    required String emptyMessage,
    required bool showActions,
  }) {
    if (appointments.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Iconsax.calendar_remove, size: 64, color: Colors.grey.shade400),
            SizedBox(height: 16),
            Text(
              emptyMessage,
              style: TextStyle(
                fontSize: 16,
                color: AppTheme.onBackgroundColor.withOpacity(0.6),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async => _loadAppointments(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: appointments.length,
        itemBuilder: (context, index) {
          final appointment = appointments[index];
          return VetAppointmentCard(
            appointment: appointment,
            showActions: showActions,
            onStatusUpdate: (status) => _updateAppointmentStatus(appointment, status),
          );
        },
      ),
    );
  }

  Future<void> _updateAppointmentStatus(Appointment appointment, String status) async {
    final appointmentController = Provider.of<AppointmentController>(context, listen: false);
    final authController = Provider.of<AuthController>(context, listen: false);
    final vetId = authController.getUser?.id ?? '';

    final success = await appointmentController.updateAppointmentStatus(
      appointment.appointmentId,
      status,
      vetId,
    );

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Appointment ${status == 'confirmed' ? 'approved' : 'rejected'}'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update appointment: ${appointmentController.error}'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    }
  }
}

class VetAppointmentCard extends StatelessWidget {
  final Appointment appointment;
  final bool showActions;
  final Function(String) onStatusUpdate;

  const VetAppointmentCard({
    super.key,
    required this.appointment,
    required this.showActions,
    required this.onStatusUpdate,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withAlpha(20),

        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          // BoxShadow(
          //   color: Colors.black.withOpacity(0.1),
          //   blurRadius: 8,
          //   offset: const Offset(0, 4),
          // ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with Date and Status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Iconsax.calendar, size: 18, color: Colors.grey),
                    SizedBox(width: 8),
                    Text(
                      _formatDateTime(appointment.dateTime),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.onBackgroundColor,
                      ),
                    ),
                  ],
                ),
                _buildStatusBadge(appointment.status),
              ],
            ),
            
            SizedBox(height: 16),
            Divider(height: 1, color: Colors.grey.shade300),
            SizedBox(height: 16),
            
            // Appointment Details
            FutureBuilder(
              future: _loadAppointmentDetails(appointment),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
                  ));
                }
                
                if (snapshot.hasError) {
                  return Text('Error loading details');
                }
                
                final details = snapshot.data;
                
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildDetailRow(Iconsax.pet, 'Pet', details?['petName'] ?? 'Loading...'),
                    SizedBox(height: 8),
                    _buildDetailRow(Iconsax.user, 'Owner', details?['ownerName'] ?? 'Loading...'),
                    SizedBox(height: 8),
                    _buildDetailRow(
                      Iconsax.call, 
                      'Contact', 
                      details?['ownerPhone'] ?? details?['ownerEmail'] ?? 'N/A'
                    ),
                    SizedBox(height: 16),
                    _buildDetailRow(Iconsax.document, 'Reason', appointment.reason, wrap: true),
                    
                    if (appointment.notes != null && appointment.notes!.isNotEmpty) ...[
                      SizedBox(height: 8),
                      _buildDetailRow(Iconsax.note, 'Notes', appointment.notes!, wrap: true),
                    ],
                    
                    SizedBox(height: 16),
                    Text(
                      'ID: ${appointment.appointmentId.substring(0, 8)}...',
                      style: TextStyle(
                        fontSize: 12, 
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                );
              },
            ),
            
            SizedBox(height: 16),
            
            // Action Buttons
            if (showActions && appointment.status == 'requested')
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => onStatusUpdate('confirmed'),
                      icon: Icon(Iconsax.tick_circle, size: 18),
                      label: Text('Approve'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => onStatusUpdate('cancelled'),
                      icon: Icon(Iconsax.close_circle, size: 18),
                      label: Text('Reject'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.errorColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
            
            // Mark as Completed button
            if (appointment.status == 'confirmed' && appointment.dateTime.isAfter(DateTime.now()))
              ElevatedButton.icon(
                onPressed: () => onStatusUpdate('completed'),
                icon: Icon(Iconsax.tick_square, size: 18),
                label: Text('Mark as Completed'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: AppTheme.onPrimaryColor,
                  minimumSize: Size(double.infinity, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            
            // Add Health Record button
            if (appointment.status == 'completed')
              ElevatedButton.icon(
                onPressed: () => _navigateToAddHealthRecord(context, appointment),
                icon: Icon(Iconsax.health, size: 18),
                label: Text('Add Health Record'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.secondaryColor,
                  foregroundColor: Colors.white,
                  minimumSize: Size(double.infinity, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value, {bool wrap = false}) {
    return Row(
      crossAxisAlignment: wrap ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        Icon(icon, size: 18, color: Colors.grey),
        SizedBox(width: 12),
        Expanded(
          child: wrap 
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$label:',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: AppTheme.onBackgroundColor,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 14,
                      color: AppTheme.onBackgroundColor.withOpacity(0.7),
                    ),
                  ),
                ],
              )
            : RichText(
                text: TextSpan(
                  style: TextStyle(
                    color: AppTheme.onBackgroundColor.withOpacity(0.7),
                    fontSize: 14,
                  ),
                  children: [
                    TextSpan(
                      text: '$label: ',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    TextSpan(text: value),
                  ],
                ),
              ),
        ),
      ],
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    String text;
    IconData icon;
    
    switch (status) {
      case 'requested':
        color = Colors.orange;
        text = 'Pending';
        icon = Iconsax.clock;
        break;
      case 'confirmed':
        color = Colors.green;
        text = 'Confirmed';
        icon = Iconsax.tick_circle;
        break;
      case 'cancelled':
        color = AppTheme.errorColor;
        text = 'Cancelled';
        icon = Iconsax.close_circle;
        break;
      case 'completed':
        color = AppTheme.primaryColor;
        text = 'Completed';
        icon = Iconsax.tick_square;
        break;
      default:
        color = Colors.grey;
        text = status;
        icon = Iconsax.info_circle;
    }
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    return DateFormat('MMM dd, yyyy - hh:mm a').format(dateTime);
  }

  Future<Map<String, String>> _loadAppointmentDetails(Appointment appointment) async {
    final petService = PetService();
    final userService = UserService();
    
    try {
      final pet = await petService.getPetById(appointment.petId);
      final owner = await userService.getUserById(appointment.ownerId);
      
      return {
        'petName': pet?.name ?? 'Unknown Pet',
        'ownerName': owner?.name ?? 'Unknown Owner',
        'ownerEmail': owner?.email ?? '',
        'ownerPhone': owner?.phone ?? '',
      };
    } catch (e) {
      return {
        'petName': 'Error loading pet',
        'ownerName': 'Error loading owner',
        'ownerEmail': '',
        'ownerPhone': '',
      };
    }
  }

  void _navigateToAddHealthRecord(BuildContext context, Appointment appointment) async {
    final petService = PetService();
    
    try {
      final pet = await petService.getPetById(appointment.petId);
      
      if (pet != null) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AddHealthRecordScreen(pet: pet),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not find pet details'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error loading pet: $e'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    }
  }
}