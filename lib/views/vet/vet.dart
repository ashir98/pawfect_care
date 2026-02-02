import 'package:flutter/material.dart';
import 'package:pawfect_care/models/user_model.dart';
import 'package:pawfect_care/views/pet_owner/vet_profile/vet_profile.dart';
import 'package:pawfect_care/views/vet/appointments/appointments.dart';
import 'package:pawfect_care/views/vet/availability/availability.dart';
import 'package:pawfect_care/views/vet/health_record/health_record.dart';
import 'package:pawfect_care/views/vet/pets/assigned_pets.dart';
import 'package:pawfect_care/views/vet/profile/profile.dart';
import 'package:provider/provider.dart';
import 'package:pawfect_care/controllers/appointment_controller.dart';
import 'package:pawfect_care/controllers/auth_controller.dart';
import 'package:pawfect_care/models/appointment_model.dart';
import 'package:iconsax/iconsax.dart';
import 'package:pawfect_care/core/theme.dart';

class VetDashboardScreen extends StatefulWidget {
  const VetDashboardScreen({super.key});

  @override
  State<VetDashboardScreen> createState() => _VetDashboardScreenState();
}

class _VetDashboardScreenState extends State<VetDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  void _loadData() {
    final appointmentController = Provider.of<AppointmentController>(context, listen: false);
    final authController = Provider.of<AuthController>(context, listen: false);
    
    appointmentController.loadVeterinarianAppointments(authController.getUser?.id ?? '');
  }

  @override
  Widget build(BuildContext context) {
    final appointmentController = Provider.of<AppointmentController>(context);
    final authController = Provider.of<AuthController>(context);
    final user = authController.getUser;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Veterinarian Dashboard",
          style: Theme.of(context).appBarTheme.titleTextStyle,
        ),
        centerTitle: true,
        backgroundColor: AppTheme.primaryColor,
        elevation: 4,
        actions: [
          IconButton(
            icon: Icon(Iconsax.refresh, color: AppTheme.onPrimaryColor),
            onPressed: _loadData,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _buildBody(context, appointmentController, user),
    );
  }

  Widget _buildBody(BuildContext context, AppointmentController appointmentController, UserModel? user) {
    if (appointmentController.isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
            ),
            const SizedBox(height: 16),
            Text(
              'Loading dashboard...',
              style: TextStyle(
                color: AppTheme.onBackgroundColor.withOpacity(0.6),
                fontSize: 16,
              ),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome Header
          _buildWelcomeHeader(user),
          const SizedBox(height: 24),

          // Quick Stats (Grid)
          _buildStatsGrid(appointmentController),
          const SizedBox(height: 24),

          // Quick Access (Grid)
          _buildQuickAccessGrid(),
          const SizedBox(height: 24),

          // Recent Appointments
          _buildRecentAppointments(appointmentController),
        ],
      ),
    );
  }

  Widget _buildWelcomeHeader(UserModel? user) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.primaryColor.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppTheme.primaryColor,
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryColor.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(
              Iconsax.profile_2user,
              size: 30,
              color: AppTheme.onPrimaryColor,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Welcome, Dr. ${user?.name ?? 'Veterinarian'}",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.onBackgroundColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "Ready to care for your furry patients today!",
                  style: TextStyle(
                    fontSize: 14,
                    color: AppTheme.onBackgroundColor.withOpacity(0.6),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid(AppointmentController controller) {
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      childAspectRatio: 0.7,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      children: [
        _buildStatCard(
          "Total", 
          controller.appointments.length.toString(), 
          Iconsax.calendar, 
          AppTheme.primaryColor
        ),
        _buildStatCard(
          "Pending", 
          controller.requestedAppointments.length.toString(), 
          Iconsax.clock, 
          AppTheme.secondaryColor
        ),
        _buildStatCard(
          "Confirmed", 
          controller.confirmedAppointments.length.toString(), 
          Iconsax.tick_circle, 
          Colors.green
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      decoration: BoxDecoration(
        
        color: color.withOpacity(0.13),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          // BoxShadow(
          //   // color: Colors.black.withOpacity(0.1),
          //   blurRadius: 8,
          //   offset: const Offset(0, 4),
          // ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 45,
              height: 45,
              decoration: BoxDecoration(
                color: color.withOpacity(0.3),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 25, color: color, weight: 12,),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppTheme.onBackgroundColor,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                color: AppTheme.onBackgroundColor.withOpacity(0.6),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickAccessGrid() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Quick Access",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppTheme.onBackgroundColor,
          ),
        ),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          children: [
            _buildQuickAccessButton(
              Iconsax.calendar_edit, 
              "Availability",
              AppTheme.primaryColor,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const VetAvailabilityScreen()),
                );
              }
            ),
            _buildQuickAccessButton(
              Iconsax.pet, 
              "Assigned Pets",
              Colors.green,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AssignedPetsScreen()),
                );
              }
            ),
            _buildQuickAccessButton(
              Iconsax.calendar_tick, 
              "Appointments",
              AppTheme.secondaryColor,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const VetAppointmentsScreen()),
                );
              }
            ),
            _buildQuickAccessButton(
              Iconsax.profile_2user, 
              "My Profile",
              Colors.orange,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => VetProfilePage()),
                );
              }
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickAccessButton(IconData icon, String label, Color color, {required VoidCallback onTap}) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            color: color.withOpacity(0.13),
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
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 25, color: color),
                ),
                const SizedBox(height: 12),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.onBackgroundColor,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRecentAppointments(AppointmentController controller) {
    final recentAppointments = controller.appointments.take(3).toList();
    
    if (recentAppointments.isEmpty) {
      return Container();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Recent Appointments",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppTheme.onBackgroundColor,
          ),
        ),
        const SizedBox(height: 16),
        ...recentAppointments.map((appointment) => _buildAppointmentCard(appointment)),
        const SizedBox(height: 16),
        if (controller.appointments.length > 3)
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const VetAppointmentsScreen()),
                );
              },
              icon: Icon(Iconsax.arrow_right, size: 18),
              label: Text('View All Appointments'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: AppTheme.onPrimaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildAppointmentCard(Appointment appointment) {
    Color statusColor;
    IconData statusIcon;
    
    switch (appointment.status) {
      case 'confirmed':
        statusColor = Colors.green;
        statusIcon = Iconsax.tick_circle;
        break;
      case 'requested':
        statusColor = AppTheme.secondaryColor;
        statusIcon = Iconsax.clock;
        break;
      case 'cancelled':
        statusColor = Colors.red;
        statusIcon = Iconsax.close_circle;
        break;
      default:
        statusColor = Colors.grey;
        statusIcon = Iconsax.info_circle;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withAlpha(20),

        borderRadius: BorderRadius.circular(12),
        // boxShadow: [
        //   BoxShadow(
        //     color: Colors.black.withOpacity(0.1),
        //     blurRadius: 4,
        //     offset: const Offset(0, 2),
        //   ),
        // ],
      ),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: statusColor.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(statusIcon, size: 18, color: statusColor),
        ),
        title: Text(
          _formatDateTime(appointment.dateTime),
          style: TextStyle(
            fontWeight: FontWeight.w500,
            color: AppTheme.onBackgroundColor,
          ),
        ),
        subtitle: Text(
          appointment.reason,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: AppTheme.onBackgroundColor.withOpacity(0.6)),
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: statusColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            appointment.status,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: statusColor,
            ),
          ),
        ),
        onTap: () => _showAppointmentDetails(appointment),
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} at ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  void _showAppointmentDetails(Appointment appointment) {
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Appointment Details',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.onBackgroundColor,
                ),
              ),
              const SizedBox(height: 16),
              _buildDetailRow('Date & Time', _formatDateTime(appointment.dateTime)),
              _buildDetailRow('Status', appointment.status),
              _buildDetailRow('Reason', appointment.reason),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: AppTheme.onPrimaryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: Text('Close'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$label: ',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: AppTheme.onBackgroundColor,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(color: AppTheme.onBackgroundColor.withOpacity(0.7)),
            ),
          ),
        ],
      ),
    );
  }
}