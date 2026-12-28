import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:mediasoup_client_flutter/mediasoup_client_flutter.dart' as ms;
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../auth/auth_api.dart';
import '../models/models.dart';
import '../platform/voice_background.dart';
import '../realtime/chat_server_client.dart';
import '../realtime/config.dart';
import 'demo.dart';
import 'state.dart';

final appControllerProvider = NotifierProvider<AppController, AppState>(AppController.new);

class AppController extends Notifier<AppState> {
  final _rng = Random();
  late final ChatServerClient _client;
  late final AuthApi _authApi;

  ms.Device? _msDevice;
  ms.Transport? _sendTransport;
  ms.Transport? _recvTransport;
  ms.Producer? _producer;
  MediaStream? _localStream;
  final Map<String, ms.Consumer> _consumersByProducerId = <String, ms.Consumer>{};
  final Map<String, String> _remoteSocketIdByProducerId = {};
  final Map<String, MediaStream> _remoteStreamsByProducerId = <String, MediaStream>{};

  @override
  AppState build() {
    final me = UserProfile(
      id: 'user-${_rng.nextInt(10000)}',
      name: 'کاربر ${_rng.nextInt(100)}',
      avatarSeed: AvatarSeed.emerald,
    );
    final channels = demoChannels();
    _client = ChatServerClient(serverUrl: kServerUrl);
    _authApi = AuthApi(serverUrl: kServerUrl);
    _wireRealtime();
    ref.onDispose(() => _client.dispose());

    try {
      navigator.mediaDevices.ondevicechange = (_) => unawaited(refreshVoiceDevices());
    } catch (_) {}
    ref.onDispose(() {
      try {
        navigator.mediaDevices.ondevicechange = null;
      } catch (_) {}
    });

    final defaultRoute = kEnableSpeakerphone ? 'speaker' : 'earpiece';

    if (kEnableRealtime) {
      Future.microtask(() async {
        await _restoreSession();
        state = state.copyWith(isAuthInitialized: true);
      });
    } else {
      Future.microtask(() => state = state.copyWith(isAuthInitialized: true));
    }
    return AppState(
      isAuthInitialized: false,
      isAuthenticated: !kEnableRealtime,
      authStep: 1,
      authEmail: null,
      isAuthBusy: false,
      authError: null,
      themeMode: ThemeMode.dark,
      channels: channels,
      currentChannel: channels.first,
      currentUser: me,
      messagesByChannel: _emptyMessagesByChannel(channels),
      isConnected: false,
      socketId: null,
      connectionError: null,
      isMuted: false,
      isDeafened: false,
      isInVoice: false,
      isVoicePanelOpen: false,
      voiceUsers: const [],
      voiceInputDevices: const [],
      voiceOutputDevices: const [],
      selectedVoiceInputDeviceId: null,
      selectedVoiceOutputDeviceId: defaultRoute,
    );
  }

  Map<String, List<ChatMessage>> _emptyMessagesByChannel(List<String> channels) {
    return {for (final c in channels) c: <ChatMessage>[]};
  }

  bool _containsIpOrUrl(String s) {
    if (s.contains('http://') || s.contains('https://')) return true;
    return RegExp(r'\b\d{1,3}(?:\.\d{1,3}){3}\b').hasMatch(s);
  }

  String _authErrorMessage(Object e) {
    if (e is StateError) {
      final msg = e.message;
      if (msg.trim().isNotEmpty && !_containsIpOrUrl(msg)) {
        return msg;
      }
    }

    final s = e.toString();
    if (s.contains('SocketException') ||
        s.contains('ClientException') ||
        s.contains('Connection refused') ||
        s.contains('Failed host lookup')) {
      return 'ارتباط با سرور برقرار نشد. لطفاً دوباره تلاش کنید.';
    }

    return 'خطایی رخ داد. لطفاً دوباره تلاش کنید.';
  }

  void _wireRealtime() {
    _client
      ..onConnect = () {
        state = state.copyWith(
          isConnected: true,
          socketId: _client.socketId,
          connectionError: null,
        );
        if (state.isAuthenticated) {
          final user = state.currentUser;
          _client.emitLogin(
            id: user.id,
            name: user.name,
            email: state.authEmail,
            avatarColor: 'bg-emerald-500',
          );
        }
        _client.joinTextChannel(state.currentChannel);
      }
      ..onDisconnect = (_) {
        unawaited(VoiceBackground.stop());
        _stopVoice();
        state = state.copyWith(
          isConnected: false,
          socketId: null,
          connectionError: null,
          isInVoice: false,
          isVoicePanelOpen: false,
          voiceUsers: const [],
        );
      }
      ..onConnectError = (err) {
        state = state.copyWith(
          isConnected: false,
          socketId: null,
          connectionError: err.toString(),
        );
      }
      ..onConnectionSuccess = (socketId) {
        state = state.copyWith(socketId: socketId);
      }
      ..onChannelsList = (channels) {
        if (channels.isEmpty) return;
        final nextChannel = channels.contains(state.currentChannel) ? state.currentChannel : channels.first;
        state = state.copyWith(
          channels: channels,
          currentChannel: nextChannel,
          messagesByChannel: _emptyMessagesByChannel(channels),
        );
        _client.joinTextChannel(nextChannel);
      }
      ..onNewMessage = (msg) {
        final parsed = _parseIncomingMessage(msg);
        if (parsed == null) return;

        final byChannel = Map<String, List<ChatMessage>>.from(state.messagesByChannel);
        final list = List<ChatMessage>.from(byChannel[parsed.channel] ?? const []);
        if (list.any((m) => m.id == parsed.id)) return;
        list.add(parsed);
        byChannel[parsed.channel] = list;
        state = state.copyWith(messagesByChannel: byChannel);
      }
      ..onNewProducer = (producerId, socketId) {
        _remoteSocketIdByProducerId[producerId] = socketId;
        if (!state.isInVoice) return;
        if (_recvTransport == null || _msDevice == null) return;
        unawaited(_consumeRemoteProducer(remoteProducerId: producerId, remoteSocketId: socketId));
      }
      ..onProducerClosed = (remoteProducerId) {
        _removeRemoteProducer(remoteProducerId);
      };
  }

  Future<void> _restoreSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final email = prefs.getString('auth_email')?.trim();
      final name = prefs.getString('auth_name')?.trim();
      final seedStr = prefs.getString('auth_avatar_seed')?.trim();

      if (email == null || email.isEmpty) return;

      final seed = AvatarSeed.values.firstWhere(
        (e) => e.name == seedStr,
        orElse: () => AvatarSeed.emerald,
      );

      final user = UserProfile(
        id: email,
        name: (name == null || name.isEmpty) ? email.split('@').first : name,
        avatarSeed: seed,
      );

      state = state.copyWith(
        isAuthenticated: true,
        authEmail: email,
        currentUser: user,
      );

      _client.connect();
    } catch (_) {
      // ignore
    }
  }

  void resetAuth() {
    state = state.copyWith(authStep: 1, authError: null);
  }

  Future<void> requestOtp(String email) async {
    final trimmed = email.trim();
    if (!trimmed.endsWith('@gmail.com')) {
      state = state.copyWith(authError: 'لطفاً فقط از آدرس Gmail استفاده کنید (@gmail.com).');
      return;
    }

    state = state.copyWith(
      isAuthBusy: true,
      authError: null,
      authEmail: trimmed,
      authStep: 1,
    );

    try {
      await _authApi.requestOtp(email: trimmed);
      state = state.copyWith(isAuthBusy: false, authStep: 2);
    } catch (e) {
      state = state.copyWith(isAuthBusy: false, authError: _authErrorMessage(e));
    }
  }

  Future<void> verifyOtp(String code) async {
    final email = state.authEmail;
    if (email == null || email.isEmpty) {
      state = state.copyWith(authError: 'ایمیل وارد نشده است.');
      return;
    }

    final trimmed = code.trim();
    if (trimmed.length != 6) {
      state = state.copyWith(authError: 'کد 6 رقمی را وارد کنید.');
      return;
    }

    state = state.copyWith(isAuthBusy: true, authError: null);
    try {
      final res = await _authApi.verifyOtp(email: email, code: trimmed);
      final user = UserProfile(
        id: res.email,
        name: res.name,
        avatarSeed: AvatarSeed.emerald,
      );

      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_email', res.email);
        await prefs.setString('auth_name', res.name);
        await prefs.setString('auth_avatar_seed', user.avatarSeed.name);
      } catch (_) {}

      state = state.copyWith(
        isAuthBusy: false,
        isAuthenticated: true,
        authStep: 1,
        authEmail: res.email,
        currentUser: user,
      );

      _client.connect();
    } catch (e) {
      state = state.copyWith(isAuthBusy: false, authError: _authErrorMessage(e));
    }
  }

  Future<void> logout() async {
    unawaited(VoiceBackground.stop());
    _stopVoice();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('auth_email');
      await prefs.remove('auth_name');
      await prefs.remove('auth_avatar_seed');
    } catch (_) {}
    _client.dispose();
    state = state.copyWith(
      isAuthenticated: false,
      authEmail: null,
      authStep: 1,
      authError: null,
      isConnected: false,
      socketId: null,
      isInVoice: false,
      isVoicePanelOpen: false,
      voiceUsers: const [],
    );
  }

  ChatMessage? _parseIncomingMessage(Map<String, dynamic> msg) {
    final body = (msg['text'] ?? msg['body'])?.toString().trim() ?? '';
    if (body.isEmpty) return null;

    final channel = msg['channel']?.toString() ?? state.currentChannel;
    final senderSocketId = msg['socketId']?.toString();
    final userName = msg['user']?.toString() ?? msg['name']?.toString() ?? 'User';
    final id = msg['id']?.toString() ?? 'm-${DateTime.now().microsecondsSinceEpoch}-${_rng.nextInt(999)}';
    final sentAt = _parseSentAt(msg['sentAt']) ?? DateTime.now();

    return ChatMessage(
      id: id,
      channel: channel,
      userName: userName,
      userId: senderSocketId ?? userName,
      body: body,
      sentAt: sentAt,
      isMe: senderSocketId != null && senderSocketId == state.socketId,
    );
  }

  DateTime? _parseSentAt(dynamic value) {
    if (value == null) return null;
    if (value is String) return DateTime.tryParse(value);
    return null;
  }

  void toggleTheme() {
    state = state.copyWith(
      themeMode: state.themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark,
    );
  }

  void toggleMuted() {
    final next = !state.isMuted;
    state = state.copyWith(isMuted: next);
    _applyMuteState();
  }

  void toggleDeafened() {
    final next = !state.isDeafened;
    state = state.copyWith(isDeafened: next);
    _applyDeafenState();
  }

  void reconnect() {
    if (!kEnableRealtime) return;
    if (!state.isAuthenticated) return;
    _client.reconnect();
  }

  void selectChannel(String channel) {
    if (channel == state.currentChannel) return;
    state = state.copyWith(
      currentChannel: channel,
      messagesByChannel: _emptyMessagesByChannel(state.channels),
    );
    if (state.isConnected) _client.joinTextChannel(channel);
  }

  void sendMessage(String text) {
    if (kEnableRealtime && !state.isConnected) return;
    final body = text.trim();
    if (body.isEmpty) return;

    final message = ChatMessage(
      id: 'm-${DateTime.now().microsecondsSinceEpoch}-${_rng.nextInt(999)}',
      channel: state.currentChannel,
      userName: state.currentUser.name,
      userId: state.currentUser.id,
      body: body,
      sentAt: DateTime.now(),
      isMe: true,
    );

    final byChannel = Map<String, List<ChatMessage>>.from(state.messagesByChannel);
    final list = List<ChatMessage>.from(byChannel[state.currentChannel] ?? const []);
    list.add(message);
    byChannel[state.currentChannel] = list;
    state = state.copyWith(messagesByChannel: byChannel);

    if (state.isConnected) {
      _client.sendMessage({
        'id': DateTime.now().microsecondsSinceEpoch.toString(),
        'user': state.currentUser.name,
        'text': body,
        'channel': state.currentChannel,
        'sentAt': DateTime.now().toIso8601String(),
      });
    }
  }

  void openVoicePanel() {
    if (!state.isInVoice) return;
    state = state.copyWith(isVoicePanelOpen: true);
    unawaited(refreshVoiceDevices());
  }

  void closeVoicePanel() => state = state.copyWith(isVoicePanelOpen: false);

  Future<void> refreshVoiceDevices() async {
    try {
      final devices = await navigator.mediaDevices.enumerateDevices();

      final prevOut = state.selectedVoiceOutputDeviceId;
      final inputsById = <String, AudioDevice>{};
      for (final d in devices) {
        if (d.kind != 'audioinput') continue;
        final id = d.deviceId;
        if (id.isEmpty) continue;
        inputsById[id] = AudioDevice(id: id, kind: 'audioinput', label: d.label);
      }

      final hasBluetooth = devices.any((d) => d.kind == 'audiooutput' && d.deviceId == 'bluetooth') ||
          inputsById.containsKey('bluetooth');

      final outputs = <AudioDevice>[
        const AudioDevice(id: 'earpiece', kind: 'audiooutput', label: 'Phone'),
        const AudioDevice(id: 'speaker', kind: 'audiooutput', label: 'Speaker'),
        if (hasBluetooth) const AudioDevice(id: 'bluetooth', kind: 'audiooutput', label: 'Bluetooth'),
      ];

      final defaultRoute = kEnableSpeakerphone ? 'speaker' : 'earpiece';
      final allowed = outputs.map((d) => d.id).toSet();
      final nextOut = (prevOut != null && allowed.contains(prevOut)) ? prevOut : defaultRoute;

      state = state.copyWith(
        voiceInputDevices: inputsById.values.toList(growable: false),
        voiceOutputDevices: outputs,
        selectedVoiceOutputDeviceId: nextOut,
      );
    } catch (_) {
      // Ignore; device enumeration isn't critical.
    }
  }

  Future<void> setVoiceInputDevice(String? deviceId) async {
    state = state.copyWith(selectedVoiceInputDeviceId: deviceId);

    if (deviceId != null && deviceId.isNotEmpty) {
      try {
        await Helper.selectAudioInput(deviceId);
      } catch (_) {}
    }

    final producer = _producer;
    if (!state.isInVoice || producer == null) return;

    final oldStream = _localStream;
    MediaStream? newStream;
    try {
      newStream = await _openMicStream();
      final tracks = newStream.getAudioTracks();
      if (tracks.isEmpty) {
        for (final t in newStream.getTracks()) {
          t.stop();
        }
        unawaited(newStream.dispose());
        return;
      }
      final newTrack = tracks.first;

      await producer.replaceTrack(newTrack);
      _localStream = newStream;

      if (oldStream != null) {
        for (final t in oldStream.getTracks()) {
          t.stop();
        }
      }
    } catch (e) {
      debugPrint('Failed to switch input device: $e');
      _localStream = oldStream;
      if (newStream != null) {
        for (final t in newStream.getTracks()) {
          t.stop();
        }
        unawaited(newStream.dispose());
      }
    }
  }

  Future<void> setVoiceOutputDevice(String? deviceId) async {
    final next = (deviceId == null || deviceId.isEmpty) ? (kEnableSpeakerphone ? 'speaker' : 'earpiece') : deviceId;
    state = state.copyWith(selectedVoiceOutputDeviceId: next);

    try {
      if (next == 'bluetooth') {
        await Helper.selectAudioInput('bluetooth');
      } else {
        String? fallbackInput;
        for (final d in state.voiceInputDevices) {
          if (d.kind != 'audioinput') continue;
          if (d.id == 'bluetooth' || d.id == 'wired-headset') continue;
          fallbackInput = d.id;
          break;
        }
        if (fallbackInput != null && fallbackInput.isNotEmpty) {
          await Helper.selectAudioInput(fallbackInput);
        }
      }
    } catch (_) {}

    await _applyPreferredAudioOutput();
  }

  void joinVoice() {
    if (!kEnableRealtime) {
      state = state.copyWith(
        isInVoice: true,
        isVoicePanelOpen: true,
        voiceUsers: [
          VoiceUser(
            userId: state.currentUser.id,
            name: state.currentUser.name,
            avatarSeed: AvatarSeed.emerald,
            socketId: 'local',
            producerId: 'local',
          ),
        ],
      );
      return;
    }

    if (!state.isConnected) {
      state = state.copyWith(connectionError: 'Not connected');
      return;
    }

    if (state.isInVoice) {
      openVoicePanel();
      return;
    }

    state = state.copyWith(isVoicePanelOpen: true);
    unawaited(_joinVoiceAsync());
  }

  void leaveVoice() {
    unawaited(VoiceBackground.stop());
    _stopVoice();
    state = state.copyWith(isInVoice: false, isVoicePanelOpen: false, voiceUsers: const []);
  }

  void onVoiceRowPressed() {
    if (!state.isInVoice) {
      joinVoice();
      return;
    }
    openVoicePanel();
  }

  Future<void> _joinVoiceAsync() async {
    final mic = await Permission.microphone.request();
    if (!mic.isGranted) {
      state = state.copyWith(isInVoice: false, isVoicePanelOpen: false, voiceUsers: const []);
      return;
    }

    if (WebRTC.platformIsAndroid) {
      try {
        await Permission.notification.request();
      } catch (_) {}
    }

    try {
      await Permission.bluetoothConnect.request();
    } catch (_) {}

    try {
      state = state.copyWith(
        voiceUsers: [
          VoiceUser(
            userId: state.currentUser.id,
            name: state.currentUser.name,
            avatarSeed: AvatarSeed.emerald,
            socketId: state.socketId ?? 'local',
            producerId: 'local',
          ),
        ],
      );
      await _startMediasoupVoice();
      unawaited(VoiceBackground.start());
      unawaited(refreshVoiceDevices());
      final meProducerId = _producer?.id ?? 'local';
      final updated = state.voiceUsers
          .map((u) => u.userId == state.currentUser.id
              ? VoiceUser(
                  userId: u.userId,
                  name: u.name,
                  avatarSeed: u.avatarSeed,
                  socketId: u.socketId,
                  producerId: meProducerId,
                )
              : u)
          .toList(growable: false);
      state = state.copyWith(isInVoice: true, isVoicePanelOpen: true, voiceUsers: updated);
    } catch (e) {
      _stopVoice();
      state = state.copyWith(
        isInVoice: false,
        isVoicePanelOpen: false,
        voiceUsers: const [],
        connectionError: e.toString(),
      );
    }
  }

  Future<void> _startMediasoupVoice() async {
    _stopVoice();

    if (WebRTC.platformIsAndroid) {
      try {
        await Helper.setAndroidAudioConfiguration(AndroidAudioConfiguration.communication);
      } catch (_) {}
    }
    try {
      await Helper.ensureAudioSession();
    } catch (_) {}
    await _applyPreferredAudioOutput();

    final routerCapsMap = await _client.getRtpCapabilities();
    final routerCaps = ms.RtpCapabilities.fromMap(routerCapsMap);
    final device = ms.Device();
    await device.load(routerRtpCapabilities: routerCaps);
    if (!device.canProduce(RTCRtpMediaType.RTCRtpMediaTypeAudio)) {
      throw StateError('Device cannot produce audio');
    }
    _msDevice = device;

    final sendParams = await _client.createWebRtcTransport(sender: true);
    final sendTransport = device.createSendTransportFromMap(
      sendParams,
      producerCallback: _onLocalProducer,
    );
    _sendTransport = sendTransport;

    sendTransport.on('connect', (Map data) async {
      try {
        final dtls = (data['dtlsParameters'] as ms.DtlsParameters).toMap();
        _client.transportConnect(transportId: sendTransport.id, dtlsParameters: dtls.cast<String, dynamic>());
        (data['callback'] as Function).call();
      } catch (err) {
        (data['errback'] as Function).call(err);
      }
    });

    sendTransport.on('produce', (Map data) async {
      try {
        final kind = data['kind']?.toString() ?? 'audio';
        final rtp = (data['rtpParameters'] as ms.RtpParameters).toMap();
        final appData = data['appData'] is Map ? Map<String, dynamic>.from(data['appData'] as Map) : null;
        final id = await _client.transportProduce(
          transportId: sendTransport.id,
          kind: kind,
          rtpParameters: rtp.cast<String, dynamic>(),
          appData: appData,
        );
        (data['callback'] as Function).call(id);
      } catch (err) {
        (data['errback'] as Function).call(err);
      }
    });

    final stream = await _openMicStream();
    _localStream = stream;
    await _applyPreferredAudioOutput();

    final track = stream.getAudioTracks().first;
    sendTransport.produce(track: track, stream: stream, source: 'mic');
    _applyMuteState();

    final recvParams = await _client.createWebRtcTransport(sender: false);
    final recvTransport = device.createRecvTransportFromMap(
      recvParams,
      consumerCallback: _onRemoteConsumer,
    );
    _recvTransport = recvTransport;

    recvTransport.on('connect', (Map data) async {
      try {
        final dtls = (data['dtlsParameters'] as ms.DtlsParameters).toMap();
        _client.transportRecvConnect(transportId: recvTransport.id, dtlsParameters: dtls.cast<String, dynamic>());
        (data['callback'] as Function).call();
      } catch (err) {
        (data['errback'] as Function).call(err);
      }
    });

    final existingProducers = await _client.getProducers();
    for (final producerId in existingProducers) {
      await _consumeRemoteProducer(remoteProducerId: producerId);
    }
  }

  Future<MediaStream> _openMicStream() {
    return navigator.mediaDevices.getUserMedia({
      'audio': {
        'echoCancellation': true,
        'noiseSuppression': true,
        'autoGainControl': true,
      },
      'video': false,
    });
  }

  Future<void> _applyPreferredAudioOutput() async {
    final route = (state.selectedVoiceOutputDeviceId == null || state.selectedVoiceOutputDeviceId!.isEmpty)
        ? (kEnableSpeakerphone ? 'speaker' : 'earpiece')
        : state.selectedVoiceOutputDeviceId!;

    try {
      await Helper.selectAudioOutput(route);
      return;
    } catch (_) {}

    try {
      if (route == 'bluetooth') {
        await Helper.setSpeakerphoneOnButPreferBluetooth();
      } else if (route == 'earpiece') {
        await Helper.setSpeakerphoneOn(false);
      } else {
        await Helper.setSpeakerphoneOn(true);
      }
    } catch (_) {}
  }

  void _onLocalProducer(ms.Producer producer) {
    _producer = producer;
    _applyMuteState();
    final updated = state.voiceUsers.map((u) {
      if (u.userId != state.currentUser.id) return u;
      return VoiceUser(
        userId: u.userId,
        name: u.name,
        avatarSeed: u.avatarSeed,
        socketId: u.socketId,
        producerId: producer.id,
      );
    }).toList(growable: false);
    if (updated.isNotEmpty) state = state.copyWith(voiceUsers: updated);
  }

  void _onRemoteConsumer(ms.Consumer consumer, Function? accept) {
    accept?.call();
    _consumersByProducerId[consumer.producerId] = consumer;
    consumer.track.enabled = !state.isDeafened;
    unawaited(Helper.setVolume(1.0, consumer.track));
    unawaited(_applyPreferredAudioOutput());
    _client.consumerResume(consumerId: consumer.id);
    unawaited(() async {
      try {
        final stream = await createLocalMediaStream('remote-${consumer.id}');
        stream.addTrack(consumer.track);
        _remoteStreamsByProducerId[consumer.producerId] = stream;
      } catch (_) {}
    }());

    final producerId = consumer.producerId;
    final socketId = _remoteSocketIdByProducerId[producerId];
    final name =
        socketId != null && socketId.length >= 4 ? 'UcOOñO"Oñ ${socketId.substring(0, 4)}' : 'UcOOñO"Oñ U+OO\'U+OO3';
    final user = VoiceUser(
      userId: producerId,
      name: name,
      avatarSeed: AvatarSeed.blue,
      socketId: socketId ?? 'unknown',
      producerId: producerId,
    );

    final existing = state.voiceUsers;
    final has = existing.any((u) => u.producerId == producerId) || producerId == _producer?.id;
    if (!has) state = state.copyWith(voiceUsers: [...existing, user]);
  }

  Future<void> _consumeRemoteProducer({required String remoteProducerId, String? remoteSocketId}) async {
    if (_recvTransport == null || _msDevice == null) return;
    if (_consumersByProducerId.containsKey(remoteProducerId)) return;
    if (remoteSocketId != null) _remoteSocketIdByProducerId[remoteProducerId] = remoteSocketId;

    Map<String, dynamic> params;
    try {
      params = await _client
          .consume(
            rtpCapabilities: _msDevice!.rtpCapabilities.toMap(),
            remoteProducerId: remoteProducerId,
            transportId: _recvTransport!.id,
          )
          .timeout(const Duration(seconds: 8));
    } catch (e) {
      debugPrint('mediasoup consume failed for producer=$remoteProducerId: $e');
      return;
    }
    final consumeError = params['error'];
    if (consumeError != null) {
      debugPrint('mediasoup consume error for producer=$remoteProducerId: $consumeError');
      return;
    }

    final id = params['id']?.toString();
    final producerId = params['producerId']?.toString() ?? remoteProducerId;
    final kindStr = params['kind']?.toString() ?? 'audio';
    final rtpMap = params['rtpParameters'] is Map ? Map<String, dynamic>.from(params['rtpParameters'] as Map) : null;
    if (id == null || rtpMap == null) return;

    final kind = kindStr == 'audio'
        ? RTCRtpMediaType.RTCRtpMediaTypeAudio
        : RTCRtpMediaType.RTCRtpMediaTypeVideo;

    _recvTransport!.consume(
      id: id,
      producerId: producerId,
      peerId: remoteSocketId ?? remoteProducerId,
      kind: kind,
      rtpParameters: ms.RtpParameters.fromMap(rtpMap),
    );
  }

  void _removeRemoteProducer(String remoteProducerId) {
    final consumer = _consumersByProducerId.remove(remoteProducerId);
    consumer?.close();
    _remoteSocketIdByProducerId.remove(remoteProducerId);
    final stream = _remoteStreamsByProducerId.remove(remoteProducerId);
    if (stream != null) {
      for (final t in stream.getTracks()) {
        t.stop();
      }
      unawaited(stream.dispose());
    }
    state = state.copyWith(
      voiceUsers: state.voiceUsers.where((u) => u.producerId != remoteProducerId).toList(growable: false),
    );
  }

  void _applyMuteState() {
    final p = _producer;
    if (p == null) return;
    if (state.isMuted) {
      p.pause();
    } else {
      p.resume();
    }
  }

  void _applyDeafenState() {
    for (final c in _consumersByProducerId.values) {
      c.track.enabled = !state.isDeafened;
    }
  }

  void _stopVoice() {
    unawaited(VoiceBackground.stop());
    for (final c in _consumersByProducerId.values) {
      c.close();
    }
    _consumersByProducerId.clear();
    _remoteSocketIdByProducerId.clear();
    for (final s in _remoteStreamsByProducerId.values) {
      for (final t in s.getTracks()) {
        t.stop();
      }
      unawaited(s.dispose());
    }
    _remoteStreamsByProducerId.clear();

    _producer?.close();
    _producer = null;

    _sendTransport?.close();
    _sendTransport = null;

    _recvTransport?.close();
    _recvTransport = null;

    _msDevice = null;

    final stream = _localStream;
    _localStream = null;
    if (stream != null) {
      for (final t in stream.getTracks()) {
        t.stop();
      }
    }

    if (WebRTC.platformIsAndroid) {
      unawaited(Helper.clearAndroidCommunicationDevice());
    }
  }
}
