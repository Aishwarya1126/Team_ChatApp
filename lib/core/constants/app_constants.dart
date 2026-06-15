class AppConstants {
  static const String appName = 'TeamChat';

  static const String baseUrl = 'https://jsonplaceholder.typicode.com';
  static const String wsUrl = 'wss://echo.websocket.events';

  static const String authTokenKey = 'auth_token';
  static const String userKey = 'current_user';
  static const String themeModeKey = 'theme_mode';
  static const String cachedMessagesPrefix = 'messages_';

  static const int typingIndicatorTimeout = 2000;
  static const int wsReconnectDelay = 3000;
  static const int messagePageSize = 20;
}
