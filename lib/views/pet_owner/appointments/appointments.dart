// pages/appointment_page.dart
import 'package:flutter/material.dart';
import 'package:pawfect_care/core/theme.dart';
import 'package:pawfect_care/models/appointment_model.dart';
import 'package:pawfect_care/services/pet_service.dart';
import 'package:pawfect_care/services/user_service.dart';
import 'package:provider/provider.dart';
import 'package:pawfect_care/controllers/appointment_controller.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';

class AppointmentPage extends StatefulWidget {
  const AppointmentPage({super.key});

  @override
  State<AppointmentPage> createState() => _AppointmentPageState();
}

class _AppointmentPageState extends State<AppointmentPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final List<String> _tabTitles = ['Requested', 'Upcoming', 'Completed', 'Cancelled'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabTitles.length, vsync: this);
    
    // Load appointments when the page initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final appointmentController = context.read<AppointmentController>();
      appointmentController.loadOwnerAppointments();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(

          'My Appointments',
          style: TextStyle(fontWeight: FontWeight.w600,color: AppTheme.primaryColor),
          
        ),
        foregroundColor: AppTheme.primaryColor,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        bottom: TabBar(
          tabAlignment: TabAlignment.center,
          dividerColor: Colors.transparent,
          controller: _tabController,
          isScrollable: true,
          indicatorColor: Theme.of(context).primaryColor,
          labelColor: Theme.of(context).primaryColor,
          unselectedLabelColor: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600,
          tabs: _tabTitles.map((title) => Tab(
            child: Text(
              title,
              style: TextStyle(fontWeight: FontWeight.w500),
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
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Theme.of(context).primaryColor
                    ),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Loading appointments...',
                    style: TextStyle(
                      color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600,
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
                  Icon(Iconsax.warning_2, size: 48, color: Colors.red),
                  SizedBox(height: 16),
                  Text(
                    'Error loading appointments',
                    style: TextStyle(
                      color: Colors.red,
                      fontSize: 16,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    appointmentController.error,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600,
                    ),
                  ),
                  SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () => appointmentController.loadOwnerAppointments(),
                    icon: Icon(Iconsax.refresh, size: 18),
                    label: Text('Try Again'),
                    style: ElevatedButton.styleFrom(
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
            children: [
              
              // Requested Appointments Tab
              _buildAppointmentList(
                appointments: appointmentController.requestedAppointments,
                emptyMessage: 'No requested appointments',
              ),
              // Upcoming (Confirmed) Appointments Tab
              _buildAppointmentList(
                appointments: appointmentController.confirmedAppointments,
                emptyMessage: 'No upcoming appointments',
              ),
              
              // Completed Appointments Tab
              _buildAppointmentList(
                appointments: appointmentController.completedAppointments,
                emptyMessage: 'No completed appointments',
              ),
              
              // Cancelled Appointments Tab
              _buildAppointmentList(
                appointments: appointmentController.cancelledAppointments,
                emptyMessage: 'No cancelled appointments',
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildAppointmentList({
    required List<Appointment> appointments,
    required String emptyMessage,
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
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        final appointmentController = context.read<AppointmentController>();
        await appointmentController.loadOwnerAppointments();
      },
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: appointments.length,
        itemBuilder: (context, index) {
          final appointment = appointments[index];
          return AppointmentCard(
            appointment: appointment,
            onCancel: () => _cancelAppointment(appointment),
          );
        },
      ),
    );
  }

  Future<void> _cancelAppointment(Appointment appointment) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Cancel Appointment', style: TextStyle(fontWeight: FontWeight.w600)),
        content: Text('Are you sure you want to cancel this appointment?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('No'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: Text('Yes, Cancel'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final appointmentController = context.read<AppointmentController>();
      final success = await appointmentController.cancelAppointment(
        appointment.appointmentId,
        appointment.slotId,
      );

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Appointment cancelled successfully'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to cancel: ${appointmentController.error}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}

class AppointmentCard extends StatelessWidget {
  final Appointment appointment;
  final VoidCallback onCancel;

  const AppointmentCard({
    super.key,
    required this.appointment,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    
    return Card(
      color: AppTheme.primaryColor.withAlpha(20),
        elevation: 2,
        shadowColor: AppTheme.primaryColor.withAlpha(20),
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),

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
                        color: isDarkMode ? Colors.white : Colors.black,
                      ),
                    ),
                  ],
                ),
                _buildStatusBadge(appointment.status),
              ],
            ),
            
            const SizedBox(height: 16),
            const Divider(height: 1),
            const SizedBox(height: 16),
            
            // Appointment Details
            FutureBuilder(
              future: _loadAppointmentDetails(appointment),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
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
                    _buildDetailRow(Iconsax.profile_2user, 'Veterinarian', details?['vetName'] ?? 'Loading...'),
                    SizedBox(height: 16),
                    _buildDetailRow(Iconsax.document, 'Reason', appointment.reason, wrap: true),
                    
                    if (appointment.notes != null && appointment.notes!.isNotEmpty) ...[
                      SizedBox(height: 8),
                      _buildDetailRow(Iconsax.note, 'Notes', appointment.notes!, wrap: true),
                    ],
                  ],
                );
              },
            ),
            
            const SizedBox(height: 16),
            
            // Actions
            if (appointment.status == 'requested' || appointment.status == 'confirmed')
              ElevatedButton.icon(
                onPressed: onCancel,
                icon: Icon(
                  appointment.status == 'requested' ? Iconsax.close_circle : Iconsax.trash,
                  size: 18,
                ),
                label: Text(
                  appointment.status == 'requested' ? 'Cancel Request' : 'Cancel Appointment',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: appointment.status == 'requested' ? Colors.orange : Colors.red,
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
          child: RichText(
                text: TextSpan(
                  style: TextStyle(
                    color: Colors.grey.shade700,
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
        color = Colors.red;
        text = 'Cancelled';
        icon = Iconsax.close_circle;
        break;
      case 'completed':
        color = Colors.blue;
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
      final vet = await userService.getUserById(appointment.veterinarianId);
      
      return {
        'petName': pet?.name ?? 'Unknown Pet',
        'vetName': vet?.name ?? 'Unknown Veterinarian',
      };
    } catch (e) {
      return {
        'petName': 'Error loading pet',
        'vetName': 'Error loading vet',
      };
    }
  }
}