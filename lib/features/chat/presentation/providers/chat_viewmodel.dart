import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/message_entity.dart';
import '../../domain/repositories/chat_repository.dart';
import '../../../../core/constants/app_constants.dart';
import '../../data/datasources/chat_local_datasource.dart';
import '../../data/datasources/chat_remote_datasource.dart';
import '../../data/datasources/websocket_service.dart';
import '../../data/repositories/chat_repository_impl.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../chat_rooms/domain/entities/chat_room_entity.dart';
import '../../../chat_rooms/presentation/providers/chat_rooms_viewmodel.dart';

const _uuid = Uuid();

class ChatState extends Equatable {
  final List<MessageEntity> messages;
  final bool isLoading;
  final String? errorMessage;
  final bool isConnected;
  final Set<String> typingUserIds;
  final bool isSending;

  const ChatState({
    this.messages = const [],
    this.isLoading = false,
    this.errorMessage,
    this.isConnected = false,
    this.typingUserIds = const {},
    this.isSending = false,
  });

  ChatState copyWith({
    List<MessageEntity>? messages,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    bool? isConnected,
    Set<String>? typingUserIds,
    bool? isSending,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      isConnected: isConnected ?? this.isConnected,
      typingUserIds: typingUserIds ?? this.typingUserIds,
      isSending: isSending ?? this.isSending,
    );
  }

  @override
  List<Object?> get props =>
      [messages, isLoading, errorMessage, isConnected, typingUserIds, isSending];
}

class ChatViewModel extends StateNotifier<ChatState> {
  final ChatRepository _repository;
  final WebSocketService _wsService;
  final UserEntity _currentUser;
  final ChatRoomEntity _room;
  final Ref _ref;

  StreamSubscription? _wsSubscription;
  Timer? _typingTimer;

  ChatViewModel({
    required ChatRepository repository,
    required WebSocketService wsService,
    required UserEntity currentUser,
    required ChatRoomEntity room,
    required Ref ref,
  })  : _repository = repository,
        _wsService = wsService,
        _currentUser = currentUser,
        _room = room,
        _ref = ref,
        super(const ChatState()) {
    _init();
  }

  Future<void> _init() async {
    await _loadHistory();
    await _connectWebSocket();
  }

  Future<void> _loadHistory() async {
    state = state.copyWith(isLoading: true, clearError: true);

    // Show cached messages immediately so the user sees them right away
    try {
      final cached = await _repository.getCachedMessages(_room.id);
      if (cached.isNotEmpty) {
        state = state.copyWith(messages: cached);
      }
    } catch (_) {}

    // Then fetch remote (which merges with cache) and update
    try {
      final messages = await _repository.getMessageHistory(_room.id);
      state = state.copyWith(messages: messages, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: state.messages.isEmpty
            ? 'Failed to load messages.'
            : null,
      );
    }
  }

  Future<void> _connectWebSocket() async {
    await _wsService.connect(_room.id);
    state = state.copyWith(
        isConnected: _wsService.status == WebSocketStatus.connected);

    _wsSubscription = _wsService.events?.listen((event) {
      switch (event.type) {
        case 'message':
          _handleIncomingMessage(event.data);
          break;
        case 'typing':
          _handleTypingEvent(event.data);
          break;
        case 'status':
          _handleStatusEvent(event.data);
          break;
      }
    });
  }

  void _handleIncomingMessage(Map<String, dynamic> data) {
    final senderId = data['senderId']?.toString() ?? '';
    if (senderId == _currentUser.id) return;

    final message = MessageEntity(
      id: data['id']?.toString() ?? _uuid.v4(),
      roomId: _room.id,
      senderId: senderId,
      senderName: data['senderName']?.toString() ?? 'Unknown',
      senderAvatar: data['senderAvatar']?.toString() ??
          'https://ui-avatars.com/api/?name=U&background=6C63FF&color=fff',
      content: data['content']?.toString() ?? '',
      timestamp: DateTime.now(),
      status: MessageStatus.delivered,
      isMe: false,
    );
    state = state.copyWith(messages: [...state.messages, message]);
    _ref.read(chatRoomsViewModelProvider.notifier)
        .updateRoomLastMessage(_room.id, message.content);
  }

  void _handleTypingEvent(Map<String, dynamic> data) {
    final userId = data['userId']?.toString() ?? '';
    if (userId == _currentUser.id) return;

    final updated = Set<String>.from(state.typingUserIds)..add(userId);
    state = state.copyWith(typingUserIds: updated);

    Future.delayed(
      const Duration(milliseconds: AppConstants.typingIndicatorTimeout),
      () {
        if (mounted) {
          final cleared = Set<String>.from(state.typingUserIds)..remove(userId);
          state = state.copyWith(typingUserIds: cleared);
        }
      },
    );
  }

  void _handleStatusEvent(Map<String, dynamic> data) {
    final msgId = data['messageId']?.toString() ?? '';
    final newStatus = data['status']?.toString() ?? 'sent';
    final updated = state.messages.map((m) {
      if (m.id == msgId) {
        return m.copyWith(status: _parseStatus(newStatus));
      }
      return m;
    }).toList();
    state = state.copyWith(messages: updated);
  }

  Future<void> sendMessage(String content) async {
    if (content.trim().isEmpty) return;

    final tempId = _uuid.v4();
    final message = MessageEntity(
      id: tempId,
      roomId: _room.id,
      senderId: _currentUser.id,
      senderName: _currentUser.username,
      senderAvatar: _currentUser.avatarUrl,
      content: content.trim(),
      timestamp: DateTime.now(),
      status: MessageStatus.sending,
      isMe: true,
    );

    state = state.copyWith(
      messages: [...state.messages, message],
      isSending: true,
    );

    try {
      _wsService.sendMessage({
        'type': 'message',
        'id': tempId,
        'roomId': _room.id,
        'senderId': _currentUser.id,
        'senderName': _currentUser.username,
        'senderAvatar': _currentUser.avatarUrl,
        'content': content.trim(),
        'timestamp': DateTime.now().toIso8601String(),
      });

      await Future.delayed(const Duration(milliseconds: 400));

      final sentMessage = message.copyWith(status: MessageStatus.sent);
      await _repository.sendMessage(sentMessage);

      final updated = state.messages.map((m) {
        if (m.id == tempId) return sentMessage;
        return m;
      }).toList();

      state = state.copyWith(messages: updated, isSending: false);

      _ref.read(chatRoomsViewModelProvider.notifier)
          .updateRoomLastMessage(_room.id, content.trim());

      await Future.delayed(const Duration(milliseconds: 800));
      if (mounted) {
        final delivered = state.messages.map((m) {
          if (m.id == tempId) return m.copyWith(status: MessageStatus.delivered);
          return m;
        }).toList();
        state = state.copyWith(messages: delivered);
      }

      simulateIncomingMessage();
    } catch (e) {
      final failed = state.messages.map((m) {
        if (m.id == tempId) return m.copyWith(status: MessageStatus.failed);
        return m;
      }).toList();
      state = state.copyWith(messages: failed, isSending: false,
          errorMessage: 'Failed to send message.');
    }
  }

  void onTyping() {
    _wsService.sendTyping(_currentUser.id, _room.id);
    _typingTimer?.cancel();
    _typingTimer = Timer(
      const Duration(milliseconds: AppConstants.typingIndicatorTimeout),
      () {},
    );
  }

  void simulateIncomingMessage() {
    final botNames = ['Aishwarya', 'Rakshitha', 'Supriya'];
    final botMessages = [
      'Sounds good, let me take a look.',
      'Got it! Will get back to you shortly.',
      'Absolutely, I agree.',
      'Can we schedule a quick call?',
      'Thanks for the update!',
      'On it. Will keep you posted.',
      'Sure, noted.',
      'Let me check and confirm.',
    ];
    final nameIndex = DateTime.now().millisecond % botNames.length;
    final msgIndex = DateTime.now().second % botMessages.length;
    final senderId = (nameIndex + 2).toString();

    final typingId = 'bot_$senderId';
    final withTyping =
        Set<String>.from(state.typingUserIds)..add(typingId);
    state = state.copyWith(typingUserIds: withTyping);

    Future.delayed(const Duration(milliseconds: 1500), () async {
      if (!mounted) return;
      final clearedTyping =
          Set<String>.from(state.typingUserIds)..remove(typingId);

      final incoming = MessageEntity(
        id: _uuid.v4(),
        roomId: _room.id,
        senderId: senderId,
        senderName: botNames[nameIndex],
        senderAvatar:
            'https://ui-avatars.com/api/?name=${botNames[nameIndex]}&background=6C63FF&color=fff',
        content: botMessages[msgIndex],
        timestamp: DateTime.now(),
        status: MessageStatus.delivered,
        isMe: false,
      );
      state = state.copyWith(
        messages: [...state.messages, incoming],
        typingUserIds: clearedTyping,
      );
      await _repository.sendMessage(incoming);
    });
  }

  MessageStatus _parseStatus(String s) {
    switch (s) {
      case 'delivered':
        return MessageStatus.delivered;
      case 'read':
        return MessageStatus.read;
      case 'failed':
        return MessageStatus.failed;
      default:
        return MessageStatus.sent;
    }
  }

  @override
  void dispose() {
    _wsSubscription?.cancel();
    _typingTimer?.cancel();
    _wsService.dispose();
    super.dispose();
  }
}

// ──────────────────────── Providers ────────────────────────

final webSocketServiceProvider = Provider<WebSocketService>((ref) {
  final service = WebSocketService();
  ref.onDispose(service.dispose);
  return service;
});

final chatRemoteDataSourceProvider = Provider<ChatRemoteDataSource>((ref) {
  return ChatRemoteDataSourceImpl();
});

final chatLocalDataSourceProvider = Provider<ChatLocalDataSource>((ref) {
  return const ChatLocalDataSourceImpl();
});

final chatRepositoryProvider =
    Provider.family<ChatRepository, String>((ref, userId) {
  return ChatRepositoryImpl(
    ref.watch(chatRemoteDataSourceProvider),
    ref.watch(chatLocalDataSourceProvider),
    userId,
  );
});

final chatViewModelProvider = StateNotifierProvider.family
    .autoDispose<ChatViewModel, ChatState, ChatRoomEntity>(
  (ref, room) {
    final user = ref.watch(currentUserProvider);
    if (user == null) throw StateError('User not authenticated');

    return ChatViewModel(
      repository: ref.watch(chatRepositoryProvider(user.id)),
      wsService: ref.watch(webSocketServiceProvider),
      currentUser: user,
      room: room,
      ref: ref,
    );
  },
);
