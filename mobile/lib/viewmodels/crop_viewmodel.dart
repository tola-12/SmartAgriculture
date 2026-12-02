import 'package:flutter/foundation.dart';
import '../models/crop_model.dart';
import '../repositories/crop_repository.dart';

class CropViewModel extends ChangeNotifier {
  final CropRepository _repository;

  CropViewModel(this._repository);

  // State variables
  List<CropModel> _crops = [];
  bool _isLoading = false;
  String? _errorMessage;

  // Getters សម្រាប់ឱ្យ UI ទាញយកតម្លៃទៅបង្ហាញ
  List<CropModel> get crops => _crops;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // 1. ទាញយកបញ្ជីដំណាំទាំងអស់
  Future<void> fetchCrops() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners(); // ប្រាប់ UI ឱ្យបង្ហាញ Loading

    try {
      _crops = await _repository.getAllCrops();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners(); // ប្រាប់ UI ឱ្យបិទ Loading និងបង្ហាញទិន្នន័យ ឬ Error
    }
  }

  // 2. បន្ថែមដំណាំថ្មី
  Future<bool> addCrop(CropModel crop) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final newCrop = await _repository.createCrop(crop);
      _crops.add(newCrop); // បន្ថែមចូលក្នុង List ភ្លាមៗដោយមិនបាច់ Reload ទាំងអស់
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
}
