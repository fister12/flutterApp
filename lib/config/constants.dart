class AppConstants {
  AppConstants._();

  // API
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api.example.com/v1',
  );

  // Timeouts
  static const int connectionTimeout = 30000; // 30 seconds
  static const int receiveTimeout = 30000;

  // Pagination
  static const int defaultPageSize = 20;

  // Storage keys
  static const String tokenKey = 'auth_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userKey = 'current_user';
  static const String themeKey = 'app_theme';
  static const String onboardingKey = 'onboarding_complete';

  // Manufacturing stages
  static const int stageCutting = 1;
  static const int stageClosing = 2;
  static const int stageInspection = 3;
  static const int stageDispatch = 4;

  static const Map<int, String> stageNames = {
    stageCutting: 'Cutting',
    stageClosing: 'Closing',
    stageInspection: 'Final Inspection',
    stageDispatch: 'Dispatch',
  };
}
