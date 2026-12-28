import 'package:flutter/material.dart';

import '../models/models.dart';

@immutable
class AudioDevice {
  const AudioDevice({
    required this.id,
    required this.kind,
    required this.label,
  });

  final String id;
  final String kind; // 'audioinput' | 'audiooutput'
  final String label;
}

@immutable
class AppState {
  const AppState({
    required this.isAuthInitialized,
    required this.isAuthenticated,
    required this.authStep,
    required this.authEmail,
    required this.isAuthBusy,
    required this.authError,
    required this.themeMode,
    required this.channels,
    required this.currentChannel,
    required this.currentUser,
    required this.messagesByChannel,
    required this.isConnected,
    required this.socketId,
    required this.connectionError,
    required this.isMuted,
    required this.isDeafened,
    required this.isInVoice,
    required this.isVoicePanelOpen,
    required this.voiceUsers,
    required this.voiceInputDevices,
    required this.voiceOutputDevices,
    required this.selectedVoiceInputDeviceId,
    required this.selectedVoiceOutputDeviceId,
  });

  final bool isAuthInitialized;
  final bool isAuthenticated;
  final int authStep; // 1=email, 2=otp
  final String? authEmail;
  final bool isAuthBusy;
  final String? authError;

  final ThemeMode themeMode;
  final List<String> channels;
  final String currentChannel;
  final UserProfile currentUser;
  final Map<String, List<ChatMessage>> messagesByChannel;

  final bool isConnected;
  final String? socketId;
  final String? connectionError;

  final bool isMuted;
  final bool isDeafened;
  final bool isInVoice;
  final bool isVoicePanelOpen;
  final List<VoiceUser> voiceUsers;

  final List<AudioDevice> voiceInputDevices;
  final List<AudioDevice> voiceOutputDevices;
  final String? selectedVoiceInputDeviceId;
  final String? selectedVoiceOutputDeviceId;

  List<ChatMessage> messagesForCurrentChannel() =>
      messagesByChannel[currentChannel] ?? const [];

  static const _unset = Object();

  AppState copyWith({
    bool? isAuthInitialized,
    bool? isAuthenticated,
    int? authStep,
    Object? authEmail = _unset,
    bool? isAuthBusy,
    Object? authError = _unset,
    ThemeMode? themeMode,
    List<String>? channels,
    String? currentChannel,
    UserProfile? currentUser,
    Map<String, List<ChatMessage>>? messagesByChannel,
    bool? isConnected,
    Object? socketId = _unset,
    Object? connectionError = _unset,
    bool? isMuted,
    bool? isDeafened,
    bool? isInVoice,
    bool? isVoicePanelOpen,
    List<VoiceUser>? voiceUsers,
    List<AudioDevice>? voiceInputDevices,
    List<AudioDevice>? voiceOutputDevices,
    Object? selectedVoiceInputDeviceId = _unset,
    Object? selectedVoiceOutputDeviceId = _unset,
  }) {
    return AppState(
      isAuthInitialized: isAuthInitialized ?? this.isAuthInitialized,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      authStep: authStep ?? this.authStep,
      authEmail: identical(authEmail, _unset) ? this.authEmail : authEmail as String?,
      isAuthBusy: isAuthBusy ?? this.isAuthBusy,
      authError: identical(authError, _unset) ? this.authError : authError as String?,
      themeMode: themeMode ?? this.themeMode,
      channels: channels ?? this.channels,
      currentChannel: currentChannel ?? this.currentChannel,
      currentUser: currentUser ?? this.currentUser,
      messagesByChannel: messagesByChannel ?? this.messagesByChannel,
      isConnected: isConnected ?? this.isConnected,
      socketId: identical(socketId, _unset) ? this.socketId : socketId as String?,
      connectionError:
          identical(connectionError, _unset) ? this.connectionError : connectionError as String?,
      isMuted: isMuted ?? this.isMuted,
      isDeafened: isDeafened ?? this.isDeafened,
      isInVoice: isInVoice ?? this.isInVoice,
      isVoicePanelOpen: isVoicePanelOpen ?? this.isVoicePanelOpen,
      voiceUsers: voiceUsers ?? this.voiceUsers,
      voiceInputDevices: voiceInputDevices ?? this.voiceInputDevices,
      voiceOutputDevices: voiceOutputDevices ?? this.voiceOutputDevices,
      selectedVoiceInputDeviceId: identical(selectedVoiceInputDeviceId, _unset)
          ? this.selectedVoiceInputDeviceId
          : selectedVoiceInputDeviceId as String?,
      selectedVoiceOutputDeviceId: identical(selectedVoiceOutputDeviceId, _unset)
          ? this.selectedVoiceOutputDeviceId
          : selectedVoiceOutputDeviceId as String?,
    );
  }
}

String formatTimeHHmm(DateTime dt) {
  final h = dt.hour.toString().padLeft(2, '0');
  final m = dt.minute.toString().padLeft(2, '0');
  return '$h:$m';
}
