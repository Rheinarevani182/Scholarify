import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

const apiBase = String.fromEnvironment('API_BASE_URL',
    defaultValue:
        kIsWeb ? 'http://127.0.0.1:8000/api' : 'http://10.0.2.2:8000/api');

class ApiError implements Exception {
  final String message;
  final int? statusCode;
  ApiError(this.message, {this.statusCode});
  @override
  String toString() => message;
}

class Api {
  static String? token;
  static http.Client client = http.Client();
  static Map<String, String> get headers => {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };
  static Future<Map<String, dynamic>> get(String path,
      [Map<String, String>? query]) async {
    final uri = Uri.parse('$apiBase$path')
        .replace(queryParameters: query?.isNotEmpty == true ? query : null);
    final res = await client
        .get(uri, headers: headers)
        .timeout(const Duration(seconds: 18));
    return _parse(res);
  }

  static Future<Map<String, dynamic>> post(
      String path, Map<String, dynamic> body) async {
    final res = await client
        .post(Uri.parse('$apiBase$path'),
            headers: headers, body: jsonEncode(body))
        .timeout(const Duration(seconds: 20));
    return _parse(res);
  }

  static Future<Map<String, dynamic>> put(
      String path, Map<String, dynamic> body) async {
    final res = await client
        .put(Uri.parse('$apiBase$path'),
            headers: headers, body: jsonEncode(body))
        .timeout(const Duration(seconds: 20));
    return _parse(res);
  }

  static Future<Map<String, dynamic>> upload(
      String path, Map<String, String> fields, XFile? image) async {
    final req = http.MultipartRequest('POST', Uri.parse('$apiBase$path'));
    req.headers['Accept'] = 'application/json';
    if (token != null) req.headers['Authorization'] = 'Bearer $token';
    req.fields.addAll(fields);
    if (image != null) {
      final bytes = await image.readAsBytes();
      if (bytes.lengthInBytes > 3145728) {
        throw ApiError('Ukuran poster maksimal 3 MB.');
      }
      req.files.add(
          http.MultipartFile.fromBytes('poster', bytes, filename: image.name));
    }
    final streamed =
        await client.send(req).timeout(const Duration(seconds: 35));
    return _parse(await http.Response.fromStream(streamed));
  }

  static Map<String, dynamic> _parse(http.Response response) {
    dynamic decoded;
    try {
      decoded = jsonDecode(response.body);
    } catch (_) {
      throw ApiError(
          'Server mengembalikan respons tidak valid (HTTP ${response.statusCode}).');
    }
    if (decoded is! Map<String, dynamic>) {
      throw ApiError('Format respons API tidak sesuai.');
    }
    if (response.statusCode >= 400) {
      String message = (decoded['message'] ?? 'Permintaan gagal.').toString();
      final errors = decoded['errors'];
      if (errors is Map && errors.isNotEmpty) {
        final first = errors.values.first;
        if (first is List && first.isNotEmpty) message = first.first.toString();
      }
      throw ApiError(message, statusCode: response.statusCode);
    }
    return decoded;
  }
}
