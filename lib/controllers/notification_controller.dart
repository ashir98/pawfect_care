// controllers/notification_controller.dart
import 'package:flutter/foundation.dart';
import 'package:pawfect_care/models/notification_model.dart';
import 'package:pawfect_care/services/notification_service.dart';

class NotificationController with ChangeNotifier {
  final NotificationService _notificationService = NotificationService();
  
  // State variables
  List<AppNotification> _notifications = [];
  int _unreadCount = 0;
  bool _isLoading = false;
  String _error = '';

  // Getters
  List<AppNotification> get notifications => _notifications;
  int get unreadCount => _unreadCount;
  bool get isLoading => _isLoading;
  String get error => _error;
  bool get hasUnread => _unreadCount > 0;

  // Load user notifications
  Future<void> loadUserNotifications(String userId) async {
    _setLoading(true);
    _error = '';

    try {
      _notifications = await _notificationService.getUserNotifications(userId);
      _unreadCount = await _notificationService.getUnreadNotificationsCount(userId);
      _error = '';
    } catch (e) {
      _error = 'Failed to load notifications: $e';
      _notifications = [];
      _unreadCount = 0;
    } finally {
      _setLoading(false);
    }
  }

  // Create notification
  Future<bool> createNotification(AppNotification notification) async {
    _setLoading(true);
    _error = '';

    try {
      await _notificationService.createNotification(notification);
      _error = '';
      // Reload notifications to include the new one
      await loadUserNotifications(notification.userId);
      return true;
    } catch (e) {
      _error = 'Failed to create notification: $e';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Mark notification as read
  Future<bool> markAsRead(String notificationId) async {
    _setLoading(true);
    _error = '';

    try {
      await _notificationService.markAsRead(notificationId);
      _error = '';
      // Update local state
      final index = _notifications.indexWhere((n) => n.notificationId == notificationId);
      if (index != -1) {
        _notifications[index] = AppNotification(
          notificationId: _notifications[index].notificationId,
          userId: _notifications[index].userId,
          title: _notifications[index].title,
          message: _notifications[index].message,
          type: _notifications[index].type,
          isRead: true,
          createdAt: _notifications[index].createdAt,
          data: _notifications[index].data,
        );
        _unreadCount--;
      }
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to mark notification as read: $e';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Mark all notifications as read
  Future<bool> markAllAsRead(String userId) async {
    _setLoading(true);
    _error = '';

    try {
      await _notificationService.markAllAsRead(userId);
      _error = '';
      // Update local state
      _notifications = _notifications.map((n) => AppNotification(
        notificationId: n.notificationId,
        userId: n.userId,
        title: n.title,
        message: n.message,
        type: n.type,
        isRead: true,
        createdAt: n.createdAt,
        data: n.data,
      )).toList();
      _unreadCount = 0;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to mark all notifications as read: $e';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Stream notifications for real-time updates
  void startListening(String userId) {
    _notificationService.streamUserNotifications(userId).listen((notifications) {
      _notifications = notifications;
      _unreadCount = notifications.where((n) => !n.isRead).length;
      notifyListeners();
    });
  }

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