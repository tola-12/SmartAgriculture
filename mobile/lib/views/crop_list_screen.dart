import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../viewmodels/crop_viewmodel.dart';
import '../viewmodels/auth_viewmodel.dart';

class CropListScreen extends StatefulWidget {
  const CropListScreen({super.key});

  @override
  State<CropListScreen> createState() => _CropListScreenState();
}

class _CropListScreenState extends State<CropListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // ហៅទាញទិន្នន័យពី API បន្ទាប់ពី Widget ត្រូវបានគូររួច
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CropViewModel>().fetchCrops();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authVM = context.watch<AuthViewModel>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('ព័ត៌មានដំណាំកសិកម្ម (Smart Agri)'),
        backgroundColor: Colors.blue.shade800,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<CropViewModel>().fetchCrops(),
          ),
          if (authVM.isAuthenticated)
            IconButton(
              icon: const Icon(Icons.logout),
              tooltip: 'ចាកចេញ (${authVM.user?.name})',
              onPressed: () async {
                await authVM.logout();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('បានចាកចេញពីគណនី')),
                  );
                }
              },
            )
          else
            IconButton(
              icon: const Icon(Icons.login),
              tooltip: 'ចូលប្រើប្រាស់',
              onPressed: () => context.push('/login'),
            ),
        ],
      ),
      body: Consumer<CropViewModel>(
        builder: (context, viewModel, child) {
          // 1. បង្ហាញ Loading State
          if (viewModel.isLoading && !viewModel.hasCrops) {
            return const Center(child: CircularProgressIndicator());
          }

          // 2. បង្ហាញ Error State + ប៊ូតុងព្យាយាមម្តងទៀត
          if (viewModel.errorMessage != null && !viewModel.hasCrops) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.wifi_off, size: 60, color: Colors.red),
                    const SizedBox(height: 12),
                    Text(
                      viewModel.errorMessage!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () => viewModel.fetchCrops(),
                      icon: const Icon(Icons.refresh),
                      label: const Text('ព្យាយាមម្តងទៀត'),
                    ),
                  ],
                ),
              ),
            );
          }

          // 3. បង្ហាញពេលមិនទាន់មានទិន្នន័យ
          if (!viewModel.hasCrops) {
            return const Center(child: Text('មិនទាន់មានទិន្នន័យដំណាំនៅឡើយទេ។'));
          }

          // 4. បង្ហាញប្រអប់ស្វែងរក និងបញ្ជីដំណាំ
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                child: TextField(
                  controller: _searchController,
                  onChanged: viewModel.setSearchQuery,
                  decoration: InputDecoration(
                    hintText: 'ស្វែងរកដំណាំ (ឧ. ស្រូវ, Rice)...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: viewModel.searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              viewModel.setSearchQuery('');
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: viewModel.crops.isEmpty
                    ? const Center(
                        child: Text('មិនមានដំណាំដែលត្រូវនឹងការស្វែងរកទេ។'),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: viewModel.crops.length,
                        itemBuilder: (context, index) {
                          final crop = viewModel.crops[index];
                          return Card(
                            elevation: 2,
                            margin: const EdgeInsets.only(bottom: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.all(16),
                              leading: CircleAvatar(
                                backgroundColor: Colors.green.shade100,
                                child: Icon(
                                  Icons.eco,
                                  color: Colors.green.shade800,
                                ),
                              ),
                              title: Text(
                                '${crop.nameKh} (${crop.nameEn})',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (crop.scientificName != null)
                                    Text(
                                      crop.scientificName!,
                                      style: TextStyle(
                                        fontStyle: FontStyle.italic,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                  const SizedBox(height: 6),
                                  Text(
                                    crop.descriptionKh,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                              trailing: const Icon(
                                Icons.arrow_forward_ios,
                                size: 16,
                              ),
                              onTap: () {
                                // ប្តូរទៅអេក្រង់មើលព័ត៌មានលម្អិត
                                context.push('/crop-detail', extra: crop);
                              },
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: authVM.isAdmin
          ? FloatingActionButton.extended(
              onPressed: () => context.push('/add-crop'),
              backgroundColor: Colors.green.shade700,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: const Text('បន្ថែមដំណាំ'),
            )
          : null,
    );
  }
}
