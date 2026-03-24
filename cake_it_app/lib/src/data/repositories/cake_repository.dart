import 'dart:convert';
import 'package:http/http.dart' as http;

// models
import 'package:cake_it_app/src/data/models/cake.dart';
// core
import 'package:cake_it_app/src/core/constants/api_constants.dart';
import 'package:cake_it_app/src/core/errors/exceptions.dart';
import 'package:cake_it_app/src/core/network/app_http_client.dart';

class CakeRepository {
  CakeRepository({AppHttpClient? client}) : _client = client ?? AppHttpClient();

  final AppHttpClient _client;

  Future<List<Cake>> fetchCakes() async {
    final response = await _client.get(Uri.parse(ApiConstants.cakeListUrl));

    if (response.statusCode == 200) {
      final List<dynamic> decoded = json.decode(response.body);
      return decoded
          .map((json) => Cake.fromJson(json as Map<String, dynamic>))
          .toList();
    }

    throw ServerException(response.statusCode);
  }
}
