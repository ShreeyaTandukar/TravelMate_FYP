import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather_model.dart';

class WeatherService {
  static const String baseUrl = 'http://10.0.2.2:8000';

  Future<WeatherModel> getDestinationWeather(
    int destinationId,
  ) async {
    try{
      final response = await http.get(
        Uri.parse(
          '$baseUrl/weather/destinations/$destinationId',
        ),
        headers: {
          'Accept': 'application/json',
        },
      );
      if(response.statusCode == 200){
        final Map<String, dynamic> data = jsonDecode(response.body);
        return WeatherModel.fromJson(data);
      } else{
        throw Exception(
          'Failed to load weather: ' '${response.statusCode} - ${response.body}'
        );
      }
    } catch (e){
      throw Exception("Could not load destination weather: $e");
    }
  }
}