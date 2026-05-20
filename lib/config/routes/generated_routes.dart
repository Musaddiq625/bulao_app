import 'package:bulao_app/config/routes/route_constants.dart';
import 'package:bulao_app/models/booking_model.dart';
import 'package:bulao_app/view/used_dashboard/chat/chat_view.dart';
import 'package:bulao_app/view/used_dashboard/my_bookings/my_bookings_view.dart';
import 'package:bulao_app/view/used_dashboard/profile/profile_view.dart';
import 'package:bulao_app/view/splash/splash_view.dart';
import 'package:bulao_app/view/used_dashboard/home/home_view.dart';
import 'package:bulao_app/view/used_dashboard/disputes/dispute_view.dart';
import 'package:bulao_app/view/used_dashboard/booking_detail/booking_detail_view.dart';
import 'package:bulao_app/view/role_selection/role_selection_view.dart';
import 'package:bulao_app/view/provider_dashboard/provider_dashboard_view.dart';
import 'package:bulao_app/view/provider_dashboard/provider_booking_detail_view.dart';
import 'package:bulao_app/view/provider_dashboard/provider_active_service_view.dart';
import 'package:bulao_app/view/provider_dashboard/provider_dispute_response_view.dart';
import 'package:bulao_app/view/provider_dashboard/provider_availability_view.dart';
import 'package:bulao_app/view/provider_dashboard/profile/provider_profile_view.dart';
import 'package:bulao_app/view/provider_dashboard/profile/provider_settings_view.dart';
import 'package:bulao_app/view/admin_dashboard/admin_dashboard_view.dart';
import 'package:bulao_app/view/admin_dashboard/admin_dispute_management_view.dart';
import 'package:bulao_app/view/admin_dashboard/admin_provider_monitoring_view.dart';
import 'package:bulao_app/view/admin_dashboard/admin_booking_oversight_view.dart';
import 'package:bulao_app/view/admin_dashboard/admin_booking_detail_view.dart';
import 'package:flutter/material.dart';

Route<dynamic> onGenerateRoute(RouteSettings settings) {
  MaterialPageRoute<dynamic> materialRoute(Widget widget) {
    return MaterialPageRoute(builder: (context) => widget, settings: settings);
  }

  switch (settings.name) {
    case RouteConstants.splash:
      return materialRoute(const SplashView());
    case RouteConstants.roleSelection:
      return materialRoute(const RoleSelectionView());
    case RouteConstants.home:
      return materialRoute(const HomeView());
    case RouteConstants.chat:
      return materialRoute(const ChatView());
    case RouteConstants.profile:
      return materialRoute(const ProfileView());
    case RouteConstants.bookings:
      return materialRoute(const BookingsView());
    case RouteConstants.bookingDetail:
      final booking = settings.arguments as BookingModel;
      return materialRoute(BookingDetailView(booking: booking));
    case RouteConstants.disputes:
      return materialRoute(const DisputeView());
    case RouteConstants.providerDashboard:
      return materialRoute(const ProviderDashboardView());
    case RouteConstants.providerBookingDetail:
      return materialRoute(const ProviderBookingDetailView());
    case RouteConstants.providerActiveService:
      return materialRoute(const ProviderActiveServiceView());
    case RouteConstants.providerDisputeResponse:
      return materialRoute(const ProviderDisputeResponseView());
    case RouteConstants.providerAvailability:
      return materialRoute(const ProviderAvailabilityView());
    case RouteConstants.providerProfile:
      return materialRoute(const ProviderProfileView());
    case RouteConstants.providerSettings:
      return materialRoute(const ProviderSettingsView());
    case RouteConstants.adminDashboard:
      return materialRoute(const AdminDashboardView());
    case RouteConstants.adminDisputeManagement:
      return materialRoute(const AdminDisputeManagementView());
    case RouteConstants.adminProviderMonitoring:
      return materialRoute(const AdminProviderMonitoringView());
    case RouteConstants.adminBookingOversight:
      return materialRoute(const AdminBookingOversightView());
    case RouteConstants.adminBookingDetail:
      final booking = settings.arguments as BookingModel;
      return materialRoute(AdminBookingDetailView(booking: booking));
    default:
      return materialRoute(
        const Scaffold(body: Center(child: Text('Unknown Route'))),
      );
  }
}
