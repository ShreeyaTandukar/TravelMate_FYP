import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class AuthService {
  //android emulator connection to fastapi
  static const String baseUrl = 'http://10.0.2.2:8000';

  //secure storage
  final FlutterSecureStorage storage = const FlutterSecureStorage();
  //save tokens
  Future<void> saveTokens(Map<String, dynamic>data)async{
    await storage.write(
      key: 'refrsh_token',
      value: data['refresh_token'],
    );
    //save user details
    await storage.write(
      key:'user_id',
      value: data['user']['id'].toString(),
    );
    await storage.write(
      key:'user_role',
      value:data['user']['role'],
    );
  }

  //registration
  Future<Map<String,dynamic>> register({
    required String fullName,
    required String email,
    required String password,
    required String confirmPassword,
  }) async{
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
    if(response.statusCode == 200 || response.statusCode == 201){
      return userResponse;
    }
    throw Exception(
      userResponse['detail']?? 'Registration failed');
  }

  //Coustomer login
  Future<Map<String,dynamic>> login({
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
    if(response.statusCode==200){
      return userResponse;
    }
    throw Exception(
      userResponse['detail']??'login failed'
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

        await storage.write(
          key: 'access_token',
          value: data['access_token'],
        );

        return true;
      }

      return false;

    } catch (e) {
      return false;
    }
  }

  // Check saved session
  Future<bool> checkSession() async {

    final accessToken = await getAccessToken();

    if (accessToken == null) {
      return false;
    }

    // Try refreshing the access token.
    // This also works if the access token has expired.
    return await refreshAccessToken();
  }

  // Logout
  Future<void> logout() async {
    await storage.deleteAll();
  }
}