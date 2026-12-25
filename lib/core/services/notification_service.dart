import 'dart:convert';
import 'dart:developer' as developer;
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../data/models/notification_payload_model.dart';
import '../utils/firebase_safe.dart';
import '../utils/shared_prefs_manager.dart';
import 'notification_navigation_handler.dart';

/// Top-level background message handler for FCM.
/// Must be annotated with `@pragma('vm:entry-point')` to avoid being tree-shaken in release builds.
/// NOTE: Register this in main() before runApp() as well:
///   FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  if (!await ensureFirebase()) return;
  debugPrint("Handling a background message: ${message.messageId}");
  debugPrint("Message data: ${message.data}");
}

/// Service managing Firebase Cloud Messaging (FCM) permissions, tokens,
/// local notification displays for foreground messages, and click-navigation.
class NotificationService {
  NotificationService._internal();
  static final NotificationService instance = NotificationService._internal();

  // Lazy: touching FirebaseMessaging.instance throws when Firebase isn't configured.
  FirebaseMessaging get _fcm => FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotificationsPlugin =
  FlutterLocalNotificationsPlugin();

  // Use a versioned channel ID so Android creates a fresh channel with max importance
  // (existing channels cannot have their importance upgraded programmatically).
  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'high_importance_channel_v2',
    'High Importance Notifications',
    description: 'This channel is used for important push notifications.',
    importance: Importance.max,
    playSound: true,
    enableVibration: true,
    showBadge: true,
  );

  bool _isInitialized = false;
  bool _listenersRegistered = false;

  // Default Android small icon. Flutter's default launcher icon is ic_launcher.
  // Change this if your app uses a different drawable/mipmap resource.
  static const String _androidDefaultIcon = '@mipmap/ic_launcher';

  /// Initializes FCM, Notification Channels, Local Notifications, and Listeners.
  Future<void> initialize() async {
    if (_isInitialized) {
      debugPrint("FCM: NotificationService already initialized. Re-verifying permissions & token...");
      await requestPermission();
      await _initFcmToken();
      return;
    }

    try {
      // 1. Firebase Initialization (never throws; false = not configured)
      debugPrint("FCM: Starting Firebase initialization...");
      if (!await ensureFirebase()) {
        debugPrint("FCM: Firebase not available. Skipping push notification setup.");
        return;
      }

      // 2. Enable Auto Init for FCM
      try {
        await _fcm.setAutoInitEnabled(true);
      } catch (e) {
        debugPrint("FCM WARNING: setAutoInitEnabled failed: $e");
      }

      // 3. Set Top-Level Background Message Handler
      // (Also recommended to call this in main() before runApp().)
      try {
        FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
      } catch (e) {
        debugPrint("FCM WARNING: onBackgroundMessage registration failed: $e");
      }

      // 4. Setup Android Notification Channel & Local Notifications FIRST.
      // This must be ready before foreground messages arrive.
      await _setupLocalNotifications();

      // 5. Request Notification Permission (iOS + Android 13+)
      await requestPermission();

      // 6. Configure Foreground Presentation Options (primarily for iOS).
      // On Android, foreground messages are shown via local notifications in onMessage.
      try {
        await _fcm.setForegroundNotificationPresentationOptions(
          alert: true,
          badge: true,
          sound: true,
        );
      } catch (e) {
        debugPrint("FCM WARNING: setForegroundNotificationPresentationOptions failed: $e");
      }

      // 7. Register FCM Stream Listeners after local notifications are ready.
      _setupMessageListeners();

      // 8. Handle app launch from a local notification tap (terminated state).
      await _handleLocalNotificationLaunch();

      // 9. Handle FCM Token Generation & Refresh
      await _initFcmToken();

      _isInitialized = true;
      debugPrint("FCM: NotificationService fully initialized successfully.");
    } catch (e, stack) {
      debugPrint("FCM ERROR: Error during NotificationService initialization: $e\n$stack");
      developer.log(
        "FCM_TOKEN Error during initialization: $e",
        name: "FCM_TOKEN",
        error: e,
        stackTrace: stack,
      );
    }
  }

  /// Requests notification permission from user (required for iOS & Android 13+).
  Future<void> requestPermission() async {
    try {
      if (!await ensureFirebase()) return;
      debugPrint("FCM: Requesting notification permission via Firebase Messaging...");
      final NotificationSettings settings = await _fcm.requestPermission(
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

      // Android 13+ runtime permission for notifications.
      if (GetPlatform.isAndroid) {
        final status = await Permission.notification.status;
        if (status.isDenied || status.isPermanentlyDenied || status.isRestricted) {
          debugPrint("FCM: Requesting Android POST_NOTIFICATIONS permission via permission_handler...");
          final result = await Permission.notification.request();
          debugPrint("FCM: Android POST_NOTIFICATIONS Permission Status: $result");
        } else {
          debugPrint("FCM: Android POST_NOTIFICATIONS already granted: $status");
        }
      }
    } catch (e, stack) {
      debugPrint('FCM ERROR: Error requesting notification permission: $e\n$stack');
    }
  }

  /// Initializes and configures local notification plugin for foreground display.
  Future<void> _setupLocalNotifications() async {
    try {
      const AndroidInitializationSettings androidSettings =
      AndroidInitializationSettings(_androidDefaultIcon);

      const DarwinInitializationSettings iosSettings = DarwinInitializationSettings(
        requestAlertPermission: false, // requested explicitly via FCM/permission flow
        requestBadgePermission: false,
        requestSoundPermission: false,
      );

      const InitializationSettings initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      await _localNotificationsPlugin.initialize(
        initSettings,
        onDidReceiveNotificationResponse: (NotificationResponse response) {
          debugPrint("FCM Local Notification Tapped: Payload=${response.payload}");
          _handleNotificationTapPayload(response.payload);
        },
      );

      // Create high importance channel on Android.
      final androidImplementation = _localNotificationsPlugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

      if(androidImplementation != null) {
        await androidImplementation.createNotificationChannel(_channel);

        // Request Android notification permission (Android 13+).
        final granted = await androidImplementation.requestNotificationsPermission();
        debugPrint("FCM: Android notification permission granted (local plugin): $granted");
        debugPrint("FCM: Android Notification Channel created: ${_channel.id}");
      }

      debugPrint("FCM: Local notifications initialized successfully.");
    } catch (e, stack) {
      debugPrint("FCM WARNING: Local notifications setup failed: $e\n$stack");
      // Do not rethrow: we still want FCM listeners/token logic to continue.
    }
  }

  /// Handles app launch when it was opened by tapping a local notification.
  Future<void> _handleLocalNotificationLaunch() async {
    try {
      final launchDetails = await _localNotificationsPlugin.getNotificationAppLaunchDetails();
      if (launchDetails?.didNotificationLaunchApp ?? false) {
        final payloadStr = launchDetails!.notificationResponse?.payload;
        debugPrint("FCM: App launched from local notification tap. Payload=$payloadStr");
        if (payloadStr != null && payloadStr.isNotEmpty) {
          // Delay slightly to allow navigation stack/GetX to be ready.
          Future.delayed(const Duration(milliseconds: 500), () {
            _handleNotificationTapPayload(payloadStr);
          });
        }
      }
    } catch (e) {
      debugPrint("FCM WARNING: Failed to handle local notification launch details: $e");
    }
  }

  void _handleNotificationTapPayload(String? payloadStr) {
    if (payloadStr == null || payloadStr.isEmpty) return;
    try {
      final Map<String, dynamic> map = jsonDecode(payloadStr) as Map<String, dynamic>;
      final payload = NotificationPayload.fromMap(map);
      NotificationNavigationHandler.navigateFromPayload(payload);
    } catch (e) {
      debugPrint("FCM ERROR: Error parsing notification tap payload: $e");
    }
  }

  /// Retrieves and logs FCM device token.
  Future<void> _initFcmToken() async {
    debugPrint("FCM: Token retrieval process started...");
    if (!await ensureFirebase()) return;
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
    try {
      _fcm.onTokenRefresh.listen((newToken) async {
        debugPrint("FCM: Token refreshed event received.");
        await SharedPrefsManager.saveFcmToken(newToken);
        _logToken(newToken);
      }, onError: (error, stack) {
        debugPrint("FCM ERROR: Error in onTokenRefresh listener: $error\n$stack");
        developer.log(
          "FCM_TOKEN ERROR in onTokenRefresh: $error",
          name: "FCM_TOKEN",
          error: error,
          stackTrace: stack,
        );
      });
    } catch (e) {
      debugPrint("FCM WARNING: onTokenRefresh subscription failed: $e");
    }
  }

  /// Helper to print the full token in Android Logcat and Flutter Debug Console.
  void _logToken(String token) {
    final String logLine = "FCM_TOKEN: $token";
    debugPrint("==================================================================");
    debugPrint(logLine);
    debugPrint("==================================================================");
    developer.log(logLine, name: "FCM_TOKEN");
  }

  /// Sets up listeners for incoming messages across Foreground, Background, and Terminated states.
  void _setupMessageListeners() {
    if (_listenersRegistered) {
      debugPrint("FCM: Message listeners already registered. Skipping.");
      return;
    }
    _listenersRegistered = true;

    debugPrint("FCM: Registering Foreground, Background, and Terminated message listeners...");
    try {
      _registerMessageListeners();
    } catch (e) {
      debugPrint("FCM WARNING: Registering message listeners failed: $e");
    }
  }

  void _registerMessageListeners() {

    // 1. FOREGROUND STATE: App is open and active
    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      debugPrint("=== FCM FOREGROUND MESSAGE RECEIVED ===");
      debugPrint('Message ID: ${message.messageId}');
      debugPrint('Notification Title: ${message.notification?.title}');
      debugPrint('Notification Body: ${message.notification?.body}');
      debugPrint('Data Payload: ${message.data}');

      developer.log(
        "Foreground Message: ID=${message.messageId}, Title=${message.notification?.title}, Body=${message.notification?.body}, Data=${message.data}",
        name: "FCM_FOREGROUND",
      );

      final payload = NotificationPayload.fromRemoteMessage(message);

      // Display system heads-up notification (works for notification + data-only messages).

      ///impliment by sagarPanse_Dev

      await _showLocalNotification(payload, message: message);

      // Display in-app top banner via GetX.
      _showInAppNotificationBanner(payload, message: message);
    }, onError: (error, stack) {
      debugPrint('=== FCM FOREGROUND MESSAGE STREAM ERROR: $error ===\n$stack');
      developer.log("FCM_FOREGROUND ERROR: $error", name: "FCM_FOREGROUND", error: error, stackTrace: stack);
    });

    // 2. BACKGROUND STATE: App is in background, user taps system notification
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint('=== FCM BACKGROUND NOTIFICATION TAPPED ===');
      debugPrint('Message ID: ${message.messageId}');
      debugPrint('Data Payload: ${message.data}');
      final payload = NotificationPayload.fromRemoteMessage(message);
      NotificationNavigationHandler.navigateFromPayload(payload);
    });

    // 3. TERMINATED STATE: App was completely closed, launched by tapping FCM notification
    _fcm.getInitialMessage().then((RemoteMessage? message) {
      if (message != null) {
        debugPrint('=== FCM TERMINATED NOTIFICATION TAPPED (APP LAUNCH) ===');
        debugPrint('Message ID: ${message.messageId}');
        debugPrint('Data Payload: ${message.data}');
        final payload = NotificationPayload.fromRemoteMessage(message);
        Future.delayed(const Duration(milliseconds: 500), () {
          NotificationNavigationHandler.navigateFromPayload(payload);
        });
      }
    }).catchError((Object e) {
      debugPrint("FCM WARNING: getInitialMessage failed: $e");
    });
  }

  /// Displays a heads-up local notification when app receives FCM message in Foreground state.
  Future<void> _showLocalNotification(
      NotificationPayload payload, {
        RemoteMessage? message,
      }) async {
    try {
      // Fallbacks for data-only messages.
      final String title = _resolveTitle(payload, message);
      final String body = _resolveBody(payload, message);

      if (title.isEmpty && body.isEmpty) {
        debugPrint('FCM LocalNotification skipped: empty title/body.');
        return;
      }

      debugPrint('FCM LocalNotification Display Attempting: Title="$title", Body="$body"');

      final androidDetails = AndroidNotificationDetails(
        _channel.id,
        _channel.name,
        channelDescription: _channel.description,
        importance: Importance.max,
        priority: Priority.high,
        icon: _androidDefaultIcon,
        playSound: true,
        enableVibration: true,
        category: AndroidNotificationCategory.message,
        visibility: NotificationVisibility.public,
        styleInformation: BigTextStyleInformation(body.isEmpty ? title : body),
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
      final int notificationId =
      DateTime.now().millisecondsSinceEpoch.remainder(100000);

      await _localNotificationsPlugin.show(
        notificationId,
        title,
        body,
        notificationDetails,
        payload: jsonPayload,
      );

      debugPrint('FCM LocalNotification Display SUCCESS (ID: $notificationId)');
    } catch (e, stack) {
      debugPrint('FCM LocalNotification Display FAILURE: $e\n$stack');
    }
  }

  /// Displays an in-app top notification banner using GetX for immediate UI feedback.
  void _showInAppNotificationBanner(
      NotificationPayload payload, {
        RemoteMessage? message,
      }) {
    try {
      final title = _resolveTitle(payload, message, fallback: 'New Notification');
      final body = _resolveBody(payload, message);

      if (title.isEmpty && body.isEmpty) return;

      // Avoid calling Get.snackbar before GetMaterialApp/context is ready.
      if (Get.context == null && Get.overlayContext == null) {
        debugPrint("FCM In-App Banner skipped: GetX context not ready.");
        return;
      }

      Get.snackbar(
        title,
        body,
        snackPosition: SnackPosition.TOP,
        backgroundColor: const Color(0xFF1E293B),
        colorText: Colors.white,
        icon: const Icon(Icons.notifications_active, color: Colors.amber),
        margin: const EdgeInsets.all(12),
        borderRadius: 12,
        duration: const Duration(seconds: 5),
        mainButton: TextButton(
          onPressed: () {
            if (Get.isSnackbarOpen) Get.back();
            NotificationNavigationHandler.navigateFromPayload(payload);
          },
          child: const Text(
            'VIEW',
            style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold),
          ),
        ),
        onTap: (_) {
          NotificationNavigationHandler.navigateFromPayload(payload);
        },
      );
      debugPrint("FCM In-App Banner displayed successfully.");
    } catch (e) {
      debugPrint("FCM In-App Banner display warning: $e");
    }
  }

  String _resolveTitle(
      NotificationPayload payload,
      RemoteMessage? message, {
        String fallback = 'Notification',
      }) {
    final title = payload.title ??
        message?.notification?.title ??
        message?.data['title']?.toString() ??
        message?.data['Title']?.toString();
    if (title != null && title.trim().isNotEmpty) return title;
    return fallback;
  }

  String _resolveBody(NotificationPayload payload, RemoteMessage? message) {
    final body = payload.body ??
        message?.notification?.body ??
        message?.data['body']?.toString() ??
        message?.data['Body']?.toString() ??
        message?.data['message']?.toString();
    return body?.trim() ?? '';
  }

  /// Returns cached or fresh FCM Registration Token.
  Future<String?> getFcmToken({bool forceRefresh = false}) async {
    String? token;
    if (!forceRefresh) {
      token = SharedPrefsManager.getFcmToken();
    }

    if (token == null || token.isEmpty) {
      try {
        if (!await ensureFirebase()) return null;
        debugPrint("NotificationService: Calling FirebaseMessaging.instance.getToken()...");
        token = await _fcm.getToken();
        if (token != null && token.isNotEmpty) {
          await SharedPrefsManager.saveFcmToken(token);
          _logToken(token);
        }
      } catch (e, stack) {
        debugPrint("FCM ERROR: getFcmToken failed: $e\n$stack");
      }
    }
    return token;
  }
}