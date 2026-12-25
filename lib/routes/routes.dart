import 'package:get/get.dart';
import 'package:flutter_practice_sr_level/presentation/meetings/meeting_activity_list_screen.dart';
import 'package:flutter_practice_sr_level/presentation/meetings/create_meeting_activity_screen.dart';
import 'package:flutter_practice_sr_level/presentation/meetings/meeting_activity_viewmodel.dart';
import 'package:flutter_practice_sr_level/data/datasource/remote/attendance_api_service.dart';
import 'package:flutter_practice_sr_level/data/repositories/attendance_repository_impl.dart';
import 'package:flutter_practice_sr_level/domain/repositories/attendance_repository.dart';
import 'package:flutter_practice_sr_level/presentation/login/login_screen.dart';
import 'package:flutter_practice_sr_level/presentation/login/login_viewmodel.dart';
import 'package:flutter_practice_sr_level/presentation/forgot_password/forgot_password_screen.dart';
import 'package:flutter_practice_sr_level/presentation/forgot_password/forgot_password_viewmodel.dart';
import 'package:flutter_practice_sr_level/presentation/otp_verification/otp_verification_screen.dart';
import 'package:flutter_practice_sr_level/presentation/otp_verification/otp_verification_viewmodel.dart';
import 'package:flutter_practice_sr_level/presentation/home/home_screen.dart';
import 'package:flutter_practice_sr_level/presentation/home/home_viewmodel.dart';
import 'package:flutter_practice_sr_level/presentation/tickets/tickets_viewmodel.dart';
import 'package:flutter_practice_sr_level/presentation/tickets/create_plan_screen.dart';
import 'package:flutter_practice_sr_level/presentation/tickets/create_plan_viewmodel.dart';
import 'package:flutter_practice_sr_level/presentation/tickets/customer_summary_screen.dart';
import 'package:flutter_practice_sr_level/presentation/tickets/customer_profile_screen.dart';
import 'package:flutter_practice_sr_level/presentation/tickets/visit_details_screen.dart';
import 'package:flutter_practice_sr_level/presentation/tickets/visit_details_viewmodel.dart';
import 'package:flutter_practice_sr_level/presentation/tickets/actions/collect_payment_screen.dart';
import 'package:flutter_practice_sr_level/presentation/tickets/actions/sales_return_screen.dart';
import 'package:flutter_practice_sr_level/presentation/tickets/actions/market_survey_screen.dart';
import 'package:flutter_practice_sr_level/presentation/tickets/actions/visit_more_menu_screen.dart';
import 'package:flutter_practice_sr_level/presentation/tickets/actions/stock_audit_screen.dart';
import 'package:flutter_practice_sr_level/presentation/tickets/actions/call_manager_screen.dart';
import 'package:flutter_practice_sr_level/presentation/tickets/actions/competitor_info_screen.dart';
import 'package:flutter_practice_sr_level/presentation/tickets/actions/credit_request_screen.dart';
import 'package:flutter_practice_sr_level/presentation/tickets/actions/scheme_claims_screen.dart';
import 'package:flutter_practice_sr_level/presentation/tickets/actions/display_photos_screen.dart';
import 'package:flutter_practice_sr_level/presentation/tickets/actions/visit_note_screen.dart';
import 'package:flutter_practice_sr_level/presentation/tickets/actions/target_screen.dart';
import 'package:flutter_practice_sr_level/presentation/tickets/actions/next_beat_screen.dart';
import 'package:flutter_practice_sr_level/presentation/tickets/actions/sync_queue_screen.dart';
import 'package:flutter_practice_sr_level/presentation/tickets/select_customers/select_customers_screen.dart';
import 'package:flutter_practice_sr_level/presentation/tickets/select_customers/select_customers_viewmodel.dart';
import 'package:flutter_practice_sr_level/presentation/tickets/review_plan/review_plan_screen.dart';
import 'package:flutter_practice_sr_level/presentation/tickets/review_plan/review_plan_viewmodel.dart';
import 'package:flutter_practice_sr_level/presentation/check_in/visit_check_in_screen.dart';
import 'package:flutter_practice_sr_level/presentation/check_in/visit_check_in_controller.dart';
import 'package:flutter_practice_sr_level/presentation/team/team_screen.dart';
import 'package:flutter_practice_sr_level/presentation/order/order_screen.dart';
import 'package:flutter_practice_sr_level/presentation/dashboard/dashboard_screen.dart';
import 'package:flutter_practice_sr_level/presentation/dashboard/dashboard_viewmodel.dart';
import 'package:flutter_practice_sr_level/presentation/explore/add_outlet_viewmodel.dart';
import 'package:flutter_practice_sr_level/presentation/favorites/favorites_viewmodel.dart';
import 'package:flutter_practice_sr_level/presentation/onboarding/onboarding_screen.dart';
import 'package:flutter_practice_sr_level/presentation/onboarding/onboarding_viewmodel.dart';
import 'package:flutter_practice_sr_level/presentation/home/widgets/attendance_camera_screen.dart';
import 'package:flutter_practice_sr_level/presentation/account/attendance_list_screen.dart';
import 'package:flutter_practice_sr_level/presentation/account/attendance_viewmodel.dart';
import 'package:flutter_practice_sr_level/presentation/attendance/attendance_calendar_screen.dart';
import 'package:flutter_practice_sr_level/presentation/attendance/attendance_calendar_viewmodel.dart';
import 'package:flutter_practice_sr_level/presentation/attendance/apply_regularization_screen.dart';
import 'package:flutter_practice_sr_level/presentation/attendance/apply_regularization_viewmodel.dart';
import 'package:flutter_practice_sr_level/presentation/attendance/regularization_request_status_screen.dart';
import 'package:flutter_practice_sr_level/presentation/attendance/regularization_request_status_viewmodel.dart';
import 'package:flutter_practice_sr_level/presentation/leave/leave_dashboard_screen.dart';
import 'package:flutter_practice_sr_level/presentation/leave/leave_dashboard_viewmodel.dart';
import 'package:flutter_practice_sr_level/presentation/leave/apply_leave_screen.dart';
import 'package:flutter_practice_sr_level/presentation/leave/apply_leave_viewmodel.dart';
import 'package:flutter_practice_sr_level/presentation/leave/leave_request_details_screen.dart';
import 'package:flutter_practice_sr_level/presentation/leave/leave_request_details_viewmodel.dart';
import 'package:flutter_practice_sr_level/data/datasource/remote/leave_api_service.dart';
import 'package:flutter_practice_sr_level/data/repositories/leave_repository_impl.dart';
import 'package:flutter_practice_sr_level/presentation/tickets/daily_visit_plans_screen.dart';
import 'package:flutter_practice_sr_level/presentation/tickets/visit_plans_viewmodel.dart';
import 'package:flutter_practice_sr_level/presentation/tickets/monthly_journey_plan_screen.dart';
import 'package:flutter_practice_sr_level/presentation/tickets/monthly_journey_viewmodel.dart';
import 'package:flutter_practice_sr_level/presentation/tickets/visit_history_screen.dart';
import 'package:flutter_practice_sr_level/presentation/tickets/visit_history_viewmodel.dart';
import 'package:flutter_practice_sr_level/presentation/events/event_planner_screen.dart';
import 'package:flutter_practice_sr_level/presentation/events/event_planner_viewmodel.dart';
import 'package:flutter_practice_sr_level/presentation/events/create_event_screen.dart';
import 'package:flutter_practice_sr_level/presentation/events/create_event_viewmodel.dart';
import 'package:flutter_practice_sr_level/presentation/product_catalogue/product_catalogue_screen.dart';
import 'package:flutter_practice_sr_level/presentation/product_catalogue/product_catalogue_viewmodel.dart';
import 'package:flutter_practice_sr_level/presentation/my_performance/my_performance_screen.dart';
import 'package:flutter_practice_sr_level/presentation/my_performance/my_performance_viewmodel.dart';
import 'package:flutter_practice_sr_level/presentation/expense_claim/expense_claim_screen.dart';
import 'package:flutter_practice_sr_level/presentation/expense_claim/expense_claim_viewmodel.dart';
import 'package:flutter_practice_sr_level/data/datasource/remote/expense_api_service.dart';
import 'package:flutter_practice_sr_level/data/repositories/expense_repository_impl.dart';
import 'package:flutter_practice_sr_level/domain/repositories/expense_repository.dart';
import 'package:flutter_practice_sr_level/data/datasource/remote/primary_order_api_service.dart';
import 'package:flutter_practice_sr_level/data/repositories/primary_order_repository_impl.dart';
import 'package:flutter_practice_sr_level/domain/repositories/primary_order_repository.dart';
import 'package:flutter_practice_sr_level/presentation/order/primary_order_controller.dart';
import 'package:flutter_practice_sr_level/presentation/order/take_primary_order_screen.dart';
import 'package:flutter_practice_sr_level/presentation/order/primary_order_list_screen.dart';
import 'package:flutter_practice_sr_level/presentation/order/primary_order_detail_screen.dart';
import 'package:flutter_practice_sr_level/presentation/tickets/actions/mechanic_coupon_scanner_screen.dart';
import 'package:flutter_practice_sr_level/presentation/tickets/actions/mechanic_coupon_scanner_viewmodel.dart';
import 'package:flutter_practice_sr_level/presentation/help_support/help_support_screen.dart';
import 'package:flutter_practice_sr_level/presentation/help_support/help_support_viewmodel.dart';
import 'package:flutter_practice_sr_level/presentation/profile/profile_screen.dart';
import 'package:flutter_practice_sr_level/presentation/profile/profile_viewmodel.dart';
import 'package:flutter_practice_sr_level/presentation/reset_password/reset_password_screen.dart';
import 'package:flutter_practice_sr_level/presentation/reset_password/reset_password_viewmodel.dart';
import 'package:flutter_practice_sr_level/presentation/reports/reports_screen.dart';
import 'package:flutter_practice_sr_level/presentation/reports/reports_viewmodel.dart';
import 'package:flutter_practice_sr_level/data/datasource/remote/reports_api_service.dart';
import 'package:flutter_practice_sr_level/data/repositories/reports_repository_impl.dart';
import 'package:flutter_practice_sr_level/domain/usecases/login_usecase.dart';
import 'package:flutter_practice_sr_level/domain/usecases/forgot_password_usecase.dart';
import 'package:flutter_practice_sr_level/domain/usecases/send_login_otp_usecase.dart';
import 'package:flutter_practice_sr_level/domain/usecases/verify_otp_usecase.dart';
import 'package:flutter_practice_sr_level/domain/usecases/verify_login_otp_usecase.dart';
import 'package:flutter_practice_sr_level/domain/usecases/update_password_usecase.dart';
import 'package:flutter_practice_sr_level/domain/usecases/get_tickets_usecase.dart';
import 'package:flutter_practice_sr_level/domain/usecases/get_events_usecase.dart';
import 'package:flutter_practice_sr_level/data/repositories/auth_repository_impl.dart';
import 'package:flutter_practice_sr_level/data/repositories/event_repository_impl.dart';
import 'package:flutter_practice_sr_level/data/repositories/ticket_repository_impl.dart';
import 'package:flutter_practice_sr_level/data/datasource/remote/auth_api_service.dart';
import 'package:flutter_practice_sr_level/data/datasource/remote/visit_plans_api_service.dart';
import 'package:flutter_practice_sr_level/data/datasource/remote/visit_api_service.dart';
import 'package:flutter_practice_sr_level/domain/repositories/ticket_repository.dart';
import 'package:flutter_practice_sr_level/domain/repositories/auth_repository.dart';
import 'package:flutter_practice_sr_level/routes/route_names.dart';

class AppRoutes {
  static List<GetPage> appRoutes() => [
    GetPage(
      name: RoutesName.onboarding_view,
      page: () => const OnboardingScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => OnboardingViewModel());
      }),
    ),
    GetPage(
      name: RoutesName.visit_history_view,
      page: () => const VisitHistoryScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => VisitHistoryViewModel());
      }),
    ),
    GetPage(
      name: RoutesName.login_view,
      page: () => const LoginScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => AuthApiService(), fenix: true);
        Get.lazyPut<AuthRepository>(
          () => AuthRepositoryImpl(Get.find<AuthApiService>()),
          fenix: true,
        );
        Get.lazyPut(() => LoginUseCase(Get.find<AuthRepository>()));
        Get.lazyPut(() => LoginViewModel(Get.find<LoginUseCase>()));
      }),
    ),
    GetPage(
      name: RoutesName.otp_view,
      page: () => const OtpVerificationScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => AuthApiService(), fenix: true);
        Get.lazyPut<AuthRepository>(
          () => AuthRepositoryImpl(Get.find<AuthApiService>()),
          fenix: true,
        );
        Get.lazyPut(() => VerifyOtpUseCase(Get.find<AuthRepository>()));
        Get.lazyPut(
          () => VerifyLoginOtpUseCase(Get.find<AuthRepository>()),
        );
        Get.lazyPut(
          () => SendLoginOtpUseCase(Get.find<AuthRepository>()),
        );
        Get.lazyPut(
          () => ForgotPasswordUseCase(Get.find<AuthRepository>()),
        );
        Get.lazyPut(() => LoginUseCase(Get.find<AuthRepository>()));
        Get.lazyPut(
          () => OtpVerificationViewModel(
            verifyOtpUseCase: Get.find<VerifyOtpUseCase>(),
            verifyLoginOtpUseCase: Get.find<VerifyLoginOtpUseCase>(),
            sendLoginOtpUseCase: Get.find<SendLoginOtpUseCase>(),
            forgotPasswordUseCase: Get.find<ForgotPasswordUseCase>(),
            loginUseCase: Get.find<LoginUseCase>(),
          ),
        );
      }),
    ),
    GetPage(name: RoutesName.home_view, page: () => const HomeScreen()),
    GetPage(
      name: RoutesName.dashboard_view,
      page: () => const DashboardScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => DashboardViewModel());

        // Home & Events Feature Dependencies
        Get.lazyPut(() => EventRepositoryImpl());
        Get.lazyPut(() => GetEventsUseCase(Get.find<EventRepositoryImpl>()));
        Get.lazyPut(() => AttendanceApiService());
        Get.lazyPut<AttendanceRepository>(
          () => AttendanceRepositoryImpl(Get.find<AttendanceApiService>()),
        );
        Get.lazyPut(() => HomeViewModel(Get.find<AttendanceRepository>()));

        // Tickets (Visits) Dependencies
        Get.lazyPut(() => VisitPlansApiService());
        Get.lazyPut(() => VisitApiService());
        Get.lazyPut<TicketRepository>(
          () => TicketRepositoryImpl(
            Get.find<VisitPlansApiService>(),
            Get.find<VisitApiService>(),
          ),
        );
        Get.lazyPut(() => GetTicketsUseCase(Get.find<TicketRepository>()));
        Get.lazyPut(() => TicketsViewModel(Get.find<GetTicketsUseCase>()));

        // Add Outlet Dependencies
        Get.lazyPut(() => AddOutletViewModel());

        // Favorites (Menu) Dependencies
        Get.lazyPut(() => FavoritesViewModel());

        // Product Feature Dependencies (Existing)
      }),
    ),
    GetPage(
      name: RoutesName.forgot_password_view,
      page: () => const ForgotPasswordScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => AuthApiService(), fenix: true);
        Get.lazyPut<AuthRepository>(
          () => AuthRepositoryImpl(Get.find<AuthApiService>()),
          fenix: true,
        );
        Get.lazyPut(
          () => SendLoginOtpUseCase(Get.find<AuthRepository>()),
        );
        Get.lazyPut(
          () => ForgotPasswordUseCase(Get.find<AuthRepository>()),
        );
        Get.lazyPut(() => VerifyOtpUseCase(Get.find<AuthRepository>()));
        Get.lazyPut(
          () => UpdatePasswordUseCase(Get.find<AuthRepository>()),
        );
        Get.lazyPut(
          () => ForgotPasswordViewModel(
            forgotPasswordUseCase: Get.find<ForgotPasswordUseCase>(),
            sendLoginOtpUseCase: Get.find<SendLoginOtpUseCase>(),
            verifyOtpUseCase: Get.find<VerifyOtpUseCase>(),
            updatePasswordUseCase: Get.find<UpdatePasswordUseCase>(),
          ),
        );
      }),
    ),
    GetPage(name: RoutesName.team_view, page: () => const TeamScreen()),
    GetPage(name: RoutesName.order_view, page: () => const OrderScreen()),
    GetPage(
      name: RoutesName.create_plan_view,
      page: () => const CreatePlanScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => CreatePlanViewModel());
      }),
    ),
    GetPage(
      name: RoutesName.customer_summary_view,
      page: () => const CustomerSummaryScreen(),
    ),
    GetPage(
      name: RoutesName.customer_profile_view,
      page: () => const CustomerProfileScreen(),
    ),
    GetPage(
      name: RoutesName.visit_details_view,
      page: () => const VisitDetailsScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => VisitDetailsViewModel());
      }),
    ),
    GetPage(
      name: RoutesName.collect_payment_view,
      page: () => const CollectPaymentScreen(),
    ),
    GetPage(
      name: RoutesName.sales_return_view,
      page: () => const SalesReturnScreen(),
    ),
    GetPage(
      name: RoutesName.market_survey_view,
      page: () => const MarketSurveyScreen(),
    ),
    GetPage(
      name: RoutesName.visit_more_menu_view,
      page: () => const VisitMoreMenuScreen(),
    ),
    GetPage(
      name: RoutesName.stock_audit_view,
      page: () => const StockAuditScreen(),
    ),
    GetPage(
      name: RoutesName.call_manager_view,
      page: () => const CallManagerScreen(),
    ),
    GetPage(
      name: RoutesName.competitor_info_view,
      page: () => const CompetitorInfoScreen(),
    ),
    GetPage(
      name: RoutesName.credit_request_view,
      page: () => const CreditRequestScreen(),
    ),
    GetPage(
      name: RoutesName.scheme_claims_view,
      page: () => const SchemeClaimsScreen(),
    ),
    GetPage(
      name: RoutesName.display_photos_view,
      page: () => const DisplayPhotosScreen(),
    ),
    GetPage(
      name: RoutesName.visit_note_view,
      page: () => const VisitNoteScreen(),
    ),
    GetPage(
      name: RoutesName.target_view,
      page: () => const TargetScreen(),
    ),
    GetPage(
      name: RoutesName.next_beat_view,
      page: () => const NextBeatScreen(),
    ),
    GetPage(
      name: RoutesName.sync_queue_view,
      page: () => const SyncQueueScreen(),
    ),
    GetPage(
      name: RoutesName.visit_check_in_view,
      page: () => const VisitCheckInScreen(),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<VisitPlansApiService>()) {
          Get.lazyPut(() => VisitPlansApiService());
        }
        if (!Get.isRegistered<VisitApiService>()) {
          Get.lazyPut(() => VisitApiService());
        }
        if (!Get.isRegistered<TicketRepository>()) {
          Get.lazyPut<TicketRepository>(
            () => TicketRepositoryImpl(
              Get.find<VisitPlansApiService>(),
              Get.find<VisitApiService>(),
            ),
          );
        }
        Get.lazyPut(() => VisitCheckInController());
      }),
    ),
    GetPage(
      name: RoutesName.attendance_camera_view,
      page: () => const AttendanceCameraScreen(),
    ),
    GetPage(
      name: RoutesName.select_customers_view,
      page: () => const SelectCustomersScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => SelectCustomersViewModel());
      }),
    ),
    GetPage(
      name: RoutesName.review_plan_view,
      page: () => const ReviewPlanScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => ReviewPlanViewModel());
      }),
    ),
    GetPage(
      name: RoutesName.attendance_list_view,
      page: () => const AttendanceListScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() {
          final apiService = AttendanceApiService();
          final repository = AttendanceRepositoryImpl(apiService);
          return AttendanceViewModel(repository);
        });
      }),
    ),
    GetPage(
      name: RoutesName.attendance_calendar_view,
      page: () => const AttendanceCalendarScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => AttendanceCalendarViewModel(Get.find<AttendanceRepository>()));
      }),
    ),
    GetPage(
      name: RoutesName.apply_regularization_view,
      page: () => const ApplyRegularizationScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => ApplyRegularizationViewModel(Get.find<AttendanceRepository>()));
      }),
    ),
    GetPage(
      name: RoutesName.regularization_request_status_view,
      page: () => const RegularizationRequestStatusScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => RegularizationRequestStatusViewModel(Get.find<AttendanceRepository>()));
      }),
    ),
    GetPage(
      name: RoutesName.leave_management_view,
      page: () => const LeaveDashboardScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() {
          final apiService = LeaveApiService();
          final repository = LeaveRepositoryImpl(apiService);
          return LeaveDashboardViewModel(repository);
        });
      }),
    ),
    GetPage(
      name: RoutesName.apply_leave_view,
      page: () => const ApplyLeaveScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() {
          final apiService = LeaveApiService();
          final repository = LeaveRepositoryImpl(apiService);
          return ApplyLeaveViewModel(repository);
        });
      }),
    ),
    GetPage(
      name: RoutesName.leave_request_details_view,
      page: () => const LeaveRequestDetailsScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() {
          final apiService = LeaveApiService();
          final repository = LeaveRepositoryImpl(apiService);
          return LeaveRequestDetailsViewModel(repository);
        });
      }),
    ),
    GetPage(
      name: RoutesName.daily_visit_plans_view,
      page: () => const DailyVisitPlansScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => VisitPlansViewModel());
      }),
    ),
    GetPage(
      name: RoutesName.monthly_journey_plan_view,
      page: () => const CreatePlanScreen(title: 'Monthly Journey Plan'),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => CreatePlanViewModel());
      }),
    ),
    GetPage(
      name: RoutesName.event_planner_view,
      page: () => const EventPlannerScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => EventPlannerViewModel());
      }),
    ),
    GetPage(
      name: RoutesName.create_event_view,
      page: () => const CreateEventScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => CreateEventViewModel());
      }),
    ),
    GetPage(
      name: RoutesName.meeting_activities_view,
      page: () => const MeetingActivityListScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => MeetingActivityViewModel());
      }),
    ),
    GetPage(
      name: RoutesName.create_meeting_activity_view,
      page: () => const CreateMeetingActivityScreen(),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<MeetingActivityViewModel>()) {
          Get.lazyPut(() => MeetingActivityViewModel());
        }
      }),
    ),
    GetPage(
      name: RoutesName.product_catalogue_view,
      page: () => const ProductCatalogueScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => ProductCatalogueViewModel());
      }),
    ),
    GetPage(
      name: RoutesName.my_performance_view,
      page: () => const MyPerformanceScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => MyPerformanceViewModel());
      }),
    ),
    GetPage(
      name: RoutesName.expense_claim_view,
      page: () => const ExpenseClaimScreen(),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<ExpenseApiService>()) {
          Get.lazyPut(() => ExpenseApiService());
        }
        if (!Get.isRegistered<ExpenseRepository>()) {
          Get.lazyPut<ExpenseRepository>(
              () => ExpenseRepositoryImpl(Get.find<ExpenseApiService>()));
        }
        Get.lazyPut(() => ExpenseClaimViewModel());
      }),
    ),
    GetPage(
      name: RoutesName.help_support_view,
      page: () => const HelpSupportScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => HelpSupportViewModel());
      }),
    ),
    GetPage(
      name: RoutesName.profile_view,
      page: () => const ProfileScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => ProfileViewModel());
      }),
    ),
    GetPage(
      name: RoutesName.take_primary_order_view,
      page: () => const TakePrimaryOrderScreen(),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<PrimaryOrderApiService>()) {
          Get.lazyPut(() => PrimaryOrderApiService());
        }
        if (!Get.isRegistered<PrimaryOrderRepository>()) {
          Get.lazyPut<PrimaryOrderRepository>(
              () => PrimaryOrderRepositoryImpl(Get.find<PrimaryOrderApiService>()));
        }
        Get.lazyPut(() => PrimaryOrderController());
      }),
    ),
    GetPage(
      name: RoutesName.primary_order_list_view,
      page: () => const PrimaryOrderListScreen(),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<PrimaryOrderApiService>()) {
          Get.lazyPut(() => PrimaryOrderApiService());
        }
        if (!Get.isRegistered<PrimaryOrderRepository>()) {
          Get.lazyPut<PrimaryOrderRepository>(
              () => PrimaryOrderRepositoryImpl(Get.find<PrimaryOrderApiService>()));
        }
        Get.lazyPut(() => PrimaryOrderListController());
      }),
    ),
    GetPage(
      name: RoutesName.primary_order_detail_view,
      page: () => const PrimaryOrderDetailScreen(),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<PrimaryOrderApiService>()) {
          Get.lazyPut(() => PrimaryOrderApiService());
        }
        if (!Get.isRegistered<PrimaryOrderRepository>()) {
          Get.lazyPut<PrimaryOrderRepository>(
              () => PrimaryOrderRepositoryImpl(Get.find<PrimaryOrderApiService>()));
        }
        Get.lazyPut(() => PrimaryOrderDetailController());
      }),
    ),
    GetPage(
      name: RoutesName.mechanic_coupon_scanner_view,
      page: () => const MechanicCouponScannerScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => MechanicCouponScannerViewModel());
      }),
    ),
    GetPage(
      name: RoutesName.reset_password_view,
      page: () => const ResetPasswordScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => AuthApiService(), fenix: true);
        Get.lazyPut<AuthRepository>(
          () => AuthRepositoryImpl(Get.find<AuthApiService>()),
          fenix: true,
        );
        Get.lazyPut(
          () => UpdatePasswordUseCase(Get.find<AuthRepository>()),
        );
        Get.lazyPut(
          () => ResetPasswordViewModel(
            updatePasswordUseCase: Get.find<UpdatePasswordUseCase>(),
          ),
        );
      }),
    ),
    GetPage(
      name: RoutesName.reports_view,
      page: () => const ReportsScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() {
          final apiService = ReportsApiService();
          final repository = ReportsRepositoryImpl(apiService);
          return ReportsViewModel(repository);
        });
      }),
    ),
  ];
}
