import 'dart:convert';
import 'package:http/http.dart' as http;

class AuthService {
  //android emulator connection to fastapi
  static const String baseUrl = 'http://10.0.2.2:8000';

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
}