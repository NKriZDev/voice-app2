import 'dart:async';

import 'package:socket_io_client/socket_io_client.dart' as io;

typedef JsonMap = Map<String, dynamic>;

class ChatServerClient {
  ChatServerClient({required this.serverUrl});

  final String serverUrl;

  io.Socket? _socket;

  bool get isConnected => _socket?.connected ?? false;
  String? get socketId => _socket?.id;

  void Function()? onConnect;
  void Function(String reason)? onDisconnect;
  void Function(Object error)? onConnectError;
  void Function(List<String> channels)? onChannelsList;
  void Function(JsonMap message)? onNewMessage;
  void Function(List<JsonMap> users)? onVoiceUsersList;
  void Function(JsonMap user)? onUserJoinedVoice;
  void Function(String socketId)? onUserLeftVoice;

  void Function(String socketId)? onConnectionSuccess;
  void Function(String producerId, String socketId)? onNewProducer;
  void Function(String remoteProducerId)? onProducerClosed;

  void connect() {
    final existing = _socket;
    if (existing != null) {
      if (!existing.connected) existing.connect();
      return;
    }

    final socket = io.io(
      serverUrl,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .enableReconnection()
          .setReconnectionAttempts(5)
          .setTimeout(10000)
          .build(),
    );

    _socket = socket;

    socket.onConnect((_) => onConnect?.call());
    socket.onDisconnect((reason) => onDisconnect?.call(reason?.toString() ?? 'disconnect'));
    socket.onConnectError((err) => onConnectError?.call(err ?? Exception('connect_error')));
    socket.onError((err) => onConnectError?.call(err ?? Exception('socket_error')));

    socket.on('channels-list', (data) {
      if (data is List) {
        onChannelsList?.call(data.map((e) => e.toString()).toList(growable: false));
      }
    });

    socket.on('new-message', (data) {
      if (data is Map) onNewMessage?.call(data.cast<String, dynamic>());
    });

    socket.on('voice-users-list', (data) {
      if (data is List) {
        onVoiceUsersList?.call(
          data.whereType<Map>().map((e) => e.cast<String, dynamic>()).toList(growable: false),
        );
      }
    });

    socket.on('user-joined-voice', (data) {
      if (data is Map) onUserJoinedVoice?.call(data.cast<String, dynamic>());
    });

    socket.on('user-left-voice', (data) {
      if (data != null) onUserLeftVoice?.call(data.toString());
    });

    socket.on('connection-success', (data) {
      if (data is Map) {
        final sid = data['socketId']?.toString();
        if (sid != null && sid.isNotEmpty) onConnectionSuccess?.call(sid);
      }
    });

    socket.on('new-producer', (data) {
      if (data is Map) {
        final producerId = data['producerId']?.toString();
        final socketId = data['socketId']?.toString();
        if (producerId != null && socketId != null) onNewProducer?.call(producerId, socketId);
      }
    });

    socket.on('producer-closed', (data) {
      if (data is Map) {
        final remoteProducerId = data['remoteProducerId']?.toString();
        if (remoteProducerId != null) onProducerClosed?.call(remoteProducerId);
      }
    });

    socket.connect();
  }

  void reconnect() => connect();

  void dispose() {
    final socket = _socket;
    _socket = null;
    if (socket == null) return;
    socket.dispose();
  }

  void emitLogin({required String id, required String name, String? email, String? avatarColor}) {
    _socket?.emit('login', {
      'id': id,
      'name': name,
      if (email != null) 'email': email,
      if (avatarColor != null) 'avatarColor': avatarColor,
    });
  }

  void joinTextChannel(String channel) {
    _socket?.emit('join-text-channel', channel);
  }

  void sendMessage(JsonMap payload) {
    _socket?.emit('send-message', payload);
  }

  void joinVoice({required String channelName, required String peerId}) {
    _socket?.emit('join-voice', {'channelName': channelName, 'peerId': peerId});
  }

  void leaveVoice() {
    _socket?.emit('leave-voice');
  }

  Future<JsonMap> getRtpCapabilities() async {
    final socket = _socket;
    if (socket == null) throw StateError('Socket not connected');

    final completer = Completer<JsonMap>();
    socket.emitWithAck(
      'getRtpCapabilities',
      null,
      ack: (dynamic data) {
        if (data is Map) {
          final map = data.cast<String, dynamic>();
          final err = map['error'];
          if (err != null) {
            completer.completeError(StateError('getRtpCapabilities error: $err'));
          } else {
            completer.complete(map);
          }
        } else {
          completer.completeError(StateError('Unexpected RTP capabilities: $data'));
        }
      },
    );
    return completer.future;
  }

  Future<JsonMap> createWebRtcTransport({required bool sender}) async {
    final socket = _socket;
    if (socket == null) throw StateError('Socket not connected');

    final completer = Completer<JsonMap>();
    socket.emitWithAck(
      'createWebRtcTransport',
      {'sender': sender},
      ack: (dynamic data) {
        if (data is Map) {
          final err = data['error'];
          if (err != null) {
            completer.completeError(StateError('createWebRtcTransport error: $err'));
            return;
          }
          final params = (data['params'] is Map) ? (data['params'] as Map).cast<String, dynamic>() : null;
          if (params == null) {
            completer.completeError(StateError('Unexpected transport response: $data'));
            return;
          }
          completer.complete(params);
        } else {
          completer.completeError(StateError('Unexpected transport response: $data'));
        }
      },
    );
    return completer.future;
  }

  void transportConnect({required String transportId, required JsonMap dtlsParameters}) {
    _socket?.emit('transport-connect', {
      'transportId': transportId,
      'dtlsParameters': dtlsParameters,
    });
  }

  void transportRecvConnect({required String transportId, required JsonMap dtlsParameters}) {
    _socket?.emit('transport-recv-connect', {
      'transportId': transportId,
      'dtlsParameters': dtlsParameters,
    });
  }

  Future<String> transportProduce({
    required String transportId,
    required String kind,
    required JsonMap rtpParameters,
    JsonMap? appData,
  }) async {
    final socket = _socket;
    if (socket == null) throw StateError('Socket not connected');

    final completer = Completer<String>();
    socket.emitWithAck(
      'transport-produce',
      {
        'transportId': transportId,
        'kind': kind,
        'rtpParameters': rtpParameters,
        if (appData != null) 'appData': appData,
      },
      ack: (dynamic data) {
        if (data is Map) {
          final err = data['error'];
          if (err != null) {
            completer.completeError(StateError('transport-produce error: $err'));
            return;
          }
          final id = data['id']?.toString();
          if (id != null && id.isNotEmpty) {
            completer.complete(id);
          } else {
            completer.completeError(StateError('Unexpected produce response: $data'));
          }
        } else {
          completer.completeError(StateError('Unexpected produce response: $data'));
        }
      },
    );
    return completer.future;
  }

  Future<List<String>> getProducers() async {
    final socket = _socket;
    if (socket == null) throw StateError('Socket not connected');

    final completer = Completer<List<String>>();
    socket.emitWithAck(
      'getProducers',
      null,
      ack: (dynamic data) {
        if (data is List) {
          final ids = <String>[];
          for (final e in data) {
            if (e is Map) {
              final pid = e['producerId']?.toString() ?? e['id']?.toString();
              if (pid != null && pid.isNotEmpty) ids.add(pid);
            } else if (e != null) {
              ids.add(e.toString());
            }
          }
          completer.complete(ids);
          return;
        }
        completer.completeError(StateError('Unexpected producers: $data'));
      },
    );
    return completer.future;
  }

  Future<JsonMap> consume({
    required JsonMap rtpCapabilities,
    required String remoteProducerId,
    required String transportId,
  }) async {
    final socket = _socket;
    if (socket == null) throw StateError('Socket not connected');

    final completer = Completer<JsonMap>();
    socket.emitWithAck(
      'consume',
      {
        'rtpCapabilities': rtpCapabilities,
        'remoteProducerId': remoteProducerId,
        'transportId': transportId,
      },
      ack: (dynamic data) {
        if (data is Map) {
          final err = data['error'];
          if (err != null) {
            completer.completeError(StateError('consume error: $err'));
            return;
          }
          final params = (data['params'] is Map) ? (data['params'] as Map).cast<String, dynamic>() : null;
          if (params == null) {
            completer.completeError(StateError('Unexpected consume response: $data'));
            return;
          }
          completer.complete(params);
        } else {
          completer.completeError(StateError('Unexpected consume response: $data'));
        }
      },
    );
    return completer.future;
  }

  void consumerResume({required String consumerId}) {
    _socket?.emit('consumer-resume', {'consumerId': consumerId});
  }
}
