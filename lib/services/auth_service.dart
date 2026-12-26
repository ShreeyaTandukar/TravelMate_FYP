
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class AuthService {
  // Android emulator connection to FastAPI
  static const String baseUrl = 'http://10.0.2.2:8000';

  // Secure storage
  final FlutterSecureStorage storage =
      const FlutterSecureStorage();

  // Save tokens and user details
  Future<void> saveTokens(Map<String, dynamic> data) async {
    final accessToken = data['access_token'];
    final refreshToken = data['refresh_token'];
    final user = data['user'];

    if (accessToken != null) {
      await storage.write(
        key: 'access_token',
        value: accessToken.toString(),
      );
    }

    if (refreshToken != null) {
      await storage.write(
        key: 'refresh_token',
        value: refreshToken.toString(),
      );
    }

    if (user != null) {
      if (user['id'] != null) {
        await storage.write(
          key: 'user_id',
          value: user['id'].toString(),
        );
      }

      if (user['role'] != null) {
        await storage.write(
          key: 'user_role',
          value: user['role'].toString(),
        );
      }
    }
  }

  // Registration
  Future<Map<String, dynamic>> register({
    required String fullName,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    final url = Uri.parse('$baseUrl/auth/register');

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'full_name': fullName,
        'email': email,
        'password': password,
        'confirm_password': confirmPassword,
      }),
    );

    final userResponse = jsonDecode(response.body);

    if (response.statusCode == 200 ||
        response.statusCode == 201) {
      return userResponse;
    }

    throw Exception(
      userResponse['detail'] ?? 'Registration failed',
    );
  }

  // Customer login
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final url = Uri.parse('$baseUrl/auth/login');

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    final userResponse = jsonDecode(response.body);

    if (response.statusCode == 200) {
      await saveTokens(userResponse);
      return userResponse;
    }

    throw Exception(
      userResponse['detail'] ?? 'Login failed',
    );
  }

  // Get saved access token
  Future<String?> getAccessToken() async {
    return await storage.read(key: 'access_token');
  }

  // Get saved refresh token
  Future<String?> getRefreshToken() async {
    return await storage.read(key: 'refresh_token');
  }

  // Refresh access token
  Future<bool> refreshAccessToken() async {
    final refreshToken = await getRefreshToken();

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

        if (data['refresh_token'] != null) {
          await storage.write(
            key: 'refresh_token',
            value: data['refresh_token'].toString(),
          );
        }

        return true;
      }

      return false;
    } catch (e) {
      return false;
    }
  }

  // Check saved session
  Future<bool> checkSession() async {
    final refreshToken = await getRefreshToken();

    if (refreshToken == null) {
      return false;
    }

    return await refreshAccessToken();
  }

  // Logout
  Future<void> logout() async {
    await storage.deleteAll();
  }

  // Save customer trip preferences
  Future<Map<String, dynamic>> saveTripPreferences({
    required String tripType,
    required String budget,
    required String duration,
    required String travelWith,
    required String season,
  }) async {
    String? accessToken = await getAccessToken();

    if (accessToken == null) {
      throw Exception('Please log in to save your trip preferences.');
    }

    Future<http.Response> sendRequest(String token) {
      return http.post(
        Uri.parse('$baseUrl/trip-preferences/'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'trip_type': tripType,
          'budget': budget,
          'duration': duration,
          'travel_with': travelWith,
          'season': season,
        }),
      );
    }

    http.Response response = await sendRequest(accessToken);

    if (response.statusCode == 401) {
      final refreshed = await refreshAccessToken();

      if (!refreshed) {
        throw Exception('Session expired. Please log in again.');
      }

      accessToken = await getAccessToken();

      if (accessToken == null) {
        throw Exception('Unable to retrieve access token.');
      }

      response = await sendRequest(accessToken);
    }

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 ||
        response.statusCode == 201) {
      return data;
    }

    throw Exception(
      data['detail'] ?? 'Failed to save trip preferences.',
    );
  }

  // HOTEL ADMIN REGISTRATION
  Future<Map<String, dynamic>> registerHotelAdmin({
    required String fullName,
    required String email,
    required String password,
    required String confirmPassword,
    required int accommodationId,
    required String contactNumber,
    required String verificationDetails,
  }) async {
    final url = Uri.parse('$baseUrl/auth/register/hotel-admin');

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'full_name': fullName,
        'email': email,
        'password': password,
        'confirm_password': confirmPassword,
        'accommodation_id': accommodationId,
        'contact_number': contactNumber,
        'verification_details': verificationDetails,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 ||
        response.statusCode == 201) {
      return data;
    }

    throw Exception(
      data['detail'] ?? 'Hotel Admin registration failed.',
    );
  }

  // HOTEL RECEPTIONIST REGISTRATION
  Future<Map<String, dynamic>> registerReceptionist({
    required String fullName,
    required String email,
    required String password,
    required String confirmPassword,
    required int accommodationId,
    required String contactNumber,
  }) async {
    final url = Uri.parse('$baseUrl/auth/register/receptionist');

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'full_name': fullName,
        'email': email,
        'password': password,
        'confirm_password': confirmPassword,
        'accommodation_id': accommodationId,
        'contact_number': contactNumber,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 ||
        response.statusCode == 201) {
      return data;
    }

    throw Exception(
      data['detail'] ?? 'Receptionist registration failed.',
    );
  }

  // FORGOT PASSWORD: Send OTP to email
  Future<Map<String, dynamic>> forgotPassword({
    required String email,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/forgot-password'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'email': email,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return data;
    }

    throw Exception(
      data['detail'] ?? 'Unable to process password recovery.',
    );
  }

  // VERIFY OTP
  Future<Map<String, dynamic>> verifyResetOTP({
    required String email,
    required String opt,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/verify-reset-otp'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'email': email,
        'opt': opt,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return data;
    }

    throw Exception(
      data['detail'] ?? 'OTP verification failed.',
    );
  }

  // RESET PASSWORD
  Future<Map<String, dynamic>> resetPassword({
    required String email,
    required String opt,
    required String newPassword,
    required String confirmPassword,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/reset-password'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'email': email,
        'opt': opt,
        'new_password': newPassword,
        'confirm_password': confirmPassword,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return data;
    }

    throw Exception(
      data['detail'] ?? 'Password reset failed.',
    );
  }
}
