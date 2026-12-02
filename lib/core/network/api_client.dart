import 'dart:async';

/// Abstract contract for network API requests.
/// Can be implemented using `http`, `dio`, or custom client.
abstract class ApiClient {
  Future<Map<String, dynamic>> get(
    String endpoint, {
    Map<String, String>? headers,
    Map<String, dynamic>? queryParameters,
  });

  Future<Map<String, dynamic>> post(
    String endpoint, {
    Map<String, dynamic>? data,
    Map<String, String>? headers,
  });

  Future<Map<String, dynamic>> put(
    String endpoint, {
    Map<String, dynamic>? data,
    Map<String, String>? headers,
  });

  Future<void> delete(
    String endpoint, {
    Map<String, String>? headers,
  });
}
