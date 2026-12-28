import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/models.dart';
import '../state/controller.dart';
import '../state/state.dart';
import '../theme/tokens.dart';
import 'widgets.dart';

class ChatScreen extends ConsumerWidget {
  const ChatScreen({super.key, required this.onMenuPressed});

  final VoidCallback onMenuPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final app = ref.watch(appControllerProvider);
    final ctl = ref.read(appControllerProvider.notifier);
    final messages = app.messagesForCurrentChannel();

    return ColoredBox(
      color: t.colors.bg,
      child: Column(
        children: [
          SafeArea(
            bottom: false,
            child: _Header(
              channel: app.currentChannel,
              onMenuPressed: onMenuPressed,
              isConnected: app.isConnected,
              onReconnect: ctl.reconnect,
            ),
          ),
          Expanded(
            child: messages.isEmpty
                ? _EmptyState(channel: app.currentChannel)
                : ListView.separated(
                    padding: EdgeInsets.fromLTRB(
                      t.spacing.md,
                      t.spacing.md,
                      t.spacing.md,
                      t.spacing.xl,
                    ),
                    itemCount: messages.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 18),
                    itemBuilder: (context, index) => _MessageRow(message: messages[index]),
                  ),
          ),
          _Composer(
            channel: app.currentChannel,
            onSend: ctl.sendMessage,
            enabled: app.isConnected,
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.channel,
    required this.onMenuPressed,
    required this.isConnected,
    required this.onReconnect,
  });

  final String channel;
  final VoidCallback onMenuPressed;
  final bool isConnected;
  final VoidCallback onReconnect;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: t.colors.header,
        border: Border(bottom: BorderSide(color: t.colors.border, width: 1)),
      ),
      padding: EdgeInsets.symmetric(horizontal: t.spacing.md),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _HeaderSquareButton(icon: Icons.menu, onPressed: onMenuPressed),
          Row(
            children: [
              Icon(Icons.tag, size: 18, color: t.colors.textMuted),
              const SizedBox(width: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 220),
                child: Text(
                  channel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: t.colors.text,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          _HeaderSquareButton(
            icon: isConnected ? Icons.wifi : Icons.wifi_off,
            color: isConnected ? t.colors.accent : t.colors.danger,
            onPressed: isConnected ? null : onReconnect,
          ),
        ],
      ),
    );
  }
}

class _HeaderSquareButton extends StatelessWidget {
  const _HeaderSquareButton({
    required this.icon,
    required this.onPressed,
    this.color,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: 40,
          height: 40,
          child: Center(child: Icon(icon, size: 22, color: color ?? t.colors.textMuted)),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.channel});

  final String channel;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Center(
      child: Opacity(
        opacity: 0.9,
        child: Padding(
          padding: EdgeInsets.all(t.spacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'به کانال $channel خوش آمدید',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: t.colors.text,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'اولین پیام را بنویسید!',
                textAlign: TextAlign.center,
                style: TextStyle(color: t.colors.textMuted, fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MessageRow extends StatelessWidget {
  const _MessageRow({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final isMe = message.isMe;
    final sentAt = message.sentAt;
    final userName = message.userName;
    final body = message.body;

    final bubbleBg = isMe ? t.colors.accent2 : t.colors.card;
    final bubbleBorder = isMe ? const Color.fromRGBO(255, 255, 255, 0.12) : t.colors.border;
    final bubbleText = isMe ? Colors.white : t.colors.text;
    final bubbleRadius = BorderRadius.only(
      topLeft: Radius.circular(t.radius.lg),
      topRight: Radius.circular(t.radius.lg),
      bottomLeft: Radius.circular(isMe ? 8 : t.radius.lg),
      bottomRight: Radius.circular(isMe ? t.radius.lg : 8),
    );

    final meta = Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (isMe) ...[
          Text(formatTimeHHmm(sentAt), style: TextStyle(color: t.colors.textFaint, fontSize: 11)),
          const SizedBox(width: 8),
        ],
        Text(
          userName,
          style: TextStyle(color: t.colors.text, fontSize: 13, fontWeight: FontWeight.w800),
        ),
        if (!isMe) ...[
          const SizedBox(width: 8),
          Text(formatTimeHHmm(sentAt), style: TextStyle(color: t.colors.textFaint, fontSize: 11)),
        ],
      ],
    );

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!isMe) ...[
            Avatar(label: userName, seed: AvatarSeed.blue, size: 32),
            const SizedBox(width: 10),
          ],
          Flexible(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.78),
              child: Column(
                crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                children: [
                  Padding(padding: const EdgeInsets.only(bottom: 4), child: meta),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: bubbleBg,
                      borderRadius: bubbleRadius,
                      border: Border.all(color: bubbleBorder, width: 1),
                    ),
                    child: Text(
                      body,
                      textAlign: TextAlign.right,
                      textDirection: TextDirection.rtl,
                      style: TextStyle(color: bubbleText, fontSize: 14, height: 20 / 14),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (isMe) ...[
            const SizedBox(width: 10),
            Avatar(label: userName, seed: AvatarSeed.emerald, size: 32),
          ],
        ],
      ),
    );
  }
}

class _Composer extends StatefulWidget {
  const _Composer({
    required this.channel,
    required this.onSend,
    required this.enabled,
  });

  final String channel;
  final ValueChanged<String> onSend;
  final bool enabled;

  @override
  State<_Composer> createState() => _ComposerState();
}

class _ComposerState extends State<_Composer> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  bool get _canSend => _controller.text.trim().isNotEmpty;

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _send() {
    if (!widget.enabled) return;
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    widget.onSend(text);
    _controller.clear();
    setState(() {});
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      decoration: BoxDecoration(
        color: t.colors.sidebar,
        border: Border(top: BorderSide(color: t.colors.border, width: 1)),
      ),
      padding: EdgeInsets.all(t.spacing.md),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: t.colors.card,
          border: Border.all(color: t.colors.border, width: 1),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          children: [
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: widget.enabled ? _focusNode.requestFocus : null,
                borderRadius: BorderRadius.circular(999),
                child: SizedBox(
                  width: 40,
                  height: 40,
                  child: Center(
                    child: Icon(
                      Icons.emoji_emotions_outlined,
                      size: 20,
                      color: widget.enabled ? t.colors.textMuted : t.colors.textFaint,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                enabled: widget.enabled,
                onChanged: (_) => setState(() {}),
                onSubmitted: (_) => _send(),
                textInputAction: TextInputAction.send,
                style: TextStyle(color: t.colors.text, fontSize: 14),
                textAlign: TextAlign.right,
                decoration: InputDecoration(
                  isDense: true,
                  border: InputBorder.none,
                  hintText: widget.enabled ? 'پیام دادن در #${widget.channel}' : 'Not connected',
                  hintStyle: TextStyle(color: t.colors.textFaint, fontSize: 14),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                ),
              ),
            ),
            const SizedBox(width: 6),
            Material(
              color: (widget.enabled && _canSend) ? t.colors.accent2 : t.colors.cardAlt,
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                onTap: (widget.enabled && _canSend) ? _send : null,
                borderRadius: BorderRadius.circular(14),
                child: SizedBox(
                  width: 42,
                  height: 42,
                  child: Center(
                    child: Icon(
                      Icons.send,
                      size: 18,
                      color: (widget.enabled && _canSend) ? Colors.white : t.colors.textFaint,
                    ),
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
