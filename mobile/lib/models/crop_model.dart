class CultivationGuideModel {
  final int id;
  final String stageNameKh;
  final int stepOrder;
  final String instructionsKh;
  final int? durationDays;

  CultivationGuideModel({
    required this.id,
    required this.stageNameKh,
    required this.stepOrder,
    required this.instructionsKh,
    this.durationDays,
  });

  factory CultivationGuideModel.fromJson(Map<String, dynamic> json) {
    return CultivationGuideModel(
      id: json['id'],
      stageNameKh: json['stage_name_kh'] ?? '',
      stepOrder: json['step_order'] ?? 1,
      instructionsKh: json['instructions_kh'] ?? '',
      durationDays: json['duration_days'],
    );
  }
}

class PestDiseaseModel {
  final int id;
  final String nameKh;
  final String type;
  final String symptomsKh;
  final String preventionKh;
  final String treatmentKh;

  PestDiseaseModel({
    required this.id,
    required this.nameKh,
    required this.type,
    required this.symptomsKh,
    required this.preventionKh,
    required this.treatmentKh,
  });

  factory PestDiseaseModel.fromJson(Map<String, dynamic> json) {
    return PestDiseaseModel(
      id: json['id'],
      nameKh: json['name_kh'] ?? '',
      type: json['type'] ?? 'disease',
      symptomsKh: json['symptoms_kh'] ?? '',
      preventionKh: json['prevention_kh'] ?? '',
      treatmentKh: json['treatment_kh'] ?? '',
    );
  }
}

class CropModel {
  final int? id;
  final String nameEn;
  final String nameKh;
  final String? scientificName;
  final String descriptionKh;
  final String? imageUrl;
  final String sourceName;
  final bool isVerified;
  final List<CultivationGuideModel> cultivationGuides;
  final List<PestDiseaseModel> pestsDiseases;

  CropModel({
    this.id,
    required this.nameEn,
    required this.nameKh,
    this.scientificName,
    required this.descriptionKh,
    this.imageUrl,
    this.sourceName = 'Synthetic Sample Data',
    this.isVerified = false,
    this.cultivationGuides = const [],
    this.pestsDiseases = const [],
  });

  factory CropModel.fromJson(Map<String, dynamic> json) {
    return CropModel(
      id: json['id'],
      nameEn: json['name_en'] ?? '',
      nameKh: json['name_kh'] ?? '',
      scientificName: json['scientific_name'],
      descriptionKh: json['description_kh'] ?? '',
      imageUrl: json['image_url'],
      sourceName: json['source_name'] ?? 'Synthetic Sample Data',
      isVerified: json['is_verified'] == 1 || json['is_verified'] == true,
      cultivationGuides: (json['cultivation_guides'] as List<dynamic>?)
              ?.map((e) => CultivationGuideModel.fromJson(e))
              .toList() ??
          [],
      pestsDiseases: (json['pests_diseases'] as List<dynamic>?)
              ?.map((e) => PestDiseaseModel.fromJson(e))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name_en': nameEn,
      'name_kh': nameKh,
      'scientific_name': scientificName,
      'description_kh': descriptionKh,
      'image_url': imageUrl,
      'source_name': sourceName,
      'is_verified': isVerified,
    };
  }
}