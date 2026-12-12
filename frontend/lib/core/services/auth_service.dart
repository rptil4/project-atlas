import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_client.dart';

class AuthService {
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) => _authenticate('/auth/login', {'email': email, 'password': password});

  Future<Map<String, dynamic>> register({
    required String email,
    required String displayName,
    required String password,
  }) => _authenticate('/auth/register', {
        'email': email,
        'displayName': displayName,
        'password': password,
      });

  Future<Map<String, dynamic>> _authenticate(
    String path,
    Map<String, dynamic> payload,
  ) async {
    final response = path.endsWith('/register')
        ? await http.post(Uri.parse('${ApiClient.baseUrl}$path'),
            headers: {'Content-Type': 'application/json'}, body: jsonEncode(payload))
        : await http.post(Uri.parse('${ApiClient.baseUrl}$path'),
            headers: {'Content-Type': 'application/json'}, body: jsonEncode(payload));

    if (response.statusCode != 200 && response.statusCode != 201) {
      String message = 'Unable to sign in. Check your details and try again.';
      try {
        final body = jsonDecode(response.body);
        if (body is Map && body['detail'] is String) message = body['detail'] as String;
        if (body is Map && body['message'] is String) message = body['message'] as String;
      } catch (_) {}
      throw Exception(message);
    }

    final data = Map<String, dynamic>.from(jsonDecode(response.body) as Map);
    final token = data['accessToken'] as String?;
    if (token == null || token.isEmpty) throw Exception('Server did not return an access token');
    await ApiClient.saveToken(token);
    return data;
  }

  Future<void> logout() => ApiClient.clearToken();
  Future<bool> hasSession() async => (await ApiClient.readToken())?.isNotEmpty ?? false;
}