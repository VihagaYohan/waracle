import 'dart:io';
import 'package:http/http.dart' as http;

// exceptions
import '../errors/exceptions.dart';

class AppHttpClient {
  final http.Client _client;

  AppHttpClient({http.Client? client}) : _client = client ?? http.Client();

  Future<http.Response> get(Uri uri) async {
    try {
      return await _client.get(uri);
    } on SocketException {
      throw const NetworkException();
    }
  }
}
