import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import '../models/notification_model.dart';
import 'dart:async';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();
  static final AudioPlayer _audioPlayer = AudioPlayer();
  
  static int _lastUnreadCount = 0;
  static Timer? _pollingTimer;

  static Future<void> init() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    
    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
    );

    await _notificationsPlugin.initialize(initializationSettings);
  }

  static void startPolling(int userId) {
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      checkNewNotifications(userId);
    });
  }

  static void stopPolling() {
    _pollingTimer?.cancel();
  }

  static Future<void> checkNewNotifications(int userId) async {
    final response = await ApiService.get("notifications.php", {
      "action": "get_unread_count",
      "user_id": userId.toString(),
    });

    if (response['success']) {
      int currentCount = response['count'];
      if (currentCount > _lastUnreadCount) {
        // New Notification!
        _showNotification("تنبيه جديد", "لديك رسائل جديدة في قائمة التنبيهات");
        _playSound();
      }
      _lastUnreadCount = currentCount;
    }
  }

  static Future<void> _showNotification(String title, String body) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'medcycle_notif',
      'MedCycle Notifications',
      importance: Importance.max,
      priority: Priority.high,
    );
    
    const NotificationDetails platformChannelSpecifics =
        NotificationDetails(android: androidPlatformChannelSpecifics);
        
    await _notificationsPlugin.show(
      0,
      title,
      body,
      platformChannelSpecifics,
    );
  }

  static Future<void> _playSound() async {
    try {
      // Using a system sound or a generic notification sound
      // For mobile, we can use Source.asset if we have one, 
      // but for now we'll attempt a common system sound if possible 
      // or just rely on flutter_local_notifications default sound.
      // But user asked for "adding sound", so we'll try to play a beep.
      await _audioPlayer.play(AssetSource('sounds/notification.mp3'));
    } catch (e) {
      print("Error playing sound: $e");
    }
  }
  
  static Future<List<NotificationModel>> getNotifications(int userId) async {
    final response = await ApiService.get("notifications.php", {
      "action": "get_notifications",
      "user_id": userId.toString(),
    });

    if (response['success']) {
      return (response['notifications'] as List)
          .map((n) => NotificationModel.fromJson(n))
          .toList();
    }
    return [];
  }

  static Future<void> markAsRead(int notificationId) async {
    await ApiService.post("notifications.php", {
      "action": "mark_as_read",
      "notification_id": notificationId.toString(),
    });
  }
}
