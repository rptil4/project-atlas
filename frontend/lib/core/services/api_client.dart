import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

/// Shared authenticated HTTP client. The bearer token is kept in OS-backed
/// secure storage and is never supplied by a caller or stored in preferences.
class ApiClient {
  static const String baseUrl = String.fromEnvironment(
    'ATLAS_API_BASE_URL',
    defaultValue: 'https://project-atlas-production-e3926e7b.up.railway.app/api/v1',
  );
  static const FlutterSecureStorage _storage = FlutterSecureStorage();
  static const String tokenKey = 'atlas_access_token';

  static Future<Map<String, String>> _headers(
    Map<String, String>? supplied,
  ) async {
    final headers = <String, String>{...?supplied};
    final token = await _storage.read(key: tokenKey);
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  static Future<http.Response> get(Uri uri, {Map<String, String>? headers}) async =>
      http.get(uri, headers: await _headers(headers));

  static Future<http.Response> post(
    Uri uri, {Map<String, String>? headers, Object? body}
  ) async => http.post(uri, headers: await _headers(headers), body: body);

  static Future<http.Response> put(
    Uri uri, {Map<String, String>? headers, Object? body}
  ) async => http.put(uri, headers: await _headers(headers), body: body);

  static Future<http.Response> delete(Uri uri, {Map<String, String>? headers}) async =>
      http.delete(uri, headers: await _headers(headers));

  static Future<void> clearToken() => _storage.delete(key: tokenKey);
  static Future<String?> readToken() => _storage.read(key: tokenKey);
  static Future<void> saveToken(String token) => _storage.write(key: tokenKey, value: token);
}