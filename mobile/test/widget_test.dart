import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';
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
      CropModel(
        id: 2,
        nameEn: 'Tomato',
        nameKh: 'ប៉េងប៉ោះ',
        scientificName: 'Solanum lycopersicum',
        descriptionKh: 'ដំណាំបន្លែផ្លែ',
        isVerified: false,
      ),
    ];
  }
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('SmartAgricultureApp renders and filters crops by search query', (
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

    expect(find.text('Smart Agri Cambodia'), findsOneWidget);
    expect(find.text('ស្រូវ (Rice)'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('ប៉េងប៉ោះ (Tomato)'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('ប៉េងប៉ោះ (Tomato)'), findsOneWidget);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, 400));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Tomato');
    await tester.pump();
    expect(find.text('ស្រូវ (Rice)'), findsNothing);
    expect(find.text('ប៉េងប៉ោះ (Tomato)'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'NoSuchCrop');
    await tester.pump();
    expect(find.text('រកមិនឃើញទិន្នន័យដំណាំទេ។'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.clear));
    await tester.pump();
    expect(find.text('ស្រូវ (Rice)'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('ប៉េងប៉ោះ (Tomato)'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('ប៉េងប៉ោះ (Tomato)'), findsOneWidget);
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
