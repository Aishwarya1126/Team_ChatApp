import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/message_entity.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../chat_rooms/domain/entities/chat_room_entity.dart';
import '../providers/chat_viewmodel.dart';
import '../../../auth/presentation/providers/auth_providers.dart';

class ChatPage extends ConsumerStatefulWidget {
  final ChatRoomEntity room;

  const ChatPage({super.key, required this.room});

  @override
  ConsumerState<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends ConsumerState<ChatPage> {
  final _textCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  bool _isTyping = false;

  @override
  void dispose() {
    _textCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _scrollToBottom({bool animated = true}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        if (animated) {
          _scrollCtrl.animateTo(
            _scrollCtrl.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        } else {
          _scrollCtrl.jumpTo(_scrollCtrl.position.maxScrollExtent);
        }
      }
    });
  }

  Future<void> _sendMessage() async {
    final content = _textCtrl.text.trim();
    if (content.isEmpty) return;
    _textCtrl.clear();
    setState(() => _isTyping = false);
    await ref
        .read(chatViewModelProvider(widget.room).notifier)
        .sendMessage(content);
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    final chatState = ref.watch(chatViewModelProvider(widget.room));
    final user = ref.watch(currentUserProvider);
    final theme = Theme.of(context);
    final chatTheme = theme.extension<ChatThemeExtension>();

    ref.listen(chatViewModelProvider(widget.room), (prev, next) {
      if (next.messages.length != (prev?.messages.length ?? 0)) {
        _scrollToBottom();
      }
    });

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Text(widget.room.iconEmoji,
                    style: const TextStyle(fontSize: 18)),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.room.name,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  Row(
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: chatState.isConnected
                              ? Colors.greenAccent
                              : Colors.orange,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        chatState.isConnected ? 'Connected' : 'Connecting...',
                        style: TextStyle(
                          fontSize: 11,
                          color: chatState.isConnected
                              ? Colors.greenAccent
                              : Colors.orange,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${widget.room.onlineUserIds.length} online',
                        style: const TextStyle(
                            fontSize: 11, color: Colors.white70),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline_rounded),
            onPressed: () => _showRoomInfo(context),
          ),
        ],
      ),
      body: Column(
        children: [
          if (chatState.errorMessage != null)
            _ErrorBanner(message: chatState.errorMessage!),
          Expanded(
            child: chatState.isLoading
                ? const Center(child: CircularProgressIndicator())
                : chatState.messages.isEmpty
                    ? _EmptyChat(roomName: widget.room.name)
                    : _MessageList(
                        messages: chatState.messages,
                        scrollController: _scrollCtrl,
                        chatTheme: chatTheme,
                        currentUserId: user?.id ?? '',
                      ),
          ),
          if (chatState.typingUserIds.isNotEmpty)
            _TypingIndicator(userIds: chatState.typingUserIds),
          _MessageInputBar(
            controller: _textCtrl,
            isTyping: _isTyping,
            isSending: chatState.isSending,
            onChanged: (v) {
              setState(() => _isTyping = v.isNotEmpty);
              if (v.isNotEmpty) {
                ref
                    .read(chatViewModelProvider(widget.room).notifier)
                    .onTyping();
              }
            },
            onSend: _sendMessage,
          ),
        ],
      ),
    );
  }

  void _showRoomInfo(BuildContext context) {
    final theme = Theme.of(context);
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Text(widget.room.iconEmoji,
                  style: const TextStyle(fontSize: 48)),
            ),
            const SizedBox(height: 12),
            Center(
              child: Text(widget.room.name,
                  style: theme.textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(widget.room.description,
                  style: theme.textTheme.bodyMedium, textAlign: TextAlign.center),
            ),
            const SizedBox(height: 20),
            _InfoRow(
                icon: Icons.people_outline,
                label: '${widget.room.memberCount} members'),
            _InfoRow(
                icon: Icons.circle,
                label: '${widget.room.onlineUserIds.length} online',
                color: Colors.green),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;

  const _InfoRow({required this.icon, required this.label, this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color ?? Theme.of(context).colorScheme.primary),
          const SizedBox(width: 10),
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _MessageList extends StatelessWidget {
  final List<MessageEntity> messages;
  final ScrollController scrollController;
  final ChatThemeExtension? chatTheme;
  final String currentUserId;

  const _MessageList({
    required this.messages,
    required this.scrollController,
    required this.chatTheme,
    required this.currentUserId,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      controller: scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final msg = messages[index];
        final showAvatar = !msg.isMe &&
            (index == messages.length - 1 ||
                messages[index + 1].senderId != msg.senderId);
        final showName = !msg.isMe &&
            (index == 0 || messages[index - 1].senderId != msg.senderId);

        return _MessageBubble(
          message: msg,
          showAvatar: showAvatar,
          showSenderName: showName,
          chatTheme: chatTheme,
        );
      },
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final MessageEntity message;
  final bool showAvatar;
  final bool showSenderName;
  final ChatThemeExtension? chatTheme;

  const _MessageBubble({
    required this.message,
    required this.showAvatar,
    required this.showSenderName,
    required this.chatTheme,
  });

  @override
  Widget build(BuildContext context) {
    final isMe = message.isMe;
    final bubbleColor = isMe
        ? (chatTheme?.sentBubbleColor ?? const Color(0xFF6C63FF))
        : (chatTheme?.receivedBubbleColor ?? const Color(0xFFEEEEEE));
    final textColor = isMe
        ? (chatTheme?.sentTextColor ?? Colors.white)
        : (chatTheme?.receivedTextColor ?? Colors.black87);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment:
            isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!isMe) ...[
            showAvatar
                ? CircleAvatar(
                    radius: 16,
                    foregroundImage: NetworkImage(message.senderAvatar),
                    backgroundColor: const Color(0xFF6C63FF),
                    child: Text(
                      message.senderName.isNotEmpty
                          ? message.senderName[0].toUpperCase()
                          : '?',
                      style: const TextStyle(
                          color: Colors.white, fontSize: 12),
                    ),
                  )
                : const SizedBox(width: 32),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment:
                  isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                if (showSenderName && !isMe)
                  Padding(
                    padding: const EdgeInsets.only(left: 4, bottom: 2),
                    child: Text(
                      message.senderName,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context)
                            .colorScheme
                            .primary
                            .withOpacity(0.9),
                      ),
                    ),
                  ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: bubbleColor,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(18),
                      topRight: const Radius.circular(18),
                      bottomLeft: Radius.circular(isMe ? 18 : 4),
                      bottomRight: Radius.circular(isMe ? 4 : 18),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    message.content,
                    style: TextStyle(color: textColor, fontSize: 14.5),
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      DateFormat('HH:mm').format(message.timestamp),
                      style: TextStyle(
                        fontSize: 10,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withOpacity(0.45),
                      ),
                    ),
                    if (isMe) ...[
                      const SizedBox(width: 4),
                      _DeliveryIcon(status: message.status),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DeliveryIcon extends StatelessWidget {
  final MessageStatus status;

  const _DeliveryIcon({required this.status});

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case MessageStatus.sending:
        return const SizedBox(
          width: 12,
          height: 12,
          child: CircularProgressIndicator(strokeWidth: 1.5),
        );
      case MessageStatus.sent:
        return Icon(Icons.check,
            size: 13,
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.45));
      case MessageStatus.delivered:
        return Icon(Icons.done_all,
            size: 13,
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6));
      case MessageStatus.read:
        return const Icon(Icons.done_all, size: 13, color: Colors.blue);
      case MessageStatus.failed:
        return const Icon(Icons.error_outline, size: 13, color: Colors.red);
    }
  }
}

class _TypingIndicator extends StatelessWidget {
  final Set<String> userIds;

  const _TypingIndicator({required this.userIds});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          _AnimatedDots(),
          const SizedBox(width: 8),
          Text(
            userIds.length == 1
                ? 'Typing...'
                : 'Typing...',
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}

class _AnimatedDots extends StatefulWidget {
  @override
  State<_AnimatedDots> createState() => _AnimatedDotsState();
}

class _AnimatedDotsState extends State<_AnimatedDots>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Row(
          children: List.generate(3, (i) {
            final delay = i / 3;
            final opacity =
                ((_controller.value - delay).abs() < 0.33) ? 1.0 : 0.3;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 1.5),
              child: Opacity(
                opacity: opacity,
                child: Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}

class _MessageInputBar extends StatelessWidget {
  final TextEditingController controller;
  final bool isTyping;
  final bool isSending;
  final ValueChanged<String> onChanged;
  final VoidCallback onSend;

  const _MessageInputBar({
    required this.controller,
    required this.isTyping,
    required this.isSending,
    required this.onChanged,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                onChanged: onChanged,
                onSubmitted: (_) => onSend(),
                textInputAction: TextInputAction.send,
                maxLines: null,
                decoration: InputDecoration(
                  hintText: 'Write a message...',
                  hintStyle: TextStyle(
                      color: theme.colorScheme.onSurface.withOpacity(0.45)),
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 18, vertical: 12),
                  filled: true,
                  fillColor: theme.brightness == Brightness.dark
                      ? const Color(0xFF2A2A3E)
                      : Colors.grey.shade100,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              child: isSending
                  ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2)),
                    )
                  : Material(
                      color: isTyping
                          ? theme.colorScheme.primary
                          : theme.colorScheme.primary.withOpacity(0.4),
                      borderRadius: BorderRadius.circular(50),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(50),
                        onTap: isTyping ? onSend : null,
                        child: const Padding(
                          padding: EdgeInsets.all(12),
                          child: Icon(Icons.send_rounded,
                              color: Colors.white, size: 22),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyChat extends StatelessWidget {
  final String roomName;

  const _EmptyChat({required this.roomName});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.forum_outlined,
              size: 72,
              color: theme.colorScheme.primary.withOpacity(0.3)),
          const SizedBox(height: 16),
          Text(
            'No messages yet',
            style: theme.textTheme.titleMedium
                ?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.5)),
          ),
          const SizedBox(height: 8),
          Text(
            'Be the first to send a message in $roomName.',
            style: theme.textTheme.bodySmall
                ?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.4)),
          ),
        ],
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;

  const _ErrorBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Colors.orange.withOpacity(0.15),
      child: Row(
        children: [
          const Icon(Icons.wifi_off_rounded, size: 16, color: Colors.orange),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(fontSize: 12, color: Colors.orange),
            ),
          ),
        ],
      ),
    );
  }
}
