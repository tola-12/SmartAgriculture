import 'package:go_router/go_router.dart';
// import 'package:material_ui/material_ui.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/crop_model.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/crop_viewmodel.dart';

class CropListScreen extends StatefulWidget {
  const CropListScreen({super.key});

  @override
  State<CropListScreen> createState() => _CropListScreenState();
}

class _CropListScreenState extends State<CropListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedFilter = 'all'; // 'all', 'verified', 'sample'
  int _adminTabIndex = 0; // 0 = Manage Crops, 1 = Admin Profile

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CropViewModel>().fetchCrops();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<CropModel> _applyFilter(List<CropModel> crops) {
    if (_selectedFilter == 'verified') {
      return crops.where((c) => c.isVerified).toList();
    } else if (_selectedFilter == 'sample') {
      return crops.where((c) => !c.isVerified).toList();
    }
    return crops;
  }

  @override
  Widget build(BuildContext context) {
    final authVM = context.watch<AuthViewModel>();
    final cropVM = context.watch<CropViewModel>();
    final isAdmin = authVM.isAdmin;

    // Reset tab index if user logs out from Admin Profile tab
    if (!isAdmin && _adminTabIndex != 0) {
      _adminTabIndex = 0;
    }

    return Scaffold(
      body: isAdmin && _adminTabIndex == 1
          ? _buildAdminProfileTab(context, authVM, cropVM)
          : _buildMainDashboard(context, authVM, cropVM, isAdmin),
      floatingActionButton: isAdmin && _adminTabIndex == 0
          ? FloatingActionButton.extended(
              onPressed: () => context.push('/add-crop'),
              backgroundColor: const Color(0xFF1B5E20),
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_circle_outline),
              label: const Text(
                'បន្ថែមដំណាំថ្មី',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            )
          : null,
      bottomNavigationBar: isAdmin
          ? NavigationBar(
              selectedIndex: _adminTabIndex,
              onDestinationSelected: (index) {
                setState(() => _adminTabIndex = index);
              },
              backgroundColor: Colors.white,
              indicatorColor: const Color(0xFFE8F5E9),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.dashboard_outlined),
                  selectedIcon: Icon(Icons.dashboard, color: Color(0xFF1B5E20)),
                  label: 'គ្រប់គ្រងដំណាំ',
                ),
                NavigationDestination(
                  icon: Icon(Icons.admin_panel_settings_outlined),
                  selectedIcon: Icon(
                    Icons.admin_panel_settings,
                    color: Color(0xFF1B5E20),
                  ),
                  label: 'គណនី Admin',
                ),
              ],
            )
          : null,
    );
  }

  Widget _buildMainDashboard(
    BuildContext context,
    AuthViewModel authVM,
    CropViewModel cropVM,
    bool isAdmin,
  ) {
    final filteredCrops = _applyFilter(cropVM.crops);

    return RefreshIndicator(
      onRefresh: () => cropVM.fetchCrops(),
      child: CustomScrollView(
        slivers: [
          // 1. Modern Gradient Header
          SliverAppBar(
            expandedHeight: 175,
            pinned: true,
            backgroundColor: const Color(0xFF1B5E20),
            foregroundColor: Colors.white,
            title: Text(
              isAdmin ? 'Admin Control Center' : 'Smart Agri Cambodia',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                tooltip: 'ធ្វើបច្ចុប្បន្នភាព',
                onPressed: () => cropVM.fetchCrops(),
              ),
              if (authVM.isAuthenticated)
                IconButton(
                  icon: const Icon(Icons.logout),
                  tooltip: 'ចាកចេញ',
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
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: TextButton.icon(
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.white,
                      backgroundColor: Colors.white.withValues(alpha: 0.15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    onPressed: () => context.push('/login'),
                    icon: const Icon(Icons.login, size: 18),
                    label: const Text('ចូលគណនី'),
                  ),
                ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF1B5E20), Color(0xFF388E3C)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(20, 95, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      isAdmin
                          ? 'សួស្តីអ្នកគ្រប់គ្រង, ${authVM.user?.name ?? "Admin"}'
                          : authVM.isAuthenticated
                              ? 'សួស្តីកសិករ, ${authVM.user?.name}'
                              : 'មគ្គុទ្ទេសក៍ដំណាំកសិកម្មឆ្លាតវៃ',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isAdmin
                          ? 'គ្រប់គ្រងទិន្នន័យដំណាំ ការណែនាំ និងប្រភពគ្រាប់ពូជ'
                          : 'ស្វែងរកបច្ចេកទេសដាំដុះ និងវិធីការពារជំងឺដំណាំ',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 2. Admin KPI Summary Cards (Only visible to Admin)
          if (isAdmin)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                child: _buildAdminKpiRow(cropVM.crops),
              ),
            ),

          // 3. Pill Search Bar & Filter Chips
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              child: Column(
                children: [
                  TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'ស្វែងរកដំណាំ (ឧ. ស្រូវ, Rice, ប៉េងប៉ោះ)...',
                      prefixIcon: const Icon(
                        Icons.search,
                        color: Color(0xFF1B5E20),
                      ),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                cropVM.setSearchQuery('');
                                setState(() {});
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 0),
                    ),
                    onChanged: (value) {
                      cropVM.setSearchQuery(value);
                      setState(() {});
                    },
                  ),
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildFilterChip('ទាំងអស់', 'all'),
                        const SizedBox(width: 8),
                        _buildFilterChip('ទិន្នន័យផ្លូវការ (Verified)', 'verified'),
                        const SizedBox(width: 8),
                        _buildFilterChip('ទិន្នន័យសាកល្បង', 'sample'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 4. Body Content (Loading / Error / Role-Specific List)
          if (cropVM.isLoading && cropVM.crops.isEmpty)
            const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            )
          else if (cropVM.errorMessage != null && cropVM.crops.isEmpty)
            SliverFillRemaining(
              child: _buildErrorState(cropVM),
            )
          else if (filteredCrops.isEmpty)
            const SliverFillRemaining(
              child: Center(
                child: Text(
                  'រកមិនឃើញទិន្នន័យដំណាំទេ។',
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final crop = filteredCrops[index];
                    return isAdmin
                        ? _buildAdminCropCard(context, crop, cropVM)
                        : _buildFarmerCropCard(context, crop);
                  },
                  childCount: filteredCrops.length,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final isSelected = _selectedFilter == value;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      selectedColor: const Color(0xFF1B5E20),
      backgroundColor: Colors.white,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : Colors.black87,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        fontSize: 13,
      ),
      onSelected: (_) => setState(() => _selectedFilter = value),
    );
  }

  Widget _buildAdminKpiRow(List<CropModel> allCrops) {
    final total = allCrops.length;
    final verified = allCrops.where((c) => c.isVerified).length;
    final sample = total - verified;

    return Row(
      children: [
        Expanded(
          child: _buildKpiCard(
            'ដំណាំសរុប',
            '$total',
            Icons.eco,
            const Color(0xFF1B5E20),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildKpiCard(
            'ផ្លូវការ',
            '$verified',
            Icons.verified,
            Colors.teal.shade700,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildKpiCard(
            'សាកល្បង',
            '$sample',
            Icons.science_outlined,
            Colors.orange.shade800,
          ),
        ),
      ],
    );
  }

  Widget _buildKpiCard(String title, String count, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 6),
          Text(
            count,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            title,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
          ),
        ],
      ),
    );
  }

  // Farmer Card: Clean, visual advisory card
  Widget _buildFarmerCropCard(BuildContext context, CropModel crop) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/crop-detail', extra: crop),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Botanical Banner Header
            Container(
              height: 90,
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: crop.isVerified
                      ? [const Color(0xFF2E7D32), const Color(0xFF66BB6A)]
                      : [const Color(0xFF455A64), const Color(0xFF78909C)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.spa, color: Colors.white, size: 28),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          crop.isVerified ? Icons.verified : Icons.info_outline,
                          size: 14,
                          color: crop.isVerified
                              ? const Color(0xFF1B5E20)
                              : Colors.orange.shade800,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          crop.isVerified ? 'ទិន្នន័យផ្លូវការ' : 'ទិន្នន័យសាកល្បង',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: crop.isVerified
                                ? const Color(0xFF1B5E20)
                                : Colors.orange.shade800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Card Text Content
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '${crop.nameKh} (${crop.nameEn})',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.arrow_forward_ios,
                        size: 16,
                        color: Color(0xFF1B5E20),
                      ),
                    ],
                  ),
                  if (crop.scientificName != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      crop.scientificName!,
                      style: TextStyle(
                        fontStyle: FontStyle.italic,
                        color: Colors.grey.shade600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Text(
                    crop.descriptionKh,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: Colors.grey.shade800, height: 1.4),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Admin Card: Compact management card with quick Edit & Delete actions
  Widget _buildAdminCropCard(
    BuildContext context,
    CropModel crop,
    CropViewModel cropVM,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.push('/crop-detail', extra: crop),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              // Status Indicator Bar
              Container(
                width: 5,
                height: 56,
                decoration: BoxDecoration(
                  color: crop.isVerified
                      ? const Color(0xFF1B5E20)
                      : Colors.orange.shade700,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${crop.nameKh} (${crop.nameEn})',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'ប្រភព៖ ${crop.sourceName}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              // Quick Edit Button
              IconButton(
                icon: Icon(Icons.edit_outlined, color: Colors.blue.shade700),
                tooltip: 'កែប្រែ',
                onPressed: () => context.push('/edit-crop', extra: crop),
              ),
              // Quick Delete Button
              IconButton(
                icon: Icon(Icons.delete_outline, color: Colors.red.shade700),
                tooltip: 'លុប',
                onPressed: () => _confirmQuickDelete(context, crop, cropVM),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmQuickDelete(
    BuildContext context,
    CropModel crop,
    CropViewModel cropVM,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('បញ្ជាក់ការលុប'),
        content: Text('តើអ្នកពិតជាចង់លុបដំណាំ "${crop.nameKh}" មែនទេ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('បោះបង់'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(ctx);
              if (crop.id != null) {
                final ok = await cropVM.deleteCrop(crop.id!);
                if (!context.mounted) return;
                if (ok) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('លុបទិន្នន័យបានជោគជ័យ')),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        cropVM.errorMessage ?? 'មានបញ្ហាក្នុងការលុបទិន្នន័យ',
                      ),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            child: const Text('លុប', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildAdminProfileTab(
    BuildContext context,
    AuthViewModel authVM,
    CropViewModel cropVM,
  ) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'គណនីអ្នកគ្រប់គ្រង (Admin Profile)',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const CircleAvatar(
                      radius: 36,
                      backgroundColor: Color(0xFFE8F5E9),
                      child: Icon(
                        Icons.admin_panel_settings,
                        size: 40,
                        color: Color(0xFF1B5E20),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      authVM.user?.name ?? 'Admin',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      authVM.user?.email ?? '',
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                    const SizedBox(height: 12),
                    Chip(
                      label: const Text(
                        'ROLE: ADMINISTRATOR',
                        style: TextStyle(
                          color: Color(0xFF1B5E20),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      backgroundColor: const Color(0xFFE8F5E9),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                leading: const Icon(Icons.cloud_done, color: Color(0xFF1B5E20)),
                title: const Text('ស្ថានភាពភ្ជាប់ Laravel API'),
                subtitle: Text('ទិន្នន័យដំណាំសរុបក្នុងប្រព័ន្ធ៖ ${cropVM.crops.length}'),
              ),
            ),
            const Spacer(),
            SizedBox(
              height: 50,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade700,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () async {
                  await authVM.logout();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('បានចាកចេញពីគណនី')),
                    );
                  }
                },
                icon: const Icon(Icons.logout),
                label: const Text('ចាកចេញពីគណនី (Logout)'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(CropViewModel viewModel) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.wifi_off, size: 60, color: Colors.red),
            const SizedBox(height: 12),
            Text(viewModel.errorMessage!, textAlign: TextAlign.center),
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
}