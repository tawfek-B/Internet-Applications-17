import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import 'api_config.dart';
import 'token_storage.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class ApiClient {
  static Future<Map<String, String>> _headers(bool auth) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (auth) {
      final token = await TokenStorage.read();
      if (token != null) headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  static Future<Map<String, dynamic>> get(
    String path, {
    bool auth = false,
  }) async {
    return _send(
      () async => http.get(
        Uri.parse('${ApiConfig.baseUrl}$path'),
        headers: await _headers(auth),
      ),
    );
  }

  static Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
    bool auth = false,
  }) async {
    return _send(
      () async => http.post(
        Uri.parse('${ApiConfig.baseUrl}$path'),
        headers: await _headers(auth),
        body: jsonEncode(body ?? {}),
      ),
    );
  }

  static Future<Map<String, dynamic>> put(
    String path, {
    Map<String, dynamic>? body,
    bool auth = false,
  }) async {
    return _send(
      () async => http.put(
        Uri.parse('${ApiConfig.baseUrl}$path'),
        headers: await _headers(auth),
        body: jsonEncode(body ?? {}),
      ),
    );
  }

  static Future<Map<String, dynamic>> patch(
    String path, {
    Map<String, dynamic>? body,
    bool auth = false,
  }) async {
    return _send(
      () async => http.patch(
        Uri.parse('${ApiConfig.baseUrl}$path'),
        headers: await _headers(auth),
        body: jsonEncode(body ?? {}),
      ),
    );
  }

  static Future<Map<String, dynamic>> _send(
    Future<http.Response> Function() request,
  ) async {
    try {
      final response = await request().timeout(ApiConfig.timeout);

      Map<String, dynamic> data = {};
      try {
        final decoded = jsonDecode(utf8.decode(response.bodyBytes));
        if (decoded is Map<String, dynamic>) data = decoded;
      } catch (_) {
        // body was not JSON
      }

      final failedByFlag = data['success'] == false;
      final failedByStatus =
          response.statusCode < 200 || response.statusCode >= 300;

      if (failedByFlag || failedByStatus) {
        throw ApiException(
          (data['message'] as String?) ??
              'Something went wrong. Please try again.',
          statusCode: response.statusCode,
        );
      }
      return data;
    } on ApiException {
      rethrow;
    } on SocketException {
      throw ApiException('err_network'.tr);
    } on http.ClientException {
      throw ApiException('err_network'.tr);
    } on TimeoutException {
      throw ApiException('err_timeout'.tr);
    } on FormatException {
      throw ApiException('Unexpected response from the server.');
    } catch (_) {
      throw ApiException('Unexpected error. Please try again.');
    }
  }
}
