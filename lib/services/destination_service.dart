import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/destination_model.dart';

class DestinationService {
  static const String baseUrl = 'http://10.0.2.2:8000';

  Future<List<Destination>> getDestinations() async{
    try{
      final response = await http.get(
        Uri.parse('$baseUrl/destinations'),
        headers: {
          'Accept': 'application/json',
        },
      );
      if(response.statusCode == 200){
        final List<dynamic> data = jsonDecode(response.body);

        return data.map((item) => Destination.fromJson(item)).toList();
      }
      else {
        throw Exception('Failed to load destinations: ${response.statusCode}',);
      }
    }catch(e){
      throw Exception('Could not connect to the server: $e');
    }
  }
}