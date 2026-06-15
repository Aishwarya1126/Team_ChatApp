import 'package:flutter/material.dart';

class AppTheme {
  static const Color _primaryColor = Color(0xFF6C63FF);
  static const Color _secondaryColor = Color(0xFF03DAC6);
  static const Color _sentBubbleColor = Color(0xFF6C63FF);
  static const Color _receivedBubbleColorLight = Color(0xFFEEEEEE);
  static const Color _receivedBubbleColorDark = Color(0xFF2A2A3E);

  static ThemeData get lightTheme => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _primaryColor,
          brightness: Brightness.light,
          secondary: _secondaryColor,
        ),
        appBarTheme: const AppBarTheme(
          elevation: 0,
          centerTitle: true,
          backgroundColor: _primaryColor,
          foregroundColor: Colors.white,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.grey.shade100,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: _primaryColor, width: 1.5),
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: _primaryColor,
            foregroundColor: Colors.white,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            padding:
                const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
            textStyle: const TextStyle(
                fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
        cardTheme: CardTheme(
          elevation: 2,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        extensions: const [
          ChatThemeExtension(
            sentBubbleColor: _sentBubbleColor,
            receivedBubbleColor: _receivedBubbleColorLight,
            sentTextColor: Colors.white,
            receivedTextColor: Colors.black87,
          ),
        ],
      );

  static ThemeData get darkTheme => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _primaryColor,
          brightness: Brightness.dark,
          secondary: _secondaryColor,
        ),
        appBarTheme: const AppBarTheme(
          elevation: 0,
          centerTitle: true,
          backgroundColor: Color(0xFF1A1A2E),
          foregroundColor: Colors.white,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF2A2A3E),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: _primaryColor, width: 1.5),
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: _primaryColor,
            foregroundColor: Colors.white,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            padding:
                const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
            textStyle: const TextStyle(
                fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
        cardTheme: CardTheme(
          elevation: 2,
          color: const Color(0xFF2A2A3E),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        scaffoldBackgroundColor: const Color(0xFF16213E),
        extensions: const [
          ChatThemeExtension(
            sentBubbleColor: _sentBubbleColor,
            receivedBubbleColor: _receivedBubbleColorDark,
            sentTextColor: Colors.white,
            receivedTextColor: Colors.white,
          ),
        ],
      );
}

@immutable
class ChatThemeExtension extends ThemeExtension<ChatThemeExtension> {
  final Color sentBubbleColor;
  final Color receivedBubbleColor;
  final Color sentTextColor;
  final Color receivedTextColor;

  const ChatThemeExtension({
    required this.sentBubbleColor,
    required this.receivedBubbleColor,
    required this.sentTextColor,
    required this.receivedTextColor,
  });

  @override
  ChatThemeExtension copyWith({
    Color? sentBubbleColor,
    Color? receivedBubbleColor,
    Color? sentTextColor,
    Color? receivedTextColor,
  }) {
    return ChatThemeExtension(
      sentBubbleColor: sentBubbleColor ?? this.sentBubbleColor,
      receivedBubbleColor: receivedBubbleColor ?? this.receivedBubbleColor,
      sentTextColor: sentTextColor ?? this.sentTextColor,
      receivedTextColor: receivedTextColor ?? this.receivedTextColor,
    );
  }

  @override
  ChatThemeExtension lerp(ChatThemeExtension? other, double t) {
    if (other is! ChatThemeExtension) return this;
    return ChatThemeExtension(
      sentBubbleColor: Color.lerp(sentBubbleColor, other.sentBubbleColor, t)!,
      receivedBubbleColor:
          Color.lerp(receivedBubbleColor, other.receivedBubbleColor, t)!,
      sentTextColor: Color.lerp(sentTextColor, other.sentTextColor, t)!,
      receivedTextColor:
          Color.lerp(receivedTextColor, other.receivedTextColor, t)!,
    );
  }
}
