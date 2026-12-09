import 'dart:async';

import 'package:dio/dio.dart';

import '../models/crop_model.dart';
import '../services/api_service.dart';

class CropRepository {
  final ApiService _apiService;

  CropRepository(this._apiService);

  // ទាញយកបញ្ជីដំណាំទាំងអស់
  Future<List<CropModel>> getAllCrops() async {
    try {
      final response = await _apiService.get('/crops');
      final List<dynamic> dataList = response.data['data'];
      return dataList.map((json) => CropModel.fromJson(json)).toList();
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // បង្កើតព័ត៌មានដំណាំថ្មី
  Future<CropModel> createCrop(CropModel crop) async {
    try {
      final response = await _apiService.post('/crops', crop.toJson());
      return CropModel.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // កែប្រែព័ត៌មានដំណាំ
  Future<CropModel> updateCrop(int id, CropModel crop) async {
    try {
      final response = await _apiService.put('/crops/$id', crop.toJson());
      return CropModel.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // លុបព័ត៌មានដំណាំ
  Future<void> deleteCrop(int id) async {
    try {
      await _apiService.delete('/crops/$id');
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // ទាញយកព័ត៌មានលម្អិតដំណាំមួយ (រួមទាំងដំណាក់កាលដាំដុះ និងជំងឺ)
  Future<CropModel> getCropDetail(int id) async {
    try {
      final response = await _apiService.get('/crops/$id');
      return CropModel.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // --- Cultivation Guides CRUD (Admin) ---
  Future<void> addCultivationGuide(
    int cropId,
    Map<String, dynamic> data,
  ) async {
    try {
      await _apiService.post('/crops/$cropId/guides', data);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<void> updateCultivationGuide(
    int guideId,
    Map<String, dynamic> data,
  ) async {
    try {
      await _apiService.put('/guides/$guideId', data);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<void> deleteCultivationGuide(int guideId) async {
    try {
      await _apiService.delete('/guides/$guideId');
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // --- Pests & Diseases CRUD (Admin) ---
  Future<void> addPestDisease(int cropId, Map<String, dynamic> data) async {
    try {
      await _apiService.post('/crops/$cropId/pests', data);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<void> updatePestDisease(int pestId, Map<String, dynamic> data) async {
    try {
      await _apiService.put('/pests/$pestId', data);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<void> deletePestDisease(int pestId) async {
    try {
      await _apiService.delete('/pests/$pestId');
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // --- Admin User Role Management ---
  Future<List<Map<String, dynamic>>> getAllUsers() async {
    try {
      final response = await _apiService.get('/admin/users');
      final list = response.data['data'] as List<dynamic>;
      return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<void> updateUserRole(int userId, String role) async {
    try {
      await _apiService.patch('/admin/users/$userId/role', {'role': role});
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // បំប្លែង DioException ទៅជាសារ Error ងាយយល់
  String _handleDioError(DioException e) {
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.connectionError) {
      return 'មិនអាចភ្ជាប់ទៅកាន់ Server បានទេ។ សូមពិនិត្យមើល Laravel Server ឬការភ្ជាប់អ៊ីនធឺណិត។';
    } else if (e.response != null) {
      return e.response?.data['message'] ??
          'មានបញ្ហាពី Server (${e.response?.statusCode})';
    }
    return 'មានបញ្ហាមិនរំពឹងទុកបានកើតឡើង។';
  }

  // --- Seed Batch Traceability ---
  Future<Map<String, dynamic>> verifySeedBatch(String batchCode) async {
    try {
      final encoded = Uri.encodeComponent(batchCode);
      final response = await _apiService.get('/batches/verify/$encoded');
      return Map<String, dynamic>.from(response.data['data'] as Map);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<List<Map<String, dynamic>>> getAllSeedBatches() async {
    try {
      final response = await _apiService.get('/admin/batches');
      final list = response.data['data'] as List<dynamic>;
      return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<void> createSeedBatch(Map<String, dynamic> data) async {
    try {
      await _apiService.post('/admin/batches', data);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<void> deleteSeedBatch(int id) async {
    try {
      await _apiService.delete('/admin/batches/$id');
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // --- Upload Crop Image (Admin) ---
  Future<String> uploadCropImage(String filePath) async {
    try {
      final formData = FormData.fromMap({
        'image': await MultipartFile.fromFile(
          filePath,
          filename: filePath.split('/').last,
        ),
      });
      final response = await _apiService.post('/crops/upload-image', formData);
      return response.data['image_url'] as String;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

}
