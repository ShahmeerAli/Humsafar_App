import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http; import 'consts.dart';

class LlmService {
  static Future<bool> checkContentSafety(String message) async {
    try {
      final uri = Uri.parse('$baseUrl/moderate')
          .replace(queryParameters: {'message': message});

      final response = await http.get(uri);

      if (response.statusCode != 200) {
        return true;
      }

      final body = jsonDecode(response.body);

      final result = body['result'];

      return result == "Ok";
    } catch (e) {
      return true;
    }
  }
}
