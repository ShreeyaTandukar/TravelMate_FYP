import 'dart:convert';

import 'api_service.dart';
class ChatbotService{
  final ApiService apiService = ApiService();
  //send a message to a Gemini
  Future<Map<String,dynamic>> sendMessage({
    required String message,
    int? conversationId,
  }) async{
    final response = await apiService.post(
      '/chatbot/chat',
      body:{
        'message': message,
        'conversation_id': conversationId,
      },
    );
    final data = jsonDecode(response.body);
    if(response.statusCode == 200 || response.statusCode == 201){
      return data;
    }
    throw Exception(
      data['detail'] ?? 'Unable to send message.',
    );
  }
  // get all customer conservations
  Future<List<dynamic>> getConversation() async{
    final response = await apiService.get('/chatbot/conversation');
    final data = jsonDecode(response.body);
    if(response.statusCode == 200){
      return data as List<dynamic>;
    }
    throw Exception(
      data['detail'] ?? 'Unable to load conversations.',
    );
  }
  //get a conversation with its messages
  Future<Map<String, dynamic>> getConversationHistory(
    int conversationId,
  ) async {
    final response = await apiService.get(
      '/chatbot/conversation/$conversationId',
    );
    final data = jsonDecode(response.body);
    if(response.statusCode == 200){
      return data;
    }
    throw Exception(
      data['detail'] ?? 'Unable to load conversation history.',
    );
  }
}