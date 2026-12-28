import 'dart:convert';

import 'package:http/http.dart' as http;

class AuthApi {
  const AuthApi({required this.serverUrl, http.Client? httpClient}) : _http = httpClient;

  final String serverUrl;
  final http.Client? _http;

  http.Client get _client => _http ?? http.Client();

  Future<void> requestOtp({required String email}) async {
    final uri = Uri.parse('$serverUrl/api/login');
    final res = await _client.post(
      uri,
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email}),
    );

    final body = _decodeBody(res.bodyBytes);
    if (res.statusCode >= 200 && res.statusCode < 300) return;
    throw StateError(_extractError(body) ?? 'Login failed (${res.statusCode})');
  }

  Future<({String email, String name})> verifyOtp({required String email, required String code}) async {
    final uri = Uri.parse('$serverUrl/api/verify');
    final res = await _client.post(
      uri,
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'code': code}),
    );

    final body = _decodeBody(res.bodyBytes);
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw StateError(_extractError(body) ?? 'Verify failed (${res.statusCode})');
    }

    final success = body['success'] == true;
    if (!success) throw StateError(_extractError(body) ?? 'Verify failed');

    final user = body['user'];
    if (user is! Map) throw StateError('Invalid verify response: missing user');

    final e = user['email']?.toString().trim() ?? '';
    final n = user['name']?.toString().trim() ?? '';
    if (e.isEmpty) throw StateError('Invalid verify response: missing email');

    return (email: e, name: n.isEmpty ? e.split('@').first : n);
  }

  Map<String, dynamic> _decodeBody(List<int> bytes) {
    try {
      final decoded = utf8.decode(bytes);
      final parsed = jsonDecode(decoded);
      if (parsed is Map) return parsed.cast<String, dynamic>();
      return <String, dynamic>{'data': parsed};
    } catch (_) {
      return <String, dynamic>{};
    }
  }

  String? _extractError(Map<String, dynamic> body) {
    final err = body['error'];
    if (err == null) return null;
    return err.toString();
  }
}
