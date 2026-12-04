import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

class ChatService {
  String get baseUrl =>
      dotenv.env['BASE_URL'] ?? 'http://localhost:8000/index.php';
  String get apiKey => dotenv.env['API_KEY'] ?? 'qna-st407';

  Future<String> getBotResponse(String userMessage) async {
    final encodedInput = Uri.encodeComponent(userMessage);
    final url = Uri.parse('$baseUrl?key=$apiKey&input=$encodedInput');

    try {
      final response = await http.get(url);
      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['message'] == 'OK') {
        return data['response'].toString();
      }
      return 'Error ${response.statusCode}: ${data['message']}';
    } catch (e) {
      return 'Gagal terhubung ke server: $e';
    }
  }
}
