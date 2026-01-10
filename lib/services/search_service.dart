import 'dart:convert';
import 'package:http/http.dart' as http;

class SearchService {
  static const String baseUrl = 'http://4tek.tn/v1/search/suggest';

  Future<List<dynamic>> suggest(String query) async {
    if (query.trim().isEmpty) return [];

    final url = Uri.parse('$baseUrl?q=$query&limit=8');

    final res = await http.get(url);

    if (res.statusCode != 200) return [];

    return jsonDecode(res.body);
  }


}
