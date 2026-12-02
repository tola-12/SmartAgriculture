import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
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
  // បង្កើត Dependency Injection តាមលំដាប់៖ Service -> Repository -> ViewModel
  final apiService = ApiService();
  final cropRepository = CropRepository(apiService);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthViewModel(apiService)),
        ChangeNotifierProvider(create: (_) => CropViewModel(cropRepository)),
      ],
      child: const SmartAgricultureApp(),
    ),
  );
}

// កំណត់ផ្លូវ Navigation ដោយប្រើ GoRouter
final GoRouter _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (context, state) => const CropListScreen()),
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    GoRoute(
      path: '/crop-detail',
      builder: (context, state) {
        final crop = state.extra as CropModel;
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
        final crop = state.extra as CropModel;
        return CropFormScreen(existingCrop: crop);
      },
    ),
  ],
);

class SmartAgricultureApp extends StatelessWidget {
  const SmartAgricultureApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Smart Agriculture',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      routerConfig: _router,
    );
  }
}
