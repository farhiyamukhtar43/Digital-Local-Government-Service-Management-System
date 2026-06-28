import 'package:flutter/material.dart';

import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';

import '../screens/dashboard/dashboard_screen.dart';
import '../screens/request/new_request_screen.dart';
import '../screens/request/request_tracking_screen.dart';
import '../screens/complaint/complaint_screen.dart';
import '../screens/notification/notification_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/admin/admin_panel_screen.dart';

class AppRoutes {
  static const String login = "/";
  static const String register = "/register";

  static const String dashboard = "/dashboard";
  static const String request = "/request";
  static const String tracking = "/tracking";
  static const String complaint = "/complaint";
  static const String notification = "/notification";
  static const String profile = "/profile";

  static const String admin = "/admin";
  static const String adminPanel = "/adminPanel";

  static Map<String, WidgetBuilder> routes = {
    login: (_) => const LoginScreen(),
    register: (_) => const RegisterScreen(),

    dashboard: (_) => const DashboardScreen(),
    request: (_) => const NewRequestScreen(),
    tracking: (_) => const RequestTrackingScreen(),
    complaint: (_) => const ComplaintScreen(),
    notification: (_) => const NotificationScreen(),
    profile: (_) => const ProfileScreen(),

    admin: (_) => const AdminPanelScreen(),
    adminPanel: (_) => const AdminPanelScreen(),
  };
  
}