const kServerUrl = String.fromEnvironment(
  'SERVER_URL',
  defaultValue: 'http://127.0.0.1:8080',
);

const kIsFlutterTest = bool.fromEnvironment('FLUTTER_TEST');
const kEnableRealtime = bool.fromEnvironment('ENABLE_REALTIME', defaultValue: !kIsFlutterTest);

const kDefaultVoiceChannelName = String.fromEnvironment(
  'VOICE_CHANNEL',
  defaultValue: 'Lobby',
);

const kEnableSpeakerphone = bool.fromEnvironment('ENABLE_SPEAKERPHONE', defaultValue: true);
