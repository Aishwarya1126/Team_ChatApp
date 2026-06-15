import 'package:flutter/material.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/chat_rooms/presentation/pages/chat_rooms_page.dart';
import '../../features/chat/presentation/pages/chat_page.dart';
import '../../features/chat_rooms/domain/entities/chat_room_entity.dart';

class AppRouter {
  static const String login = '/';
  static const String chatRooms = '/chat-rooms';
  static const String chat = '/chat';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case login:
        return MaterialPageRoute(builder: (_) => const LoginPage());

      case chatRooms:
        return MaterialPageRoute(
          builder: (_) => const ChatRoomsPage(),
        );

      case chat:
        final room = settings.arguments as ChatRoomEntity;
        return MaterialPageRoute(
          builder: (_) => ChatPage(room: room),
        );

      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('No route defined for ${settings.name}'),
            ),
          ),
        );
    }
  }
}
