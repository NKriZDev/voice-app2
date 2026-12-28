import '../models/models.dart';

List<String> demoChannels() => const ['عمومی', 'موسیقی', 'برنامه‌نویسی', 'گیمینگ'];

List<UserProfile> demoVoiceUsers(UserProfile me) => [
      me,
      const UserProfile(id: 'user-1f2d3a4b', name: 'کاربر', avatarSeed: AvatarSeed.blue),
      const UserProfile(id: 'user-9c0d1e2f', name: 'کاربر ناشناس', avatarSeed: AvatarSeed.blue),
    ];

Map<String, List<ChatMessage>> demoMessages(UserProfile me) {
  return {
    'عمومی': const [],
    'موسیقی': const [],
    'برنامه‌نویسی': const [],
    'گیمینگ': const [],
  };
}
