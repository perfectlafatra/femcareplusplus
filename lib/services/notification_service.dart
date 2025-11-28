//femcare_plus\lib\services\notification_service.dart
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  final FlutterLocalNotificationsPlugin _notificationsPlugin =
  FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    try {
      const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('@mipmap/ic_launcher'); // Correction de l'icône

      const DarwinInitializationSettings initializationSettingsDarwin =
      DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      const InitializationSettings initializationSettings = InitializationSettings(
        android: initializationSettingsAndroid,
        iOS: initializationSettingsDarwin,
      );

      await _notificationsPlugin.initialize(
        initializationSettings,
        onDidReceiveNotificationResponse: (NotificationResponse notificationResponse) {
          // Gérer le clic sur la notification si nécessaire
          debugPrint('Notification cliquée: ${notificationResponse.id}');
        },
      );

      debugPrint('✅ Notifications initialisées avec succès');
    } catch (e) {
      debugPrint('❌ Erreur initialisation notifications: $e');
      // Continuer sans notifications plutôt que de planter l'app
    }
  }

  Future<void> showNotification(String title, String body) async {
    try {
      const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
        'femcare_channel',
        'FEMCARE+ Notifications',
        channelDescription: 'Notifications pour le suivi du cycle menstruel',
        importance: Importance.high,
        priority: Priority.high,
        showWhen: true,
        enableVibration: true,
        playSound: true,
      );

      const DarwinNotificationDetails darwinDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      const NotificationDetails notificationDetails = NotificationDetails(
        android: androidDetails,
        iOS: darwinDetails,
      );

      await _notificationsPlugin.show(
        0,
        title,
        body,
        notificationDetails,
      );

      debugPrint('✅ Notification affichée: $title');
    } catch (e) {
      debugPrint('❌ Erreur affichage notification: $e');
    }
  }

  Future<void> scheduleDailyReminder() async {
    try {
      const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
        'femcare_reminders',
        'FEMCARE+ Rappels',
        channelDescription: 'Rappels quotidiens pour le suivi du cycle',
        importance: Importance.high,
        priority: Priority.high,
      );

      const NotificationDetails notificationDetails = NotificationDetails(
        android: androidDetails,
      );

      // Planifier une notification quotidienne à 9h du matin
      await _notificationsPlugin.periodicallyShow(
        1,
        '📅 Rappel FEMCARE+',
        'N\'oubliez pas de noter vos symptômes aujourd\'hui',
        RepeatInterval.daily,
        notificationDetails,
      );

      debugPrint('✅ Rappel quotidien planifié');
    } catch (e) {
      debugPrint('❌ Erreur planification rappel: $e');
    }
  }

  Future<void> cancelAllNotifications() async {
    await _notificationsPlugin.cancelAll();
    debugPrint('✅ Toutes les notifications annulées');
  }
}