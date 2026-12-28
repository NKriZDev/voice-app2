import 'package:flutter/foundation.dart';

@immutable
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.channel,
    required this.userName,
    required this.userId,
    required this.body,
    required this.sentAt,
    required this.isMe,
  });

  final String id;
  final String channel;
  final String userName;
  final String userId;
  final String body;
  final DateTime sentAt;
  final bool isMe;
}

enum AvatarSeed { emerald, blue, sky, slate, gradient }

@immutable
class UserProfile {
  const UserProfile({
    required this.id,
    required this.name,
    required this.avatarSeed,
  });

  final String id;
  final String name;
  final AvatarSeed avatarSeed;
}

@immutable
class VoiceUser {
  const VoiceUser({
    required this.userId,
    required this.name,
    required this.avatarSeed,
    required this.socketId,
    required this.producerId,
  });

  final String userId;
  final String name;
  final AvatarSeed avatarSeed;
  final String socketId;
  final String producerId;
}
