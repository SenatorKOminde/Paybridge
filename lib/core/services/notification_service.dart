import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import '../constants/app_constants.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  
  static const AndroidNotificationDetails _androidPlatformChannelSpecifics =
      AndroidNotificationDetails(
    'paybridge_channel',
    'PayBridge Notifications',
    channelDescription: 'Notifications for PayBridge app',
    importance: Importance.high,
    priority: Priority.high,
    showWhen: true,
    enableVibration: true,
    enableLights: true,
    color: Colors.blue, // Primary color
    icon: '@mipmap/ic_launcher',
  );

  static const DarwinNotificationDetails _iOSPlatformChannelSpecifics =
      DarwinNotificationDetails(
    presentAlert: true,
    presentBadge: true,
    presentSound: true,
  );

  static const NotificationDetails _platformChannelSpecifics = NotificationDetails(
    android: _androidPlatformChannelSpecifics,
    iOS: _iOSPlatformChannelSpecifics,
  );

  // Initialize the service
  static Future<void> init() async {
    // Initialize timezone
    tz.initializeTimeZones();

    // Initialize Android settings
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // Initialize iOS settings
    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    // Initialize settings
    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    // Initialize the plugin
    await _notifications.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Request permissions
    await _requestPermissions();
  }

  // Request notification permissions
  static Future<void> _requestPermissions() async {
    try {
      await _notifications.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>()?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
    } catch (e) {
      print('Error requesting notification permissions: $e');
    }
  }

  // Show notification
  static Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
    NotificationDetails? notificationDetails,
  }) async {
    try {
      await _notifications.show(
        id,
        title,
        body,
        notificationDetails ?? _platformChannelSpecifics,
        payload: payload,
      );
    } catch (e) {
      print('Error showing notification: $e');
    }
  }

  // Show invoice notification
  static Future<void> showInvoiceNotification({
    required String invoiceId,
    required String title,
    required String body,
    String? payload,
  }) async {
    try {
      await showNotification(
        id: _generateNotificationId('invoice_$invoiceId'),
        title: title,
        body: body,
        payload: payload ?? 'invoice:$invoiceId',
      );
    } catch (e) {
      print('Error showing invoice notification: $e');
    }
  }

  // Show payment notification
  static Future<void> showPaymentNotification({
    required String transactionId,
    required String title,
    required String body,
    String? payload,
  }) async {
    try {
      await showNotification(
        id: _generateNotificationId('payment_$transactionId'),
        title: title,
        body: body,
        payload: payload ?? 'payment:$transactionId',
      );
    } catch (e) {
      print('Error showing payment notification: $e');
    }
  }

  // Show transaction notification
  static Future<void> showTransactionNotification({
    required String transactionId,
    required String title,
    required String body,
    String? payload,
  }) async {
    try {
      await showNotification(
        id: _generateNotificationId('transaction_$transactionId'),
        title: title,
        body: body,
        payload: payload ?? 'transaction:$transactionId',
      );
    } catch (e) {
      print('Error showing transaction notification: $e');
    }
  }

  // Show reminder notification
  static Future<void> showReminderNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    try {
      await showNotification(
        id: _generateNotificationId('reminder_${DateTime.now().millisecondsSinceEpoch}'),
        title: title,
        body: body,
        payload: payload,
      );
    } catch (e) {
      print('Error showing reminder notification: $e');
    }
  }

  // Show scheduled notification
  static Future<void> showScheduledNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    String? payload,
    NotificationDetails? notificationDetails,
  }) async {
    try {
      await _notifications.zonedSchedule(
        id,
        title,
        body,
        tz.TZDateTime.from(scheduledDate, tz.local),
        notificationDetails ?? _platformChannelSpecifics,
        androidAllowWhileIdle: true,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        payload: payload,
      );
    } catch (e) {
      print('Error showing scheduled notification: $e');
    }
  }

  // Show recurring notification
  static Future<void> showRecurringNotification({
    required int id,
    required String title,
    required String body,
    required RecurringInterval interval,
    String? payload,
    NotificationDetails? notificationDetails,
  }) async {
    try {
      await _notifications.periodicallyShow(
        id,
        title,
        body,
        interval,
        notificationDetails ?? _platformChannelSpecifics,
        payload: payload,
      );
    } catch (e) {
      print('Error showing recurring notification: $e');
    }
  }

  // Cancel notification
  static Future<void> cancelNotification(int id) async {
    try {
      await _notifications.cancel(id);
    } catch (e) {
      print('Error canceling notification: $e');
    }
  }

  // Cancel all notifications
  static Future<void> cancelAllNotifications() async {
    try {
      await _notifications.cancelAll();
    } catch (e) {
      print('Error canceling all notifications: $e');
    }
  }

  // Get pending notifications
  static Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    try {
      return await _notifications.pendingNotificationRequests();
    } catch (e) {
      print('Error getting pending notifications: $e');
      return [];
    }
  }

  // Get delivered notifications (iOS only)
  static Future<List<ActiveNotification>> getDeliveredNotifications() async {
    try {
      return await _notifications.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>()?.getDeliveredNotifications() ?? [];
    } catch (e) {
      print('Error getting delivered notifications: $e');
      return [];
    }
  }

  // Clear delivered notifications (iOS only)
  static Future<void> clearDeliveredNotifications() async {
    try {
      await _notifications.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>()?.clearAllDeliveredNotifications();
    } catch (e) {
      print('Error clearing delivered notifications: $e');
    }
  }

  // Generate unique notification ID
  static int _generateNotificationId(String key) {
    return key.hashCode;
  }

  // Handle notification tap
  static void _onNotificationTapped(NotificationResponse response) {
    // Handle notification tap based on payload
    final payload = response.payload;
    if (payload != null) {
      if (payload.startsWith('invoice:')) {
        final invoiceId = payload.substring(8);
        _handleInvoiceNotificationTap(invoiceId);
      } else if (payload.startsWith('payment:')) {
        final transactionId = payload.substring(8);
        _handlePaymentNotificationTap(transactionId);
      } else if (payload.startsWith('transaction:')) {
        final transactionId = payload.substring(12);
        _handleTransactionNotificationTap(transactionId);
      }
    }
  }

  // Handle invoice notification tap
  static void _handleInvoiceNotificationTap(String invoiceId) {
    // Navigate to invoice detail
    // This will be implemented when we have navigation service
    print('Invoice notification tapped: $invoiceId');
  }

  // Handle payment notification tap
  static void _handlePaymentNotificationTap(String transactionId) {
    // Navigate to payment detail
    // This will be implemented when we have navigation service
    print('Payment notification tapped: $transactionId');
  }

  // Handle transaction notification tap
  static void _handleTransactionNotificationTap(String transactionId) {
    // Navigate to transaction detail
    // This will be implemented when we have navigation service
    print('Transaction notification tapped: $transactionId');
  }

  // Show invoice status update notification
  static Future<void> showInvoiceStatusUpdate({
    required String invoiceId,
    required String status,
    required String invoiceNumber,
  }) async {
    String title;
    String body;

    switch (status.toLowerCase()) {
      case 'approved':
        title = 'Invoice Approved! 🎉';
        body = 'Invoice #$invoiceNumber has been approved and is now available for purchase.';
        break;
      case 'purchased':
        title = 'Invoice Purchased! 💰';
        body = 'Invoice #$invoiceNumber has been purchased successfully.';
        break;
      case 'paid':
        title = 'Invoice Paid! ✅';
        body = 'Invoice #$invoiceNumber has been paid in full.';
        break;
      case 'overdue':
        title = 'Invoice Overdue! ⚠️';
        body = 'Invoice #$invoiceNumber is now overdue. Please take action.';
        break;
      default:
        title = 'Invoice Update';
        body = 'Invoice #$invoiceNumber status has been updated to $status.';
    }

    await showInvoiceNotification(
      invoiceId: invoiceId,
      title: title,
      body: body,
    );
  }

  // Show payment confirmation notification
  static Future<void> showPaymentConfirmation({
    required String transactionId,
    required double amount,
    required String currency,
    required String paymentMethod,
  }) async {
    final title = 'Payment Confirmed! 💳';
    final body = 'Payment of $currency ${amount.toStringAsFixed(2)} via $paymentMethod has been confirmed.';

    await showPaymentNotification(
      transactionId: transactionId,
      title: title,
      body: body,
    );
  }

  // Show payment failure notification
  static Future<void> showPaymentFailure({
    required String transactionId,
    required String reason,
  }) async {
    final title = 'Payment Failed! ❌';
    final body = 'Payment failed: $reason. Please try again.';

    await showPaymentNotification(
      transactionId: transactionId,
      title: title,
      body: body,
    );
  }

  // Show reminder for due invoices
  static Future<void> showDueInvoiceReminder({
    required String invoiceId,
    required String invoiceNumber,
    required DateTime dueDate,
    required int daysUntilDue,
  }) async {
    String title;
    String body;

    if (daysUntilDue == 0) {
      title = 'Invoice Due Today! 📅';
      body = 'Invoice #$invoiceNumber is due today.';
    } else if (daysUntilDue < 0) {
      title = 'Invoice Overdue! ⚠️';
      body = 'Invoice #$invoiceNumber is ${daysUntilDue.abs()} days overdue.';
    } else {
      title = 'Invoice Due Soon! ⏰';
      body = 'Invoice #$invoiceNumber is due in $daysUntilDue days.';
    }

    await showInvoiceNotification(
      invoiceId: invoiceId,
      title: title,
      body: body,
    );
  }

  // Show welcome notification
  static Future<void> showWelcomeNotification({
    required String userName,
  }) async {
    final title = 'Welcome to PayBridge! 🎉';
    final body = 'Hi $userName! Welcome to your supply chain financing platform.';

    await showNotification(
      id: _generateNotificationId('welcome_${userName.hashCode}'),
      title: title,
      body: body,
    );
  }

  // Show KYC reminder notification
  static Future<void> showKycReminder({
    required String userName,
  }) async {
    final title = 'Complete Your Profile! 📋';
    final body = 'Hi $userName! Please complete your KYC verification to unlock all features.';

    await showNotification(
      id: _generateNotificationId('kyc_reminder_${userName.hashCode}'),
      title: title,
      body: body,
    );
  }

  // Show security alert notification
  static Future<void> showSecurityAlert({
    required String title,
    required String body,
  }) async {
    await showNotification(
      id: _generateNotificationId('security_${DateTime.now().millisecondsSinceEpoch}'),
      title: '🔒 $title',
      body: body,
    );
  }

  // Show system maintenance notification
  static Future<void> showSystemMaintenance({
    required String title,
    required String body,
    DateTime? scheduledTime,
  }) async {
    if (scheduledTime != null) {
      await showScheduledNotification(
        id: _generateNotificationId('maintenance_${scheduledTime.millisecondsSinceEpoch}'),
        title: '🔧 $title',
        body: body,
        scheduledDate: scheduledTime,
      );
    } else {
      await showNotification(
        id: _generateNotificationId('maintenance_${DateTime.now().millisecondsSinceEpoch}'),
        title: '🔧 $title',
        body: body,
      );
    }
  }

  // Dispose
  static Future<void> dispose() async {
    try {
      await _notifications.close();
    } catch (e) {
      print('Error disposing notification service: $e');
    }
  }
}
