import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'database_service.dart';
import '../models/index.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    const AndroidInitializationSettings androidInitializationSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings iosInitializationSettings =
        DarwinInitializationSettings();

    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: androidInitializationSettings,
      iOS: iosInitializationSettings,
    );

    await flutterLocalNotificationsPlugin.initialize(initializationSettings);
  }

  static Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    const AndroidNotificationDetails androidNotificationDetails =
        AndroidNotificationDetails(
      'channel_id',
      'channel_name',
      channelDescription: 'channel_description',
      importance: Importance.high,
      priority: Priority.high,
    );

    const DarwinNotificationDetails iosNotificationDetails =
        DarwinNotificationDetails();

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidNotificationDetails,
      iOS: iosNotificationDetails,
    );

    await flutterLocalNotificationsPlugin.show(
      id,
      title,
      body,
      notificationDetails,
      payload: payload,
    );
  }

  static Future<void> sendAppointmentReminder(Appointment appointment) async {
    final notification = NotificationModel(
      title: 'Напоминание о записи',
      message: 'У вас запись на обслуживание',
      type: NotificationType.reminder,
      clientId: appointment.clientId,
    );

    await DatabaseService.insertNotification(notification);
    await showNotification(
      id: appointment.id ?? DateTime.now().millisecond,
      title: notification.title,
      body: notification.message,
    );
  }

  static Future<void> sendAppointmentCompleted(Appointment appointment) async {
    final notification = NotificationModel(
      title: 'Обслуживание завершено',
      message: 'Ваше автомобиль готово к использованию',
      type: NotificationType.completed,
      clientId: appointment.clientId,
    );

    await DatabaseService.insertNotification(notification);
    await showNotification(
      id: appointment.id ?? DateTime.now().millisecond,
      title: notification.title,
      body: notification.message,
    );
  }

  static Future<void> sendCustomNotification({
    required int clientId,
    required String title,
    required String message,
    NotificationType type = NotificationType.alert,
  }) async {
    final notification = NotificationModel(
      title: title,
      message: message,
      type: type,
      clientId: clientId,
    );

    await DatabaseService.insertNotification(notification);
    await showNotification(
      id: DateTime.now().millisecond,
      title: title,
      body: message,
    );
  }
}
