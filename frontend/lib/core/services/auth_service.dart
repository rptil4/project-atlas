import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_client.dart';

class AuthService {
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) => _authenticate('/auth/login', {'email': email.trim(), 'password': password});

  Future<Map<String, dynamic>> register({
    required String email,
    required String displayName,
    required String password,
  }) => _authenticate('/auth/register', {
        'email': email.trim(),
        'displayName': displayName.trim(),
        'password': password,
      });

  Future<Map<String, dynamic>> _authenticate(
    String path,
    Map<String, dynamic> payload,
  ) async {
    late final http.Response response;
    try {
      response = await http
          .post(
            Uri.parse('${ApiClient.baseUrl}$path'),
            headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 20));
    } on http.ClientException {
      throw Exception('Could not reach Shiru. Check your internet connection and try again.');
    } on FormatException {
      throw Exception('The server returned an unreadable response. Please try again later.');
    } catch (error) {
      if (error.toString().contains('TimeoutException')) {
        throw Exception('The server took too long to respond. Please try again.');
      }
      rethrow;
    }

    if (response.statusCode != 200 && response.statusCode != 201) {
      final serverMessage = _readServerMessage(response.body);
      if (response.statusCode == 401 && path.endsWith('/login')) {
        throw Exception('Email or password is incorrect. Please check your details and try again.');
      }
      if (response.statusCode == 409 && path.endsWith('/register')) {
        throw Exception('An account with this email already exists. Please sign in instead.');
      }
      if (serverMessage != null && serverMessage.isNotEmpty) {
        throw Exception(serverMessage);
      }
      if (response.statusCode >= 500) {
        throw Exception('Shiru is temporarily unavailable. Please try again in a moment.');
      }
      throw Exception('Request failed (HTTP ${response.statusCode}). Please check your details and try again.');
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw Exception('The server returned an unexpected sign-in response. Please try again later.');
    }
    final token = decoded['accessToken'] as String?;
    if (token == null || token.isEmpty) {
      throw Exception('The server did not return a sign-in token. Please try again later.');
    }
    await ApiClient.saveToken(token);
    return decoded;
  }

  String? _readServerMessage(String body) {
    if (body.isEmpty) return null;
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map) {
        for (final key in ['detail', 'message', 'error', 'title']) {
          final value = decoded[key];
          if (value is String && value.trim().isNotEmpty) return value.trim();
        }
      }
    } catch (_) {
      // Ignore non-JSON error bodies; the HTTP status still gives us context.
    }
    return null;
  }

  Future<void> logout() => ApiClient.clearToken();
  Future<bool> hasSession() async => (await ApiClient.readToken())?.isNotEmpty ?? false;
}
