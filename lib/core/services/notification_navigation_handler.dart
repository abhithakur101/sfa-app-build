import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../../data/models/notification_payload_model.dart';
import '../../routes/route_names.dart';
import '../utils/shared_prefs_manager.dart';

/// Class responsible for routing to the target screen based on FCM notification payload.
class NotificationNavigationHandler {
  /// Resolves target route and navigates using GetX.
  static void navigateFromPayload(NotificationPayload payload) {
    try {
      final token = SharedPrefsManager.getToken();
      if (token == null || token.isEmpty) {
        debugPrint('FCM Notification tap ignored: User is not authenticated.');
        return;
      }

      final String? route = payload.route?.trim();
      final String? type = payload.type?.trim().toLowerCase();
      final Map<String, dynamic> arguments = payload.rawData;

      if (payload.id != null && payload.id!.isNotEmpty) {
        arguments['id'] = payload.id;
      }

      String? targetRoute;

      // 1. Direct route matching
      if (route != null && route.isNotEmpty) {
        targetRoute = _normalizeRouteName(route);
      }

      // 2. Type-based routing fallback
      if (targetRoute == null && type != null && type.isNotEmpty) {
        targetRoute = _mapTypeToRoute(type);
      }

      // 3. Fallback to dashboard if route cannot be determined
      targetRoute ??= RoutesName.dashboard_view;

      debugPrint('FCM Notification Navigating to: $targetRoute with args: $arguments');

      // Execute navigation using Get.toNamed
      if (Get.currentRoute != targetRoute) {
        Get.toNamed(targetRoute, arguments: arguments);
      }
    } catch (e, stack) {
      debugPrint('Error navigating from FCM notification payload: $e\n$stack');
    }
  }

  /// Maps string route name or path to app [RoutesName] constant.
  static String? _normalizeRouteName(String inputRoute) {
    final formatted = inputRoute.startsWith('/') ? inputRoute : '/$inputRoute';

    // Map common route variants
    switch (formatted) {
      case RoutesName.attendance_calendar_view:
      case '/attendance_calendar':
      case '/attendance':
        return RoutesName.attendance_calendar_view;

      case RoutesName.attendance_list_view:
      case '/attendance_list':
        return RoutesName.attendance_list_view;

      case RoutesName.apply_regularization_view:
      case '/apply_regularization':
        return RoutesName.apply_regularization_view;

      case RoutesName.regularization_request_status_view:
      case '/regularization_status':
        return RoutesName.regularization_request_status_view;

      case RoutesName.leave_management_view:
      case '/leave_management':
      case '/leave':
        return RoutesName.leave_management_view;

      case RoutesName.apply_leave_view:
      case '/apply_leave':
        return RoutesName.apply_leave_view;

      case RoutesName.leave_request_details_view:
      case '/leave_request_details':
      case '/leave_details':
        return RoutesName.leave_request_details_view;

      case RoutesName.daily_visit_plans_view:
      case '/daily_visit_plans':
      case '/visit_plans':
      case '/daily_visit':
        return RoutesName.daily_visit_plans_view;

      case RoutesName.monthly_journey_plan_view:
      case '/monthly_journey_plan':
      case '/mjp':
        return RoutesName.monthly_journey_plan_view;

      case RoutesName.visit_history_view:
      case '/visit_history':
        return RoutesName.visit_history_view;

      case RoutesName.visit_details_view:
      case '/visit_details':
        return RoutesName.visit_details_view;

      case RoutesName.event_planner_view:
      case '/event_planner':
      case '/event':
      case '/meeting':
      case RoutesName.meeting_activities_view:
        return RoutesName.meeting_activities_view;

      case RoutesName.create_event_view:
      case '/create_event':
        return RoutesName.create_event_view;

      case RoutesName.product_catalogue_view:
      case '/product_catalogue':
      case '/products':
        return RoutesName.product_catalogue_view;

      case RoutesName.my_performance_view:
      case '/my_performance':
      case '/performance':
        return RoutesName.my_performance_view;

      case RoutesName.expense_claim_view:
      case '/expense_claim':
      case '/expense':
        return RoutesName.expense_claim_view;

      case RoutesName.help_support_view:
      case '/help_support':
      case '/help':
        return RoutesName.help_support_view;

      case RoutesName.profile_view:
      case '/profile':
        return RoutesName.profile_view;

      case RoutesName.reports_view:
      case '/reports':
      case '/report':
        return RoutesName.reports_view;

      case RoutesName.order_view:
      case '/order':
      case '/orders':
        return RoutesName.order_view;

      case RoutesName.dashboard_view:
      case '/dashboard':
        return RoutesName.dashboard_view;

      default:
        // If route string already starts with slash and is non-empty, try using it
        return formatted;
    }
  }

  /// Maps payload `type` to corresponding route.
  static String? _mapTypeToRoute(String type) {
    switch (type) {
      case 'leave':
      case 'leave_request':
      case 'leave_details':
      case 'leave_approval':
        return RoutesName.leave_management_view;

      case 'attendance':
      case 'attendance_calendar':
      case 'checkin':
        return RoutesName.attendance_calendar_view;

      case 'regularization':
      case 'attendance_regularization':
        return RoutesName.regularization_request_status_view;

      case 'visit':
      case 'visit_plan':
      case 'daily_visit':
        return RoutesName.daily_visit_plans_view;

      case 'mjp':
      case 'monthly_journey':
        return RoutesName.monthly_journey_plan_view;

      case 'event':
      case 'event_planner':
      case 'meeting':
      case 'meeting_activity':
        return RoutesName.meeting_activities_view;

      case 'order':
      case 'orders':
      case 'sales_order':
        return RoutesName.order_view;

      case 'report':
      case 'reports':
        return RoutesName.reports_view;

      case 'expense':
      case 'expense_claim':
        return RoutesName.expense_claim_view;

      case 'profile':
        return RoutesName.profile_view;

      default:
        return RoutesName.dashboard_view;
    }
  }
}
