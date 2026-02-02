// views/notifications/notifications_screen.dart
import 'package:flutter/material.dart';
import 'package:pawfect_care/core/theme.dart';
import 'package:pawfect_care/models/notification_model.dart';
import 'package:provider/provider.dart';
import 'package:pawfect_care/controllers/notification_controller.dart';
import 'package:pawfect_care/controllers/auth_controller.dart';
import 'package:intl/intl.dart';
import 'package:iconsax/iconsax.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadNotifications();
    });
  }

  void _loadNotifications() {
    final notificationController = Provider.of<NotificationController>(context, listen: false);
    final authController = Provider.of<AuthController>(context, listen: false);
    final userId = authController.getUser?.id ?? '';
    
    if (userId.isNotEmpty) {
      notificationController.loadUserNotifications(userId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final notificationController = Provider.of<NotificationController>(context);
    final authController = Provider.of<AuthController>(context);
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Notifications',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        actions: [
          if (notificationController.hasUnread)
            IconButton(
              icon: Icon(Iconsax.tick_circle),
              onPressed: () => _markAllAsRead(notificationController, authController),
              tooltip: 'Mark all as read',
            ),
        ],
      ),
      body: _buildBody(notificationController, isDarkMode),
    );
  }

  Widget _buildBody(NotificationController controller, bool isDarkMode) {
    if (controller.isLoading) {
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
              'Loading notifications...',
              style: TextStyle(
                color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600,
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
            Icon(Iconsax.warning_2, size: 48, color: Colors.red),
            SizedBox(height: 16),
            Text(
              'Error loading notifications',
              style: TextStyle(
                color: Colors.red,
                fontSize: 16,
              ),
            ),
            SizedBox(height: 8),
            Text(
              controller.error,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600,
              ),
            ),
            SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _loadNotifications,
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

    if (controller.notifications.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Iconsax.notification, size: 64, color: Colors.grey.shade400),
            SizedBox(height: 16),
            Text(
              'No notifications yet',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade600,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'You\'ll see important updates here',
              style: TextStyle(
                color: Colors.grey.shade500,
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        _loadNotifications();
      },
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: controller.notifications.length,
        separatorBuilder: (context, index) => SizedBox(height: 12),
        itemBuilder: (context, index) {
          final notification = controller.notifications[index];
          return NotificationCard(
            notification: notification,
            onTap: () => _handleNotificationTap(controller, notification),
          );
        },
      ),
    );
  }

  Future<void> _markAllAsRead(NotificationController controller, AuthController authController) async {
    final userId = authController.getUser?.id ?? '';
    if (userId.isNotEmpty) {
      await controller.markAllAsRead(userId);
    }
  }

  void _handleNotificationTap(NotificationController controller, AppNotification notification) {
    if (!notification.isRead) {
      controller.markAsRead(notification.notificationId);
    }

    // Handle notification action based on type and data
    switch (notification.type) {
      case 'Appointment':
        _handleAppointmentNotification(notification);
        break;
      // Add cases for other notification types
      default:
        // Default behavior - just mark as read
        break;
    }
  }

  void _handleAppointmentNotification(AppNotification notification) {
    // Navigate to appointment details
    final appointmentId = notification.data?['appointmentId'];
    if (appointmentId != null) {
      // Navigator.push(
      //   context,
      //   MaterialPageRoute(
      //     builder: (context) => AppointmentDetailsScreen(appointmentId: appointmentId),
      //   ),
      // );
    }
  }
}

class NotificationCard extends StatelessWidget {
  final AppNotification notification;
  final VoidCallback onTap;

  const NotificationCard({
    super.key,
    required this.notification,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      decoration: BoxDecoration(
        color: notification.isRead 
            ? (isDarkMode ? Colors.grey.shade800 : Colors.white)
            : Theme.of(context).primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          if (!notification.isRead)
            BoxShadow(
              color: Theme.of(context).primaryColor.withOpacity(0.1),
              blurRadius: 8,
              offset: Offset(0, 2),
            )
          else
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Notification Icon
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: _getNotificationColor(notification.type).withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _getNotificationIcon(notification.type),
                    size: 20,
                    color: _getNotificationColor(notification.type),
                  ),
                ),
                
                SizedBox(width: 16),
                
                // Notification Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              notification.title,
                              style: TextStyle(
                                fontWeight: notification.isRead ? FontWeight.w500 : FontWeight.w600,
                                fontSize: 16,
                                color: isDarkMode ? Colors.white : Colors.black,
                              ),
                            ),
                          ),
                          if (!notification.isRead)
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: Theme.of(context).primaryColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                      
                      SizedBox(height: 4),
                      
                      Text(
                        notification.message,
                        style: TextStyle(
                          color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade700,
                          fontSize: 14,
                        ),
                      ),
                      
                      SizedBox(height: 8),
                      
                      Text(
                        DateFormat('MMM dd, yyyy - hh:mm a').format(notification.createdAt),
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _getNotificationIcon(String type) {
    switch (type) {
      case 'Appointment':
        return Iconsax.calendar;
      case 'Vaccine':
        return Iconsax.health;
      case 'Blog':
        return Iconsax.document;
      case 'Adoption':
        return Iconsax.pet;
      case 'Reminder':
        return Iconsax.clock;
      case 'Payment':
        return Iconsax.wallet;
      default:
        return Iconsax.notification;
    }
  }

  Color _getNotificationColor(String type) {
    switch (type) {
      case 'Appointment':
        return AppTheme.primaryColor;
      case 'Vaccine':
        return Colors.green;
      case 'Blog':
        return Colors.orange;
      case 'Adoption':
        return AppTheme.secondaryColor;
      case 'Reminder':
        return Colors.amber;
      case 'Payment':
        return Colors.teal;
      default:
        return Colors.grey;
    }
  }
}