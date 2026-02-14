import 'dart:convert';
import 'package:http/http.dart' as http;

class FactsApiService {
  static const _base = 'https://uselessfacts.jsph.pl/api/v2/facts';

  Future<String> fetchRandomFact() async {
    final uri = Uri.parse('$_base/random?language=en');
    final response = await http.get(uri);
    if (response.statusCode != 200) {
      throw Exception('ahh: ${response.statusCode}');
    }
    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final text = json['text'] as String?;
    if (text == null || text.isEmpty) throw Exception('ahh emti');
    return text;
  }

  Future<String> fetchFactOfTheDay() async {
    final uri = Uri.parse('$_base/today?language=en');
    final response = await http.get(uri);
    if (response.statusCode != 200) {
      throw Exception('ahh error: ${response.statusCode}');
    }
    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final text = json['text'] as String?;
    if (text == null || text.isEmpty) throw Exception('ahh emti');
    return text;
  }
}
