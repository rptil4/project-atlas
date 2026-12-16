import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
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
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 20));
    } on http.ClientException {
      throw Exception('Could not reach Shiru. Check your internet connection and try again.');
    } on Exception catch (error) {
      if (error.toString().contains('TimeoutException')) {
        throw Exception('Shiru took too long to respond. Please try again.');
      }
      rethrow;
    }

    if (response.statusCode != 200 && response.statusCode != 201) {
      final message = _readServerMessage(response.body);
      if ((response.statusCode == 401 || response.statusCode == 403) && path.endsWith('/login')) {
        throw Exception('Email or password is incorrect, or this account is not allowed to sign in. Check your details and try again.');
      }
      if ((response.statusCode == 409 || response.statusCode == 403) && path.endsWith('/register')) {
        throw Exception('An account with this email already exists. Sign in instead.');
      }
      if (response.statusCode >= 500) {
        throw Exception('Shiru is temporarily unavailable. Please try again shortly.');
      }
      throw Exception(message ?? 'Request failed (HTTP ${response.statusCode}). Please try again.');
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map) {
      throw Exception('Shiru returned an unexpected sign-in response. Please try again.');
    }
    final data = Map<String, dynamic>.from(decoded);
    final token = data['accessToken']?.toString();
    if (token == null || token.isEmpty) {
      throw Exception('Shiru did not return a sign-in token. Please try again.');
    }

    await ApiClient.saveToken(token);
    try {
      final prefs = await SharedPreferences.getInstance();
      final accountEmail = data['email']?.toString() ?? payload['email']?.toString() ?? '';
      if (accountEmail.isNotEmpty) {
        await prefs.setString('account_email', accountEmail.trim().toLowerCase());
      }
    } catch (_) {
      // A local profile-preference failure must never invalidate a successful login.
    }
    return data;
  }

  String? _readServerMessage(String body) {
    if (body.trim().isEmpty) return null;
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map) {
        for (final key in ['detail', 'message', 'error', 'title']) {
          final value = decoded[key];
          if (value is String && value.trim().isNotEmpty) {
            return value.trim();
          }
        }
    }
    } catch (_) {
      // Fall back to the HTTP status when the server response is not JSON.
    }
    return null;
  }

  Future<void> logout() => ApiClient.clearToken();
  Future<bool> hasSession() async => (await ApiClient.readToken())?.isNotEmpty ?? false;
}