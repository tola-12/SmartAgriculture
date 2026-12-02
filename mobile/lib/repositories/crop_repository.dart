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
      // ទិន្នន័យពី Laravel ស្ថិតក្នុង key 'data'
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

  // បំប្លែង DioException ទៅជាសារ Error ងាយយល់ (បំពេញតាមលក្ខខណ្ឌ Assignment)
  String _handleDioError(DioException e) {
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.connectionError) {
      return 'មិនអាចភ្ជាប់ទៅកាន់ Server បានទេ។ សូមពិនិត្យមើល Laravel Server ឬការភ្ជាប់អ៊ីនធឺណិត។';
    } else if (e.response != null) {
      return e.response?.data['message'] ?? 'មានបញ្ហាពី Server (${e.response?.statusCode})';
    }
    return 'មានបញ្ហាមិនរំពឹងទុកបានកើតឡើង។';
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
}