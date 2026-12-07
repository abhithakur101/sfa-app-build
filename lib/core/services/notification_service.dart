import 'dart:convert';
import 'dart:developer' as developer;
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../data/models/notification_payload_model.dart';
import '../utils/shared_prefs_manager.dart';
import 'notification_navigation_handler.dart';

/// Top-level background message handler for FCM.
/// Must be annotated with `@pragma('vm:entry-point')` to avoid being tree-shaken in release builds.
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  debugPrint("Handling a background message: ${message.messageId}");
  debugPrint("Message data: ${message.data}");
}

/// Service managing Firebase Cloud Messaging (FCM) permissions, tokens,
/// local notification displays for foreground messages, and click-navigation.
class NotificationService {
  NotificationService._internal();
  static final NotificationService instance = NotificationService._internal();

  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'high_importance_channel',
    'High Importance Notifications',
    description: 'This channel is used for important push notifications.',
    importance: Importance.max,
    playSound: true,
  );

  bool _isInitialized = false;

  /// Initializes FCM, Notification Channels, Local Notifications, and Listeners.
  Future<void> initialize() async {
    if (_isInitialized) {
      debugPrint("NotificationService already initialized. Re-fetching FCM token...");
      await _initFcmToken();
      return;
    }

    try {
      // 1. Firebase Initialization Check & Execution
      debugPrint("FCM: Starting Firebase initialization...");
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
        debugPrint("FCM: Firebase initialized successfully.");
      } else {
        debugPrint("FCM: Firebase already initialized (App name: ${Firebase.app().name}).");
      }

      // 2. Set Top-Level Background Message Handler
      FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

      // 3. Request Notification Permission
      await requestPermission();

      // 4. Setup Android Notification Channel & Local Notifications
      await _setupLocalNotifications();

      // 5. Configure Foreground Presentation Options
      await _fcm.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );

      // 6. Handle FCM Token Generation & Refresh
      await _initFcmToken();

      // 7. Setup FCM Message Listeners (Foreground, Background Tap, Terminated Tap)
      _setupMessageListeners();

      _isInitialized = true;
      debugPrint("NotificationService fully initialized successfully.");
    } catch (e, stack) {
      debugPrint("FCM ERROR: Error during NotificationService initialization: $e\n$stack");
      developer.log("FCM_TOKEN Error during initialization: $e", name: "FCM_TOKEN", error: e, stackTrace: stack);
    }
  }

  /// Requests notification permission from user (required for iOS & Android 13+).
  Future<void> requestPermission() async {
    try {
      debugPrint("FCM: Requesting notification permission...");
      NotificationSettings settings = await _fcm.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );

      debugPrint('FCM Permission Status: ${settings.authorizationStatus}');
      developer.log('FCM Permission Status: ${settings.authorizationStatus}', name: "FCM_TOKEN");
    } catch (e, stack) {
      debugPrint('FCM ERROR: Error requesting notification permission: $e\n$stack');
    }
  }

  /// Initializes and configures local notification plugin for foreground display.
  Future<void> _setupLocalNotifications() async {
    try {
      const AndroidInitializationSettings androidSettings =
          AndroidInitializationSettings('@mipmap/launcher_icon');

      const DarwinInitializationSettings iosSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      const InitializationSettings initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      await _localNotificationsPlugin.initialize(
        initSettings,
        onDidReceiveNotificationResponse: (NotificationResponse response) {
          if (response.payload != null && response.payload!.isNotEmpty) {
            try {
              final Map<String, dynamic> map = jsonDecode(response.payload!);
              final payload = NotificationPayload.fromMap(map);
              NotificationNavigationHandler.navigateFromPayload(payload);
            } catch (e) {
              debugPrint("FCM ERROR: Error parsing local notification tap payload: $e");
            }
          }
        },
      );

      // Create high importance channel on Android
      final androidImplementation = _localNotificationsPlugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

      if (androidImplementation != null) {
        await androidImplementation.createNotificationChannel(_channel);
      }
    } catch (e) {
      debugPrint("FCM WARNING: Local notifications setup failed: $e");
    }
  }

  /// Retrieves and logs FCM device token.
  Future<void> _initFcmToken() async {
    debugPrint("FCM: Token retrieval process started...");
    try {
      String? token = await _fcm.getToken();

      if (token != null && token.isNotEmpty) {
        await SharedPrefsManager.saveFcmToken(token);
        _logToken(token);
      } else {
        debugPrint("FCM WARNING: Token returned NULL on first attempt. Retrying after 2 seconds...");
        await Future.delayed(const Duration(seconds: 2));
        token = await _fcm.getToken();
        if (token != null && token.isNotEmpty) {
          await SharedPrefsManager.saveFcmToken(token);
          _logToken(token);
        } else {
          debugPrint("FCM ERROR: FCM Token is still NULL or empty after retry.");
          developer.log("FCM_TOKEN ERROR: Token is NULL or empty after retry", name: "FCM_TOKEN");
        }
      }
    } catch (e, stack) {
      debugPrint("FCM ERROR: Failed to retrieve FCM registration token: $e\n$stack");
      developer.log("FCM_TOKEN ERROR: $e", name: "FCM_TOKEN", error: e, stackTrace: stack);
    }

    // Token Refresh Listener
    _fcm.onTokenRefresh.listen((newToken) async {
      debugPrint("FCM: Token refreshed event received.");
      await SharedPrefsManager.saveFcmToken(newToken);
      _logToken(newToken);
    }, onError: (error, stack) {
      debugPrint("FCM ERROR: Error in onTokenRefresh listener: $error\n$stack");
      developer.log("FCM_TOKEN ERROR in onTokenRefresh: $error", name: "FCM_TOKEN", error: error, stackTrace: stack);
    });
  }

  /// Helper to print the full token in Android Logcat and Flutter Debug Console.
  void _logToken(String token) {
    final String logLine = "FCM_TOKEN: $token";

    // 1. Print directly for raw stdout / logcat
    print(logLine);

    // 2. Print via Flutter debugPrint
    debugPrint("==================================================================");
    debugPrint(logLine);
    debugPrint("==================================================================");

    // 3. Log via dart:developer with name "FCM_TOKEN" for Android Logcat tag filtering
    developer.log(logLine, name: "FCM_TOKEN");
  }

  /// Sets up listeners for incoming messages across Foreground, Background, and Terminated states.
  void _setupMessageListeners() {
    // 1. FOREGROUND STATE: App is open and active
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('FCM: Received message in Foreground: ${message.messageId}');
      final payload = NotificationPayload.fromRemoteMessage(message);
      _showLocalNotification(payload);
    });

    // 2. BACKGROUND STATE: App is in background, user taps system notification
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint('FCM: Notification tapped while app in background: ${message.messageId}');
      final payload = NotificationPayload.fromRemoteMessage(message);
      NotificationNavigationHandler.navigateFromPayload(payload);
    });

    // 3. TERMINATED STATE: App was completely closed, launched by tapping notification
    _fcm.getInitialMessage().then((RemoteMessage? message) {
      if (message != null) {
        debugPrint('FCM: App launched from terminated state via notification: ${message.messageId}');
        final payload = NotificationPayload.fromRemoteMessage(message);
        Future.delayed(const Duration(milliseconds: 500), () {
          NotificationNavigationHandler.navigateFromPayload(payload);
        });
      }
    });
  }

  /// Displays a heads-up local notification when app receives FCM message in Foreground state.
  Future<void> _showLocalNotification(NotificationPayload payload) async {
    final title = payload.title ?? 'Notification';
    final body = payload.body ?? '';

    final androidDetails = AndroidNotificationDetails(
      _channel.id,
      _channel.name,
      channelDescription: _channel.description,
      importance: Importance.max,
      priority: Priority.high,
      icon: '@mipmap/launcher_icon',
      playSound: true,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    final String jsonPayload = jsonEncode(payload.toMap());

    await _localNotificationsPlugin.show(
      DateTime.now().millisecondsSinceEpoch.remainder(100000),
      title,
      body,
      notificationDetails,
      payload: jsonPayload,
    );
  }

  /// Returns cached or fresh FCM Registration Token.
  Future<String?> getFcmToken() async {
    String? token = SharedPrefsManager.getFcmToken();
    if (token == null || token.isEmpty) {
      try {
        token = await _fcm.getToken();
        if (token != null && token.isNotEmpty) {
          await SharedPrefsManager.saveFcmToken(token);
        }
      } catch (e) {
        debugPrint("FCM ERROR: getFcmToken failed: $e");
      }
    }
    return token;
  }
}
