import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
// import 'package:material_ui/material_ui.dart';
import 'package:flutter/material.dart';
import 'package:mobile/views/seed_verify_screen.dart';
import 'package:provider/provider.dart';

import 'models/crop_model.dart';
import 'repositories/crop_repository.dart';
import 'services/api_service.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/crop_viewmodel.dart';
import 'views/crop_detail_screen.dart';
import 'views/crop_form_screen.dart';
import 'views/crop_list_screen.dart';
import 'views/login_screen.dart';

void main() {
  runApp(const SmartAgricultureApp());
}

// កំណត់ផ្លូវ Navigation ដោយប្រើ GoRouter
final GoRouter _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const CropListScreen(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/crop-detail',
      builder: (context, state) {
        final crop = state.extra;
        if (crop is! CropModel) return const CropListScreen();
        return CropDetailScreen(crop: crop);
      },
    ),
    GoRoute(
      path: '/add-crop',
      builder: (context, state) => const CropFormScreen(),
    ),
    GoRoute(
      path: '/edit-crop',
      builder: (context, state) {
        final crop = state.extra;
        if (crop is! CropModel) return const CropListScreen();
        return CropFormScreen(existingCrop: crop);
      },
    ),
    GoRoute(
  path: '/verify-seed',
  builder: (context, state) => const SeedVerifyScreen(),
),
  ],
);

class SmartAgricultureApp extends StatelessWidget {
  final AuthViewModel? authViewModel;
  final CropViewModel? cropViewModel;

  const SmartAgricultureApp({
    super.key,
    this.authViewModel,
    this.cropViewModel,
  });

  @override
  Widget build(BuildContext context) {
    final apiService = ApiService();
    final cropRepository = CropRepository(apiService);

    final baseTheme = ThemeData(
      useMaterial3: true,
      fontFamily: GoogleFonts.notoSansKhmer().fontFamily,
      scaffoldBackgroundColor: const Color(0xFFF6F8F5), // Soft warm off-white
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF1B5E20), // Deep Forest Green
        primary: const Color(0xFF1B5E20),
        secondary: const Color(0xFF2E7D32),
        surface: Colors.white,
      ),
    );

    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthViewModel>(
          create: (_) => authViewModel ?? AuthViewModel(apiService),
        ),
        ChangeNotifierProvider<CropViewModel>(
          create: (_) => cropViewModel ?? CropViewModel(cropRepository),
        ),
      ],
      child: MaterialApp.router(
        title: 'Smart Agriculture',
        debugShowCheckedModeBanner: false,
        theme: baseTheme.copyWith(
          cardTheme: CardThemeData(
            elevation: 0,
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: Colors.grey.shade200),
            ),
          ),
        ),
        routerConfig: _router,
      ),
    );
  }

}