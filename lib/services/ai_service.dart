import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class AIService {
  static String get _groqApiKey => dotenv.env['GROQ_API_KEY'] ?? '';
  static const String _groqEndpoint = 'https://api.groq.com/openai/v1/chat/completions';
  static const String _model = 'llama-3.1-8b-instant';

  /// Sends the chat history to Groq API with the system prompt and returns the assistant's reply.
  Future<String> getChatResponse(List<Map<String, String>> chatHistory, String systemPrompt) async {
    try {
      final messages = [
        {'role': 'system', 'content': systemPrompt},
        ...chatHistory,
      ];

      print("ForgeAI: Requesting completions from Groq using API key: '${_groqApiKey.isNotEmpty ? 'LOADED' : 'EMPTY'}'");
      final response = await http.post(
        Uri.parse(_groqEndpoint),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_groqApiKey',
        },
        body: jsonEncode({
          'model': _model,
          'messages': messages,
          'temperature': 0.6,
          'max_tokens': 1024,
        }),
      );

      print("ForgeAI: Status Code ${response.statusCode}");
      print("ForgeAI: Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final reply = data['choices'][0]['message']['content'] as String;
        return reply.trim();
      } else {
        return 'Connection error (${response.statusCode}). Please check your internet connection or try again later.';
      }
    } catch (e) {
      return 'Failed to reach AI Coach. Exception: $e';
    }
  }
}
