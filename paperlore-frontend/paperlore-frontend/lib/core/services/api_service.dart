import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';

import '../config/api_config.dart';

class ApiService {
  static String? _token;

  static void setToken(String token) {
    _token = token;
  }

  static void clearToken() {
    _token = null;
  }

  static Map<String, String> get _headers {
    return {
      'Content-Type': 'application/json',
      if (_token != null) 'Authorization': 'Bearer $_token',
    };
  }

  static Future<dynamic> request(
    String method,
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}$path');

    late http.Response response;

    switch (method.toUpperCase()) {
      case 'GET':
        response = await http
            .get(uri, headers: _headers)
            .timeout(ApiConfig.timeout);
        break;

      case 'POST':
        response = await http
            .post(
              uri,
              headers: _headers,
              body: jsonEncode(body ?? {}),
            )
            .timeout(ApiConfig.timeout);
        break;

      case 'PUT':
        response = await http
            .put(
              uri,
              headers: _headers,
              body: jsonEncode(body ?? {}),
            )
            .timeout(ApiConfig.timeout);
        break;

      case 'PATCH':
        response = await http
            .patch(
              uri,
              headers: _headers,
              body: jsonEncode(body ?? {}),
            )
            .timeout(ApiConfig.timeout);
        break;

      case 'DELETE':
        response = await http
            .delete(uri, headers: _headers)
            .timeout(ApiConfig.timeout);
        break;

      default:
        throw Exception('HTTP method tidak didukung.');
    }

    return _parseResponse(response);
  }

  static Future<dynamic> uploadBookCover(
    String path,
    XFile image,
  ) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}$path');

    final extension = image.name.split('.').last.toLowerCase();

    late MediaType contentType;

    switch (extension) {
      case 'jpg':
      case 'jpeg':
        contentType = MediaType('image', 'jpeg');
        break;

      case 'png':
        contentType = MediaType('image', 'png');
        break;

      case 'webp':
        contentType = MediaType('image', 'webp');
        break;

      default:
        throw Exception(
          'Format gambar tidak didukung. Gunakan JPG, PNG, atau WEBP.',
        );
    }

    final request = http.MultipartRequest('POST', uri);

    if (_token != null) {
      request.headers['Authorization'] = 'Bearer $_token';
    }

    request.files.add(
      http.MultipartFile.fromBytes(
        'cover',
        await image.readAsBytes(),
        filename: image.name,
        contentType: contentType,
      ),
    );

    print('Uploading image: ${image.name}');
    print('Image MIME type: $contentType');

    final streamedResponse = await request
        .send()
        .timeout(ApiConfig.timeout);

    final response = await http.Response.fromStream(
      streamedResponse,
    );

    return _parseResponse(response);
  }

  static dynamic _parseResponse(http.Response response) {
    dynamic result;

    try {
      result = response.body.isEmpty
          ? {}
          : jsonDecode(response.body);
    } catch (_) {
      throw Exception('Respons server tidak valid.');
    }

    if (response.statusCode < 200 ||
        response.statusCode >= 300) {
      final message = result is Map
          ? result['message']
          : null;

      throw Exception(
        message ?? 'Request gagal (${response.statusCode})',
      );
    }

    if (result is Map && result.containsKey('data')) {
      return result['data'];
    }

    return result;
  }

  static Future<dynamic> get(String path) {
    return request('GET', path);
  }

  static Future<dynamic> post(
    String path, {
    Map<String, dynamic>? body,
  }) {
    return request('POST', path, body: body);
  }

  static Future<dynamic> put(
    String path, {
    Map<String, dynamic>? body,
  }) {
    return request('PUT', path, body: body);
  }

  static Future<dynamic> patch(
    String path, {
    Map<String, dynamic>? body,
  }) {
    return request('PATCH', path, body: body);
  }

  static Future<dynamic> delete(String path) {
    return request('DELETE', path);
  }
}