import 'dart:convert';
import 'package:http/http.dart' as http;

class OpenRouterService {
  static const String apiUrl = 'https://openrouter.ai/api/v1/chat/completions';
  static const String apiKey = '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'; // Replace with your key

  static Future<String> sendMessage(String userMessage) async {
    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiKey',
        },
        body: jsonEncode({
          "model": "openrouter/auto",
          "max_tokens": 512,
          "messages": [
            {
              "role": "system",
              "content": "You are a helpful health assistant."
            },
            {
              "role": "user",
              "content": userMessage,
            },
          ]
        }),
      );

      // ✅ Debugging logs
      print('Status: ${response.statusCode}');
      print('Response: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'].toString().trim();
      } else {
        return "❌ Error: ${jsonDecode(response.body)['error']['message']}";
      }
    } catch (e) {
      return "❌ Something went wrong: $e";
    }
  }
}
