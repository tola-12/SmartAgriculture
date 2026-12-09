import 'package:flutter/foundation.dart';
import '../models/crop_model.dart';
import '../repositories/crop_repository.dart';

import '../services/offline_cache_service.dart';

class CropViewModel extends ChangeNotifier {
  final CropRepository _repository;

  final OfflineCacheService _cacheService = OfflineCacheService();
List<CropModel> _savedCrops = [];
List<CropModel> get savedCrops => _savedCrops;

Future<void> loadSavedCrops() async {
  _savedCrops = await _cacheService.getSavedCrops();
  notifyListeners();
}

bool isCropBookmarked(int? cropId) {
  if (cropId == null) return false;
  return _savedCrops.any((c) => c.id == cropId);
}

Future<bool> toggleBookmark(CropModel crop) async {
  if (crop.id == null) return false;
  if (isCropBookmarked(crop.id)) {
    await _cacheService.removeSavedCrop(crop.id!);
    await loadSavedCrops();
    return false;
  } else {
    CropModel fullCrop = crop;
    try {
      fullCrop = await _repository.getCropDetail(crop.id!);
    } catch (_) {}
    await _cacheService.saveOrUpdateOfflineCrop(fullCrop);
    await loadSavedCrops();
    return true;
  }
}

  CropViewModel(this._repository) {
    loadSavedCrops();
  }

  // State variables
  List<CropModel> _crops = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';

  // Getters សម្រាប់ឱ្យ UI ទាញយកតម្លៃទៅបង្ហាញ (ច្រោះតាមពាក្យស្វែងរក)
  List<CropModel> get crops {
    if (_searchQuery.isEmpty) {
      return _crops;
    }
    return _crops.where((crop) {
      final query = _searchQuery.toLowerCase();
      return crop.nameKh.toLowerCase().contains(query) ||
          crop.nameEn.toLowerCase().contains(query);
    }).toList();
  }

  bool get hasCrops => _crops.isNotEmpty;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // ធ្វើបច្ចុប្បន្នភាពពាក្យស្វែងរក
  void setSearchQuery(String query) {
    _searchQuery = query.trim();
    notifyListeners();
  }

  // 1. ទាញយកបញ្ជីដំណាំទាំងអស់
  Future<void> fetchCrops() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _crops = await _repository.getAllCrops();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // 2. បន្ថែមដំណាំថ្មី
  Future<bool> addCrop(CropModel crop) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final newCrop = await _repository.createCrop(crop);
      _crops.add(newCrop);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // 3. កែប្រែព័ត៌មានដំណាំ
  Future<bool> updateCrop(int id, CropModel updatedCrop) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _repository.updateCrop(id, updatedCrop);
      final index = _crops.indexWhere((c) => c.id == id);
      if (index != -1) {
        _crops[index] = result;
      }
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // 4. លុបព័ត៌មានដំណាំ
  Future<bool> deleteCrop(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.deleteCrop(id);
      _crops.removeWhere((c) => c.id == id);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // 5. ទាញយកព័ត៌មានលម្អិតដំណាំមួយ
  Future<CropModel?> fetchCropDetail(int id) async {
    try {
      return await _repository.getCropDetail(id);
    } catch (e) {
      _errorMessage = e.toString();
      return null;
    }
  }

  Future<CropModel> fetchCropDetailStrict(int id) {
    return _repository.getCropDetail(id);
  }

  Future<void> saveCultivationGuide({
    int? guideId,
    required int cropId,
    required Map<String, dynamic> data,
  }) async {
    if (guideId != null) {
      await _repository.updateCultivationGuide(guideId, data);
    } else {
      await _repository.addCultivationGuide(cropId, data);
    }
  }

  Future<void> deleteCultivationGuide(int guideId) {
    return _repository.deleteCultivationGuide(guideId);
  }

  Future<void> savePestDisease({
    int? pestId,
    required int cropId,
    required Map<String, dynamic> data,
  }) async {
    if (pestId != null) {
      await _repository.updatePestDisease(pestId, data);
    } else {
      await _repository.addPestDisease(cropId, data);
    }
  }

  Future<void> deletePestDisease(int pestId) {
    return _repository.deletePestDisease(pestId);
  }

  Future<List<Map<String, dynamic>>> getAllUsers() {
    return _repository.getAllUsers();
  }

  Future<void> updateUserRole(int userId, String role) {
    return _repository.updateUserRole(userId, role);
  }

  Future<String> uploadCropImage(String filePath) {
    return _repository.uploadCropImage(filePath);
  }

  Future<Map<String, dynamic>> verifySeedBatch(String batchCode) {
    return _repository.verifySeedBatch(batchCode);
  }

  Future<List<Map<String, dynamic>>> getAllSeedBatches() {
    return _repository.getAllSeedBatches();
  }

  Future<void> createSeedBatch(Map<String, dynamic> data) {
    return _repository.createSeedBatch(data);
  }

  Future<void> deleteSeedBatch(int id) {
    return _repository.deleteSeedBatch(id);
  }
}