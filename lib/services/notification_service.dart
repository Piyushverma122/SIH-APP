import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/material.dart';
import 'map_service.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static bool _isInitialized = false;

  /// Initialize the notification service
  static Future<void> initialize() async {
    if (_isInitialized) return;

    // Android initialization settings
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // iOS initialization settings
    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        );

    const InitializationSettings initializationSettings =
        InitializationSettings(
          android: initializationSettingsAndroid,
          iOS: initializationSettingsIOS,
        );

    await _notifications.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    _isInitialized = true;
  }

  /// Handle notification tap
  static void _onNotificationTap(NotificationResponse response) {
    print('Notification tapped: ${response.payload}');
    // Handle navigation or actions when user taps notification
  }

  /// Show zone alert notification
  static Future<void> showZoneAlert({
    required DangerLevel dangerLevel,
    required String locationName,
    required double distanceToCenter,
  }) async {
    await initialize();

    final String title = _getNotificationTitle(dangerLevel);
    final String body = _getNotificationBody(
      dangerLevel,
      locationName,
      distanceToCenter,
    );
    final String emoji = _getNotificationEmoji(dangerLevel);

    // Create notification details based on danger level
    AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'zone_alerts',
      'Zone Safety Alerts',
      channelDescription: 'Notifications for entering different safety zones',
      importance: _getImportance(dangerLevel),
      priority: _getPriority(dangerLevel),
      icon: '@mipmap/ic_launcher',
      color: Color(_getNotificationColor(dangerLevel)),
      enableVibration: true,
      playSound: true,
      styleInformation: BigTextStyleInformation(body),
      // Make high-risk notifications persistent
      ongoing:
          dangerLevel == DangerLevel.extreme || dangerLevel == DangerLevel.high,
      autoCancel: true,
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      interruptionLevel: InterruptionLevel.active,
    );

    NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    // Show the notification
    await _notifications.show(
      dangerLevel
          .index, // Use danger level as ID to replace previous notifications
      '$emoji $title',
      body,
      notificationDetails,
      payload: 'zone_alert_${dangerLevel.name}_$locationName',
    );
  }

  /// Get notification title based on danger level
  static String _getNotificationTitle(DangerLevel level) {
    switch (level) {
      case DangerLevel.safe:
        return 'Safe Zone';
      case DangerLevel.low:
        return 'Low Risk Area';
      case DangerLevel.moderate:
        return 'Moderate Risk Zone';
      case DangerLevel.high:
        return 'High Risk Zone';
      case DangerLevel.extreme:
        return 'EXTREME DANGER!';
    }
  }

  /// Get notification body text
  static String _getNotificationBody(
    DangerLevel level,
    String location,
    double distance,
  ) {
    final String distanceText = distance < 100
        ? 'You are at the center'
        : 'You are ${distance.round()}m from center';

    switch (level) {
      case DangerLevel.safe:
        return 'You\'ve entered a safe area in $location. $distanceText. Enjoy your visit!';
      case DangerLevel.low:
        return 'Low crime area in $location. $distanceText. Stay aware of your surroundings.';
      case DangerLevel.moderate:
        return 'Moderate risk area in $location. $distanceText. Exercise normal caution.';
      case DangerLevel.high:
        return 'High crime area in $location. $distanceText. Stay alert and avoid isolated areas.';
      case DangerLevel.extreme:
        return 'EXTREME DANGER in $location! $distanceText. Consider leaving immediately!';
    }
  }

  /// Get emoji for notification
  static String _getNotificationEmoji(DangerLevel level) {
    switch (level) {
      case DangerLevel.safe:
        return '🟢';
      case DangerLevel.low:
        return '🟡';
      case DangerLevel.moderate:
        return '🟠';
      case DangerLevel.high:
        return '🔴';
      case DangerLevel.extreme:
        return '⚠️';
    }
  }

  /// Get Android importance level
  static Importance _getImportance(DangerLevel level) {
    switch (level) {
      case DangerLevel.safe:
      case DangerLevel.low:
        return Importance.defaultImportance;
      case DangerLevel.moderate:
        return Importance.high;
      case DangerLevel.high:
      case DangerLevel.extreme:
        return Importance.max;
    }
  }

  /// Get Android priority level
  static Priority _getPriority(DangerLevel level) {
    switch (level) {
      case DangerLevel.safe:
      case DangerLevel.low:
        return Priority.defaultPriority;
      case DangerLevel.moderate:
        return Priority.high;
      case DangerLevel.high:
      case DangerLevel.extreme:
        return Priority.max;
    }
  }

  /// Get notification color
  static int _getNotificationColor(DangerLevel level) {
    switch (level) {
      case DangerLevel.safe:
        return 0xFF4CAF50; // Green
      case DangerLevel.low:
        return 0xFF8BC34A; // Light Green
      case DangerLevel.moderate:
        return 0xFFFF9800; // Orange
      case DangerLevel.high:
        return 0xFFE53E3E; // Red theme
      case DangerLevel.extreme:
        return 0xFFF44336; // Bright red
    }
  }

  /// Request notification permissions (for iOS and Android 13+)
  static Future<bool> requestPermissions() async {
    await initialize();

    // For iOS
    final bool? iosResult = await _notifications
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true, badge: true, sound: true);

    // For Android 13+ (API level 33+)
    final bool? androidResult = await _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();

    return (iosResult ?? true) && (androidResult ?? true);
  }

  /// Cancel all notifications
  static Future<void> cancelAll() async {
    await _notifications.cancelAll();
  }

  /// Cancel specific zone notification
  static Future<void> cancelZoneNotification(DangerLevel level) async {
    await _notifications.cancel(level.index);
  }

  /// Show immediate danger alert with high priority
  static Future<void> showEmergencyAlert({
    required String title,
    required String message,
  }) async {
    await initialize();

    AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'emergency_alerts',
      'Emergency Alerts',
      channelDescription: 'Critical safety emergency notifications',
      importance: Importance.max,
      priority: Priority.max,
      icon: '@mipmap/ic_launcher',
      color: const Color(0xFFF44336), // Red
      enableVibration: true,
      playSound: true,
      ongoing: true, // Make it persistent
      autoCancel: false, // Don't auto-dismiss
      fullScreenIntent: true, // Show as full screen on lock screen
      styleInformation: BigTextStyleInformation(message),
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      interruptionLevel: InterruptionLevel.critical,
    );

    NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(
      999, // Emergency notification ID
      '⚠️ $title',
      message,
      notificationDetails,
      payload: 'emergency_alert',
    );
  }
}
