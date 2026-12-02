import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/main.dart';
import 'package:mobile/models/crop_model.dart';
import 'package:mobile/repositories/crop_repository.dart';
import 'package:mobile/services/api_service.dart';
import 'package:mobile/viewmodels/auth_viewmodel.dart';
import 'package:mobile/viewmodels/crop_viewmodel.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeCropRepository extends CropRepository {
  _FakeCropRepository(super.apiService);

  @override
  Future<List<CropModel>> getAllCrops() async {
    return [
      CropModel(
        id: 1,
        nameEn: 'Rice',
        nameKh: 'ស្រូវ',
        scientificName: 'Oryza sativa',
        descriptionKh: 'ដំណាំស្រូវកម្ពុជា',
        isVerified: true,
      ),
    ];
  }
}

void main() {
  testWidgets('SmartAgricultureApp renders crop list from repository', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final apiService = ApiService();

    await tester.pumpWidget(
      SmartAgricultureApp(
        authViewModel: AuthViewModel(apiService),
        cropViewModel: CropViewModel(_FakeCropRepository(apiService)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('ព័ត៌មានដំណាំកសិកម្ម (Smart Agri)'), findsOneWidget);
    expect(find.text('ស្រូវ (Rice)'), findsOneWidget);
  });

  test('CropModel.fromJson parses nested guides, pests, and boolean flags', () {
    final crop = CropModel.fromJson({
      'id': 1,
      'name_en': 'Rice',
      'name_kh': 'ស្រូវ',
      'description_kh': 'ដំណាំស្រូវ',
      'is_verified': 1,
      'cultivation_guides': [
        {
          'id': 10,
          'stage_name_kh': 'រៀបចំដី',
          'step_order': 1,
          'instructions_kh': 'ភ្ជួរដី',
          'duration_days': 14,
        },
      ],
      'pests_diseases': [
        {
          'id': 20,
          'name_kh': 'មមាចត្នោត',
          'type': 'pest',
          'symptoms_kh': 'ស្លឹកលឿង',
          'prevention_kh': 'កុំព្រោះញឹក',
          'treatment_kh': 'បង្ហូរទឹកចេញ',
        },
      ],
    });

    expect(crop.isVerified, isTrue);
    expect(crop.cultivationGuides.length, 1);
    expect(crop.cultivationGuides.first.stageNameKh, 'រៀបចំដី');
    expect(crop.pestsDiseases.length, 1);
    expect(crop.pestsDiseases.first.nameKh, 'មមាចត្នោត');
  });
}
