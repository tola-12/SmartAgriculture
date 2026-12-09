import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/crop_model.dart';

class OfflineCacheService {
  static const String _savedCropsKey = 'offline_saved_crops_v1';
  static const String _checklistPrefix = 'crop_stage_checklist_';

  // --- Bookmarks & Full Crop Offline Cache ---

  Future<List<CropModel>> getSavedCrops() async {
    final prefs = await SharedPreferences.getInstance();
    final rawList = prefs.getStringList(_savedCropsKey) ?? [];
    return rawList
        .map((str) => CropModel.fromJson(jsonDecode(str) as Map<String, dynamic>))
        .toList();
  }

  Future<bool> isCropSaved(int cropId) async {
    final saved = await getSavedCrops();
    return saved.any((c) => c.id == cropId);
  }

  Future<CropModel?> getCachedCropById(int cropId) async {
    final saved = await getSavedCrops();
    try {
      return saved.firstWhere((c) => c.id == cropId);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveOrUpdateOfflineCrop(CropModel fullCrop) async {
    if (fullCrop.id == null) return;
    final prefs = await SharedPreferences.getInstance();
    final saved = await getSavedCrops();

    saved.removeWhere((c) => c.id == fullCrop.id);
    saved.insert(0, fullCrop);

    final encoded = saved.map((c) => jsonEncode(c.toJson())).toList();
    await prefs.setStringList(_savedCropsKey, encoded);
  }

  Future<void> removeSavedCrop(int cropId) async {
    final prefs = await SharedPreferences.getInstance();
    final saved = await getSavedCrops();
    saved.removeWhere((c) => c.id == cropId);

    final encoded = saved.map((c) => jsonEncode(c.toJson())).toList();
    await prefs.setStringList(_savedCropsKey, encoded);
  }

  // --- Cultivation Stage Checklist Persistence ---

  Future<Set<int>> getCompletedSteps(int cropId) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList('$_checklistPrefix$cropId') ?? [];
    return list.map((e) => int.tryParse(e) ?? -1).where((e) => e != -1).toSet();
  }

  Future<void> toggleStepCompletion(int cropId, int stepOrder) async {
    final prefs = await SharedPreferences.getInstance();
    final current = await getCompletedSteps(cropId);
    if (current.contains(stepOrder)) {
      current.remove(stepOrder);
    } else {
      current.add(stepOrder);
    }
    await prefs.setStringList(
      '$_checklistPrefix$cropId',
      current.map((e) => e.toString()).toList(),
    );
  }

  static const String _plantingDatePrefix = 'crop_planting_date_';

  Future<DateTime?> getPlantingDate(int cropId) async {
    final prefs = await SharedPreferences.getInstance();
    final iso = prefs.getString('$_plantingDatePrefix$cropId');
    if (iso == null) return null;
    return DateTime.tryParse(iso);
  }

  Future<void> savePlantingDate(int cropId, DateTime? date) async {
    final prefs = await SharedPreferences.getInstance();
    if (date == null) {
      await prefs.remove('$_plantingDatePrefix$cropId');
    } else {
      await prefs.setString('$_plantingDatePrefix$cropId', date.toIso8601String());
    }
  }
}