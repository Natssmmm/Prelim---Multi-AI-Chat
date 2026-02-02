import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/chat_message.dart';

class GeminiService {
  static const String apiKey = '';
  static const String apiUrl =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent';

  static List<Map<String, dynamic>> _formatMessages(
      List<ChatMessage> messages) {
    return messages.map((msg) {
      return {
        'role': msg.role,
        'parts': [{'text': msg.text}],
      };
    }).toList();
  }

  /// Sends a message for a specific persona
  static Future<String> sendMultiTurnMessage(
      List<ChatMessage> conversationHistory,
      {required String persona}) async {

    if (conversationHistory.isEmpty) {
      return "I can only answer questions related to my assigned domain.";
    }

    // System prompt enforces strict domain but allows greetings/small talk
    final systemPrompt = '''
You are a virtual assistant specialized ONLY in your domain: $persona.
RULES:
1. Answer everything related to your domain.
2. For greetings or small talk, respond appropriately.
3. If the user asks something outside your domain, reply EXACTLY:
"I can only answer questions related to my assigned domain."
4. Keep answers concise and friendly.
''';

    try {
      final response = await http.post(
        Uri.parse('$apiUrl?key=$apiKey'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': _formatMessages(conversationHistory),
          'system_instruction': {'parts': [{'text': systemPrompt}]},
          'generationConfig': {
            'temperature': 0.7,
            'topK': 1,
            'topP': 1,
            'maxOutputTokens': 2250,
          }
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final aiText = data['candidates'][0]['content']['parts'][0]['text'];
        return aiText;
      } else {
        final errorData = jsonDecode(response.body);
        final errorMessage = errorData['error']['message'] ?? 'Unknown error';
        return 'Error: ${response.statusCode} - $errorMessage';
      }
    } catch (e) {
      return 'Network Error: $e';
    }
  }
}
