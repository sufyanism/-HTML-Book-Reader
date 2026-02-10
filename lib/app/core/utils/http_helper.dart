import 'dart:async';
import 'package:http/http.dart' as http;

class HttpHelper {
  /// Performs a GET request with retries and timeout
  static Future<http.Response> get(
      Uri uri, {
        Map<String, String>? headers,
        int retries = 3,
        Duration timeout = const Duration(seconds: 10),
        Duration backoff = const Duration(seconds: 1),
      }) async {
    late http.Response response;

    for (int attempt = 0; attempt < retries; attempt++) {
      try {
        response = await http.get(uri, headers: headers).timeout(timeout);
        return response;
      } on TimeoutException catch (_) {
        if (attempt == retries - 1) rethrow;
      } catch (_) {
        if (attempt == retries - 1) rethrow;
      }

      // Exponential backoff delay before retry
      await Future.delayed(backoff * (attempt + 1));
    }

    throw Exception("Network request failed after $retries retries");
  }
}
