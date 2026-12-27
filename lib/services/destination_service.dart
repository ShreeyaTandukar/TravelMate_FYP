import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:travelmate/models/destination_details_model.dart';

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
  // get complete details of one destination
  Future<DestinationDetails> getDestinatioinDetails(
    int destinationId,
  ) async {
    try {
      final response = await http.get(
        Uri.parse(
          '$baseUrl/destinations/$destinationId/details',
        ),
        headers: {
          'Accept': 'application/json',
        },
      );
      if(response.statusCode==200){
        final Map<String, dynamic> data = jsonDecode(response.body);
        return DestinationDetails.fromJson(data);
      }
      else{
        throw Exception(
          'Failed to load destination details: '
          '${response.statusCode} - ${response.body}',
        );
      }
    }catch (e){
      throw Exception(
        'Could not load destination details: $e',
      );
    }
  }
}