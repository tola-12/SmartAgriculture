import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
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
    GoRoute(path: '/', builder: (context, state) => const CropListScreen()),
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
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
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
          useMaterial3: true,
        ),
        routerConfig: _router,
      ),
    );
  }
}
