import 'package:flutter/foundation.dart';
import 'dart:async';
import 'notification_model.dart';
import '../services/order_service.dart';

/// Singleton service that manages all in-app notifications.
/// Uses ValueNotifier so AppBar badges can listen reactively.
class NotificationService {
  // Singleton instance
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;

  final List<NotificationModel> _notifications = [];
  Timer? _reminderTimer;

  /// Callback to trigger a UI alert (toast) from outside the service.
  void Function(String message)? onAlert;

  /// A ValueNotifier that broadcasts the current unread count.
  /// AppBar icons listen to this to show/hide badges without rebuilding.
  final ValueNotifier<int> unreadCountNotifier = ValueNotifier<int>(0); // Start with 0

  NotificationService._internal() {
    // Initial notifications can be added here from a persistent store or backend
  }

  /// All notifications, newest first.
  List<NotificationModel> get notifications =>
      List.unmodifiable(_notifications.reversed);

  /// Current unread count.
  int get unreadCount =>
      _notifications.where((n) => !n.isRead).length;

  /// Add a new notification and update listeners.
  void addNotification({
    required String title,
    required String message,
    NotificationType type = NotificationType.general,
  }) {
    final notification = NotificationModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      message: message,
      timestamp: DateTime.now(),
      type: type,
    );
    _notifications.add(notification);
    _updateUnreadCount();
  }

  /// Mark a single notification as read.
  void markAsRead(String id) {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index != -1) {
      _notifications[index].isRead = true;
      _updateUnreadCount();
    }
  }

  /// Mark all notifications as read.
  void markAllAsRead() {
    for (final n in _notifications) {
      n.isRead = true;
    }
    _updateUnreadCount();
  }

  /// Schedule a notification to appear after a delay.
  /// Used for payment deadline reminders.
  void scheduleNotification({
    required String title,
    required String message,
    required Duration delay,
    NotificationType type = NotificationType.general,
  }) {
    Future.delayed(delay, () {
      addNotification(title: title, message: message, type: type);
    });
  }

  /// Start a recurring reminder every 15 seconds for a specific payment.
  void startPaymentReminders({
    required String orderId,
    required String amount,
  }) {
    _reminderTimer?.cancel();
    _reminderTimer = Timer.periodic(const Duration(seconds: 15), (timer) {
      // Check if order is still due
      final orders = OrderService().orders;
      final order = orders.where((o) => o.id == orderId).firstOrNull;
      
      if (order != null && order.status != 'due') {
        stopReminders();
        return;
      }

      final message = 'Payment of ৳$amount for Order #$orderId is due! Please pay now.';
      
      // Add to persistent list
      addNotification(
        title: 'PAYMENT DUE',
        message: message,
        type: NotificationType.paymentReminder,
      );

      // Trigger UI alert if listener is set
      if (onAlert != null) {
        onAlert!(message);
      }
    });
  }

  /// Stop all recurring reminders.
  void stopReminders() {
    _reminderTimer?.cancel();
    _reminderTimer = null;
  }

  void _updateUnreadCount() {
    unreadCountNotifier.value = unreadCount;
  }
}
