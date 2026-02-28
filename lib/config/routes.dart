import 'package:flutter/material.dart';
import '../features/auth/presentation/screens/splash_screen.dart';
import '../features/auth/presentation/screens/onboarding_screen.dart';
import '../features/auth/presentation/screens/login_screen.dart';
import '../features/auth/presentation/screens/signup_screen.dart';
import '../features/auth/presentation/screens/forgot_password_screen.dart';
import '../features/auth/presentation/screens/role_selection_screen.dart';
import '../features/customer/presentation/screens/customer_main_screen.dart';
import '../features/customer/presentation/screens/place_order_screen.dart';
import '../features/customer/presentation/screens/order_details_screen.dart';
import '../features/customer/presentation/screens/order_history_screen.dart';
import '../features/customer/presentation/screens/profile_screen.dart';
import '../features/customer/presentation/screens/settings_screen.dart';
import '../features/manufacturer/presentation/screens/manufacturer_main_screen.dart';
import '../features/manufacturer/presentation/screens/order_processing_screen.dart';
import '../features/manufacturer/presentation/screens/manufacturer_profile_screen.dart';
import '../features/admin/presentation/screens/admin_main_screen.dart';
import '../features/admin/presentation/screens/user_management_screen.dart';
import '../features/admin/presentation/screens/all_orders_screen.dart';
import '../features/admin/presentation/screens/reports_screen.dart';
import '../features/notifications/presentation/screens/notifications_screen.dart';
import '../features/chat/presentation/screens/chat_screen.dart';
import '../features/chat/presentation/screens/chat_list_screen.dart';

class AppRoutes {
  AppRoutes._();

  // Auth
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String forgotPassword = '/forgot-password';
  static const String roleSelection = '/role-selection';

  // Customer
  static const String customerMain = '/customer';
  static const String placeOrder = '/customer/place-order';
  static const String orderDetails = '/customer/order-details';
  static const String orderHistory = '/customer/order-history';
  static const String customerProfile = '/customer/profile';
  static const String customerSettings = '/customer/settings';

  // Manufacturer
  static const String manufacturerMain = '/manufacturer';
  static const String orderProcessing = '/manufacturer/order-processing';
  static const String manufacturerProfile = '/manufacturer/profile';

  // Admin
  static const String adminMain = '/admin';
  static const String userManagement = '/admin/user-management';
  static const String allOrders = '/admin/all-orders';
  static const String reports = '/admin/reports';

  // Shared
  static const String notifications = '/notifications';
  static const String chatList = '/chat';
  static const String chat = '/chat/conversation';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      // Auth
      case splash:
        return _buildRoute(const SplashScreen(), settings);
      case onboarding:
        return _buildRoute(const OnboardingScreen(), settings);
      case login:
        return _buildRoute(const LoginScreen(), settings);
      case signup:
        return _buildRoute(const SignupScreen(), settings);
      case forgotPassword:
        return _buildRoute(const ForgotPasswordScreen(), settings);
      case roleSelection:
        return _buildRoute(const RoleSelectionScreen(), settings);

      // Customer
      case customerMain:
        return _buildRoute(const CustomerMainScreen(), settings);
      case placeOrder:
        return _buildRoute(const PlaceOrderScreen(), settings);
      case orderDetails:
        final orderId = settings.arguments as String;
        return _buildRoute(OrderDetailsScreen(orderId: orderId), settings);
      case orderHistory:
        return _buildRoute(const OrderHistoryScreen(), settings);
      case customerProfile:
        return _buildRoute(const ProfileScreen(), settings);
      case customerSettings:
        return _buildRoute(const SettingsScreen(), settings);

      // Manufacturer
      case manufacturerMain:
        return _buildRoute(const ManufacturerMainScreen(), settings);
      case orderProcessing:
        final orderId = settings.arguments as String;
        return _buildRoute(OrderProcessingScreen(orderId: orderId), settings);
      case manufacturerProfile:
        return _buildRoute(const ManufacturerProfileScreen(), settings);

      // Admin
      case adminMain:
        return _buildRoute(const AdminMainScreen(), settings);
      case userManagement:
        return _buildRoute(const UserManagementScreen(), settings);
      case allOrders:
        return _buildRoute(const AllOrdersScreen(), settings);
      case reports:
        return _buildRoute(const ReportsScreen(), settings);

      // Shared
      case notifications:
        return _buildRoute(const NotificationsScreen(), settings);
      case chatList:
        return _buildRoute(const ChatListScreen(), settings);
      case chat:
        final args = settings.arguments as Map<String, String>;
        return _buildRoute(
          ChatScreen(
            receiverId: args['receiverId']!,
            receiverName: args['receiverName']!,
            orderId: args['orderId'],
          ),
          settings,
        );

      default:
        return _buildRoute(
          Scaffold(
            body: Center(child: Text('No route defined for ${settings.name}')),
          ),
          settings,
        );
    }
  }

  static MaterialPageRoute _buildRoute(Widget page, RouteSettings settings) {
    return MaterialPageRoute(builder: (_) => page, settings: settings);
  }
}
