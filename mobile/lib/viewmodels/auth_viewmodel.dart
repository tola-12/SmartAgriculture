import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';

class AuthViewModel extends ChangeNotifier {
  final ApiService _apiService;

  AuthViewModel(this._apiService) {
    _loadSavedAuth();
  }

  UserModel? _user;
  String? _token;
  bool _isLoading = false;
  String? _errorMessage;

  UserModel? get user => _user;
  bool get isAuthenticated => _token != null;
  bool get isAdmin => _user?.isAdmin ?? false;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // ទាញយក Token ចាស់ពេលបើក App ដំបូង
  Future<void> _loadSavedAuth() async {
    final prefs = await SharedPreferences.getInstance();
    final savedToken = prefs.getString('auth_token');
    final savedUserJson = prefs.getString('auth_user');

    if (savedToken != null && savedUserJson != null) {
      _token = savedToken;
      _user = UserModel.fromJson(jsonDecode(savedUserJson));
      _apiService.setToken(_token);
      notifyListeners();
    }
  }

  // 1. Login
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.post('/login', {
        'email': email,
        'password': password,
      });

      _token = response.data['token'];
      _user = UserModel.fromJson(response.data['user']);
      _apiService.setToken(_token);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', _token!);
      await prefs.setString('auth_user', jsonEncode(response.data['user']));

      return true;
    } on DioException catch (e) {
      _errorMessage = _extractErrorMessage(
        e,
        'អ៊ីមែល ឬពាក្យសម្ងាត់មិនត្រឹមត្រូវ។',
      );
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // 2. Register
  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.post('/register', {
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': password,
      });

      _token = response.data['token'];
      _user = UserModel.fromJson(response.data['user']);
      _apiService.setToken(_token);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', _token!);
      await prefs.setString('auth_user', jsonEncode(response.data['user']));

      return true;
    } on DioException catch (e) {
      _errorMessage = _extractErrorMessage(e, 'ការចុះឈ្មោះមានបញ្ហា។');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  String _extractErrorMessage(DioException e, String fallback) {
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.connectionError) {
      return 'មិនអាចភ្ជាប់ទៅកាន់ Server បានទេ។ សូមពិនិត្យមើល Laravel Server ឬការភ្ជាប់អ៊ីនធឺណិត។';
    }
    final data = e.response?.data;
    if (data is Map<String, dynamic> && data['message'] != null) {
      return data['message'].toString();
    }
    return fallback;
  }

  // 3. Logout
  Future<void> logout() async {
    try {
      await _apiService.post('/logout');
    } catch (_) {}

    _token = null;
    _user = null;
    _apiService.setToken(null);

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('auth_user');
    notifyListeners();
  }
}