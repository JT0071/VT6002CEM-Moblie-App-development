
import 'dart:convert';
import 'package:http/http.dart' as http;

class GeminiService {
  static const String _apiKey = 'AIzaSyCU-y022t7BbFZi7n25sYFAD72I8slNHQs';

  static const String _model = 'gemini-2.5-flash';

  static Future<String> askGemini(String prompt) async {
    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/$_model:generateContent?key=$_apiKey',
    );

    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'contents': [
          {
            'parts': [
              {'text': prompt}
            ]
          }
        ]
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Gemini API error: ${response.body}');
    }

    final data = jsonDecode(response.body);
    return data['candidates']?[0]?['content']?['parts']?[0]?['text'] ??
        'No response from Gemini.';
  }


  static Future<String> askGeminiWithImage({
  required String prompt,
  required List<int> imageBytes,
  String mimeType = 'image/jpeg',
}) async {
  final uri = Uri.parse(
    'https://generativelanguage.googleapis.com/v1beta/models/$_model:generateContent?key=$_apiKey',
  );

  final response = await http.post(
    uri,
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({
      'contents': [
        {
          'parts': [
            {'text': prompt},
            {
              'inline_data': {
                'mime_type': mimeType,
                'data': base64Encode(imageBytes),
              }
            }
          ]
        }
      ]
    }),
  );

  if (response.statusCode != 200) {
    throw Exception('Gemini image API error: ${response.body}');
  }

  final data = jsonDecode(response.body);
  return data['candidates']?[0]?['content']?['parts']?[0]?['text'] ??
      'No response from Gemini.';
}


}
