import 'dart:convert';
import 'package:http/http.dart' as http;

// models
import 'package:cake_it_app/src/data/models/cake.dart';

class CakeRepository {
  static const String _cakeListUrl =
      'https://gist.githubusercontent.com/hart88/79a65d27f52cbb74db7df1d200c4212b/raw/ebf57198c7490e42581508f4f40da88b16d784ba/cakeList';

  Future<List<Cake>> fetchCakes() async {
    final response = await http.get(Uri.parse(_cakeListUrl));

    if (response.statusCode == 200) {
      final List<dynamic> cakeJsonList = json.decode(response.body);
      return cakeJsonList
          .map((json) => Cake.fromJson(json as Map<String, dynamic>))
          .toList();
    } else {
      throw Exception("Failed to load cakes (HTTP ${response.statusCode})");
    }
  }
}
