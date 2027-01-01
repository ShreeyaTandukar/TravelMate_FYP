
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://10.0.2.2:8000';

  final FlutterSecureStorage storage =
      const FlutterSecureStorage();

  // GET request with automatic token refresh
  Future<http.Response> get(String endpoint) async {
    return _sendRequest(
      method: 'GET',
      endpoint: endpoint,
    );
  }

  // POST request with automatic token refresh
  Future<http.Response> post(
    String endpoint, {
    required Map<String, dynamic> body,
  }) async {
    return _sendRequest(
      method: 'POST',
      endpoint: endpoint,
      body: body,
    );
  }

  // Send request and retry once if access token expires
  Future<http.Response> _sendRequest({
    required String method,
    required String endpoint,
    Map<String, dynamic>? body,
  }) async {
    String? accessToken =
        await storage.read(key: 'access_token');

    if (accessToken == null) {
      throw Exception('Please log in to continue.');
    }

    Future<http.Response> send(String token) async {
      final url = Uri.parse('$baseUrl$endpoint');

      final headers = {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      };

      if (method == 'GET') {
        return http.get(url, headers: headers);
      }

      return http.post(
        url,
        headers: headers,
        body: jsonEncode(body),
      );
    }

    // First request
    http.Response response = await send(accessToken);

    // If access token expired, refresh it
    if (response.statusCode == 401) {
      final refreshed = await refreshAccessToken();

      if (!refreshed) {
        await clearSession();

        throw Exception(
          'Session expired. Please log in again.',
        );
      }

      accessToken = await storage.read(
        key: 'access_token',
      );

      if (accessToken == null) {
        await clearSession();

        throw Exception(
          'Unable to retrieve access token.',
        );
      }

      // Retry original request only once
      response = await send(accessToken);
    }

    return response;
  }

  // Refresh access token using existing backend endpoint
  Future<bool> refreshAccessToken() async {
    final refreshToken =
        await storage.read(key: 'refresh_token');

    if (refreshToken == null) {
      return false;
    }

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/refresh'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'refresh_token': refreshToken,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['access_token'] == null) {
          return false;
        }

        await storage.write(
          key: 'access_token',
          value: data['access_token'].toString(),
        );

        return true;
      }

      return false;
    } catch (e) {
      return false;
    }
  }

  // Clear TravelMate authentication data
  Future<void> clearSession() async {
    await storage.delete(key: 'access_token');
    await storage.delete(key: 'refresh_token');
    await storage.delete(key: 'user_id');
    await storage.delete(key: 'user_role');
  }
}
