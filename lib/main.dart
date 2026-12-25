import 'dart:async';
import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'routes/routes.dart';
import 'routes/route_names.dart';
import 'bindings/initial_binding.dart';
import 'core/colors/app_colors.dart';
import 'core/utils/shared_prefs_manager.dart';
import 'core/services/notification_service.dart';
import 'core/utils/firebase_safe.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

// top-level handler
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Background message handler
}

void main() {
  if (kReleaseMode) {
    // Release builds: silence debugPrint()/print() so request/response bodies,
    // tokens and OTPs never reach the device log.
    debugPrint = (String? message, {int? wrapWidth}) {};
    runZoned(
      _bootstrap,
      zoneSpecification: ZoneSpecification(
        print: (self, parent, zone, line) {},
      ),
    );
  } else {
    _bootstrap();
  }
}

Future<void> _bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  FlutterError.onError = (details) {
    FlutterError.presentError(details);
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    return true;
  };

  String initialRoute = RoutesName.login_view;
  try {
    // Parallelize core storage and Firebase initialization for instant launch
    await Future.wait([
      ensureFirebase(),
      SharedPrefsManager.init(),
    ]);

    // Cached result: false when Firebase is not configured.
    if (await ensureFirebase()) {
      try {
        FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
      } catch (e) {
        debugPrint("FCM: onBackgroundMessage registration failed: $e");
      }
    }

    // Non-blocking notification service initialization
    NotificationService.instance.initialize().catchError((e) {
      debugPrint("Notification init error: $e");
    });

    if (!SharedPrefsManager.isOnboardingComplete()) {
      initialRoute = RoutesName.onboarding_view;
    } else {
      final token = SharedPrefsManager.getToken();
      if (token != null && token.isNotEmpty) {
        initialRoute = RoutesName.dashboard_view;
      } else {
        initialRoute = RoutesName.login_view;
      }
    }
  } catch (e) {
    debugPrint("Initialization ERROR: $e");
  }

  runApp(MyApp(initialRoute: initialRoute));
}

class MyApp extends StatelessWidget {
  final String initialRoute;

  const MyApp({super.key, required this.initialRoute});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Dhruva.Ai',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          surface: AppColors.background,
        ),
        useMaterial3: true,
      ),
      initialBinding: InitialBinding(),
      initialRoute: initialRoute,
      getPages: AppRoutes.appRoutes(),
    );
  }
}
