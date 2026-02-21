import 'package:flutter/material.dart';
import '../models/index.dart';
import '../services/database_service.dart';

class NotificationProvider with ChangeNotifier {
  List<NotificationModel> _notifications = [];
  List<NotificationModel> _unreadNotifications = [];
  bool _isLoading = false;

  List<NotificationModel> get notifications => _notifications;
  List<NotificationModel> get unreadNotifications => _unreadNotifications;
  bool get isLoading => _isLoading;
  int get unreadCount => _unreadNotifications.length;

  Future<void> loadNotifications() async {
    _isLoading = true;
    notifyListeners();
    try {
      _notifications = await DatabaseService.getNotifications();
      _unreadNotifications = await DatabaseService.getUnreadNotifications();
    } catch (e) {
      debugPrint('Error loading notifications: $e');
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> markAsRead(int id) async {
    try {
      await DatabaseService.markNotificationAsRead(id);
      _unreadNotifications.removeWhere((n) => n.id == id);
      final index = _notifications.indexWhere((n) => n.id == id);
      if (index != -1) {
        _notifications[index].isRead = true;
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Error marking notification as read: $e');
    }
  }

  Future<void> deleteNotification(int id) async {
    try {
      await DatabaseService.deleteNotification(id);
      _notifications.removeWhere((n) => n.id == id);
      _unreadNotifications.removeWhere((n) => n.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting notification: $e');
    }
  }

  Future<void> clearAllNotifications() async {
    try {
      for (var notification in _notifications) {
        if (notification.id != null) {
          await DatabaseService.deleteNotification(notification.id!);
        }
      }
      _notifications.clear();
      _unreadNotifications.clear();
      notifyListeners();
    } catch (e) {
      debugPrint('Error clearing notifications: $e');
    }
  }
}
