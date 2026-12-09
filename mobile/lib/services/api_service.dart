import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class ApiService {
  late final Dio _dio;

  ApiService() {
    // កំណត់ Base URL ដោយស្វ័យប្រវត្តិសម្រាប់ Android Emulator និង iOS/macOS/Web
    final String baseUrl =
        !kIsWeb && defaultTargetPlatform == TargetPlatform.android
            ? 'http://10.0.2.2:8000/api'
            : 'http://127.0.0.1:8000/api';

    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );
  }

  // បន្ថែម ឬដក Token ចេញពី Header របស់ Dio
  void setToken(String? token) {
    if (token != null && token.isNotEmpty) {
      _dio.options.headers['Authorization'] = 'Bearer $token';
    } else {
      _dio.options.headers.remove('Authorization');
    }
  }

  // 1. GET Request
  Future<Response> get(String endpoint) async {
    return await _dio.get(endpoint);
  }

  // 2. POST Request (data ជា Optional ព្រោះ /logout មិនត្រូវការផ្ញើ Body ទេ)
  Future<Response> post(String endpoint, [dynamic data]) async {
    return await _dio.post(
      endpoint,
      data: data,
      options: data is FormData
          ? Options(contentType: Headers.multipartFormDataContentType)
          : null,
    );
  }

  // 3. PUT Request
  Future<Response> put(String endpoint, Map<String, dynamic> data) async {
    return await _dio.put(endpoint, data: data);
  }

  // 4. DELETE Request
  Future<Response> delete(String endpoint) async {
    return await _dio.delete(endpoint);
  }

  Future<Response> patch(String path, [dynamic data]) async {
  return await _dio.patch(path, data: data);
}
}