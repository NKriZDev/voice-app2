import 'dart:async';

import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:flutter/services.dart';

class VoiceBackground {
  static const MethodChannel _channel = MethodChannel('com.nethers.gc/voice_background');

  static Future<void> start() async {
    if (!WebRTC.platformIsAndroid) return;
    try {
      await _channel.invokeMethod<void>('start');
    } catch (_) {}
  }

  static Future<void> stop() async {
    if (!WebRTC.platformIsAndroid) return;
    try {
      await _channel.invokeMethod<void>('stop');
    } catch (_) {}
  }
}
