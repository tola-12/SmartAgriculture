import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/crop_model.dart';
import '../services/offline_cache_service.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/crop_viewmodel.dart';

class CropListScreen extends StatefulWidget {
  const CropListScreen({super.key});

  @override
  State<CropListScreen> createState() => _CropListScreenState();
}

class _CropListScreenState extends State<CropListScreen> {
  final TextEditingController _searchController = TextEditingController();
  final OfflineCacheService _cacheService = OfflineCacheService();

  String _selectedFilter = 'all'; // 'all', 'verified', 'sample'
  int _selectedTabIndex = 0;
  Future<List<Map<String, dynamic>>>? _usersFuture;

  void _refreshUsers() {
    setState(() {
      _usersFuture = context.read<CropViewModel>().getAllUsers();
    });
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final cropVM = context.read<CropViewModel>();
      cropVM.fetchCrops();
      cropVM.loadSavedCrops();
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
    final savedCount = cropVM.savedCrops.length;

    // Keep index within bounds when switching between Farmer (3 tabs) and Admin (4 tabs)
    final maxIndex = isAdmin ? 3 : 2;
    if (_selectedTabIndex > maxIndex) {
      _selectedTabIndex = 0;
    }

    Widget currentBody;
    if (isAdmin) {
      switch (_selectedTabIndex) {
        case 0:
          currentBody = _buildMainDashboard(context, authVM, cropVM, true);
          break;
        case 1:
          currentBody = _buildSavedCropsTab(context, cropVM);
          break;
        case 2:
          currentBody = _buildAdminUsersTab(context, authVM, cropVM);
          break;
        default:
          currentBody = _buildAccountTab(context, authVM, cropVM, true);
      }
    } else {
      switch (_selectedTabIndex) {
        case 0:
          currentBody = _buildMainDashboard(context, authVM, cropVM, false);
          break;
        case 1:
          currentBody = _buildSavedCropsTab(context, cropVM);
          break;
        default:
          currentBody = _buildAccountTab(context, authVM, cropVM, false);
      }
    }

    return Scaffold(
      body: currentBody,
      floatingActionButton: isAdmin && _selectedTabIndex == 0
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
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedTabIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedTabIndex = index);
          if (index == 1) {
            cropVM.loadSavedCrops();
          } else if (isAdmin && index == 2 && _usersFuture == null) {
            _refreshUsers();
          }
        },
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFE8F5E9),
        destinations: isAdmin
            ? [
                const NavigationDestination(
                  icon: Icon(Icons.dashboard_outlined),
                  selectedIcon: Icon(Icons.dashboard, color: Color(0xFF1B5E20)),
                  label: 'គ្រប់គ្រង',
                ),
                NavigationDestination(
                  icon: Badge(
                    isLabelVisible: savedCount > 0,
                    label: Text('$savedCount'),
                    child: const Icon(Icons.bookmark_border),
                  ),
                  selectedIcon: Badge(
                    isLabelVisible: savedCount > 0,
                    label: Text('$savedCount'),
                    child: const Icon(Icons.bookmark, color: Color(0xFF1B5E20)),
                  ),
                  label: 'រក្សាទុក',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.people_outline),
                  selectedIcon: Icon(Icons.people, color: Color(0xFF1B5E20)),
                  label: 'អ្នកប្រើប្រាស់',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.admin_panel_settings_outlined),
                  selectedIcon: Icon(
                    Icons.admin_panel_settings,
                    color: Color(0xFF1B5E20),
                  ),
                  label: 'គណនី',
                ),
              ]
            : [
                const NavigationDestination(
                  icon: Icon(Icons.explore_outlined),
                  selectedIcon: Icon(Icons.explore, color: Color(0xFF1B5E20)),
                  label: 'រុករកដំណាំ',
                ),
                NavigationDestination(
                  icon: Badge(
                    isLabelVisible: savedCount > 0,
                    label: Text('$savedCount'),
                    child: const Icon(Icons.bookmark_border),
                  ),
                  selectedIcon: Badge(
                    isLabelVisible: savedCount > 0,
                    label: Text('$savedCount'),
                    child: const Icon(Icons.bookmark, color: Color(0xFF1B5E20)),
                  ),
                  label: 'រក្សាទុក',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.person_outline),
                  selectedIcon: Icon(Icons.person, color: Color(0xFF1B5E20)),
                  label: 'គណនី',
                ),
              ],
      ),
    );
  }

  // --- TAB 0: Main Dashboard (Farmer Explore or Admin Manage) ---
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
          SliverAppBar(
            expandedHeight: 170,
            pinned: true,
            backgroundColor: const Color(0xFF1B5E20),
            foregroundColor: Colors.white,
            title: Text(
              isAdmin ? 'Admin Control Center' : 'Smart Agri Cambodia',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.qr_code_scanner),
                tooltip: 'ផ្ទៀងផ្ទាត់គ្រាប់ពូជ (QR)',
                onPressed: () => context.push('/verify-seed'),
              ),
              IconButton(
                icon: const Icon(Icons.refresh),
                tooltip: 'ធ្វើបច្ចុប្បន្នភាព',
                onPressed: () => cropVM.fetchCrops(),
              ),
              if (!authVM.isAuthenticated)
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
                padding: const EdgeInsets.fromLTRB(20, 90, 20, 16),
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

          if (isAdmin)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                child: _buildAdminKpiRow(cropVM.crops),
              ),
            ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              child: Column(
                children: [
                  TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'ស្វែងរកដំណាំ (ឧ. ស្រូវ, Rice, ពោត)...',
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
                        : _buildFarmerCropCard(context, crop, cropVM);
                  },
                  childCount: filteredCrops.length,
                ),
              ),
            ),
        ],
      ),
    );
  }

  // --- TAB 1: Dedicated Saved / Offline Crops Screen (For Both Farmer & Admin) ---
  Widget _buildSavedCropsTab(BuildContext context, CropViewModel cropVM) {
    final saved = cropVM.savedCrops;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'ដំណាំបានរក្សាទុក (${saved.length})',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF1B5E20),
        foregroundColor: Colors.white,
      ),
      body: saved.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: const BoxDecoration(
                        color: Color(0xFFE8F5E9),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.bookmark_add_outlined,
                        size: 52,
                        color: Color(0xFF1B5E20),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'មិនទាន់មានដំណាំដែលបានរក្សាទុកទេ',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'ចុចរូបសញ្ញា Bookmark លើដំណាំណាមួយ ដើម្បីរក្សាទុកមើលនៅពេលគ្មានសេវាអ៊ីនធឺណិត (Offline)។',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey.shade600, height: 1.5),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1B5E20),
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => setState(() => _selectedTabIndex = 0),
                      icon: const Icon(Icons.explore),
                      label: const Text('ទៅរុករកដំណាំ'),
                    ),
                  ],
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: saved.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F5E9),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFA5D6A7)),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.offline_pin, color: Color(0xFF1B5E20)),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'ទិន្នន័យទាំងនេះត្រូវបានរក្សាទុកក្នុងទូរស័ព្ទ ហើយអាចបើកមើលបានទោះគ្មានអ៊ីនធឺណិតក៏ដោយ។',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: Color(0xFF1B5E20),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                final crop = saved[index - 1];
                return FutureBuilder<Set<int>>(
                  future: crop.id != null
                      ? _cacheService.getCompletedSteps(crop.id!)
                      : Future.value({}),
                  builder: (context, snapshot) {
                    final completedCount = snapshot.data?.length ?? 0;
                    final totalSteps = crop.cultivationGuides.length;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => context.push('/crop-detail', extra: crop),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              Container(
                                width: 54,
                                height: 54,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE8F5E9),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.spa,
                                  color: Color(0xFF1B5E20),
                                  size: 28,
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
                                      totalSteps > 0
                                          ? 'វឌ្ឍនភាពដាំដុះ៖ $completedCount / $totalSteps ជំហាន'
                                          : 'រក្សាទុក Offline រួចរាល់',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        color: Colors.grey.shade700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: Icon(
                                  Icons.bookmark_remove_outlined,
                                  color: Colors.red.shade700,
                                ),
                                tooltip: 'ដកចេញពីរក្សាទុក',
                                onPressed: () async {
                                  await cropVM.toggleBookmark(crop);
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'បានដក "${crop.nameKh}" ចេញពីបញ្ជីរក្សាទុក',
                                        ),
                                      ),
                                    );
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }

  // --- Admin Users & Roles Tab ---
  Widget _buildAdminUsersTab(
    BuildContext context,
    AuthViewModel authVM,
    CropViewModel cropVM,
  ) {
    _usersFuture ??= cropVM.getAllUsers();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'គ្រប់គ្រងអ្នកប្រើប្រាស់ (Users)',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF1B5E20),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshUsers,
          ),
        ],
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _usersFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('${snapshot.error}', textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: _refreshUsers,
                      icon: const Icon(Icons.refresh),
                      label: const Text('ព្យាយាមម្តងទៀត'),
                    ),
                  ],
                ),
              ),
            );
          }
          final users = snapshot.data ?? [];
          if (users.isEmpty) {
            return const Center(child: Text('មិនមានអ្នកប្រើប្រាស់ទេ។'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: users.length,
            itemBuilder: (context, index) {
              final user = users[index];
              final isTargetAdmin = user['role'] == 'admin';
              final isSelf = user['email'] == authVM.user?.email;

              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: isTargetAdmin
                        ? const Color(0xFFE8F5E9)
                        : Colors.grey.shade200,
                    child: Icon(
                      isTargetAdmin ? Icons.admin_panel_settings : Icons.person,
                      color: isTargetAdmin
                          ? const Color(0xFF1B5E20)
                          : Colors.grey.shade700,
                    ),
                  ),
                  title: Text(
                    user['name'] ?? '',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(user['email'] ?? ''),
                  trailing: isSelf
                      ? const Chip(label: Text('អ្នក (You)'))
                      : OutlinedButton(
                          onPressed: () async {
                            final newRole = isTargetAdmin ? 'farmer' : 'admin';
                            try {
                              await cropVM.updateUserRole(user['id'], newRole);
                              if (!context.mounted) return;
                              _refreshUsers();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'បានប្តូរតួនាទីទៅជា ${newRole.toUpperCase()}',
                                  ),
                                ),
                              );
                            } catch (e) {
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(e.toString()),
                                  backgroundColor: Colors.red.shade700,
                                ),
                              );
                            }
                          },
                          child: Text(isTargetAdmin ? 'ប្តូរជា Farmer' : 'តំឡើង Admin'),
                        ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  // --- Account / Profile Tab (Unified for Farmer & Admin) ---
  Widget _buildAccountTab(
    BuildContext context,
    AuthViewModel authVM,
    CropViewModel cropVM,
    bool isAdmin,
  ) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          isAdmin ? 'គណនីអ្នកគ្រប់គ្រង' : 'គណនីរបស់ខ្ញុំ',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF1B5E20),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 36,
                      backgroundColor: const Color(0xFFE8F5E9),
                      child: Icon(
                        isAdmin ? Icons.admin_panel_settings : Icons.agriculture,
                        size: 40,
                        color: const Color(0xFF1B5E20),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      authVM.isAuthenticated
                          ? (authVM.user?.name ?? 'User')
                          : 'ភ្ញៀវ (Guest Farmer)',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      authVM.isAuthenticated
                          ? (authVM.user?.email ?? '')
                          : 'មិនទាន់បានចូលគណនីនៅឡើយទេ',
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                    const SizedBox(height: 12),
                    Chip(
                      label: Text(
                        isAdmin
                            ? 'ROLE: ADMINISTRATOR'
                            : authVM.isAuthenticated
                                ? 'ROLE: FARMER'
                                : 'GUEST MODE',
                        style: const TextStyle(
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
            const SizedBox(height: 14),
            Card(
              child: ListTile(
                leading: const Icon(Icons.bookmark, color: Color(0xFF1B5E20)),
                title: const Text('ដំណាំរក្សាទុក Offline'),
                subtitle: Text('មាន ${cropVM.savedCrops.length} ដំណាំក្នុងទូរស័ព្ទ'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => setState(() => _selectedTabIndex = 1),
              ),
            ),
            const SizedBox(height: 10),
            Card(
              child: ListTile(
                leading: const Icon(Icons.qr_code_scanner, color: Color(0xFF1B5E20)),
                title: const Text('ផ្ទៀងផ្ទាត់ប្រភពគ្រាប់ពូជ (QR)'),
                subtitle: const Text('ស្កេន ឬបញ្ចូលកូដគ្រាប់ពូជដើម្បីពិនិត្យភាពត្រឹមត្រូវ'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => context.push('/verify-seed'),
              ),
            ),
            const Spacer(),
            if (authVM.isAuthenticated)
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
                      setState(() => _selectedTabIndex = 0);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('បានចាកចេញពីគណនី')),
                      );
                    }
                  },
                  icon: const Icon(Icons.logout),
                  label: const Text('ចាកចេញពីគណនី (Logout)'),
                ),
              )
            else
              SizedBox(
                height: 50,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1B5E20),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () => context.push('/login'),
                  icon: const Icon(Icons.login),
                  label: const Text('ចូលគណនី ឬ ចុះឈ្មោះ'),
                ),
              ),
          ],
        ),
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

  Widget _buildFarmerCropCard(
    BuildContext context,
    CropModel crop,
    CropViewModel cropVM,
  ) {
    final isBookmarked = cropVM.isCropBookmarked(crop.id);

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/crop-detail', extra: crop),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 105,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (crop.imageUrl != null && crop.imageUrl!.isNotEmpty)
                    Image.network(
                      crop.imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => _buildCardGradient(crop),
                    )
                  else
                    _buildCardGradient(crop),
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.25),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.spa, color: Colors.white, size: 24),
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
                                crop.isVerified
                                    ? Icons.verified
                                    : Icons.info_outline,
                                size: 14,
                                color: crop.isVerified
                                    ? const Color(0xFF1B5E20)
                                    : Colors.orange.shade800,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                crop.isVerified
                                    ? 'ទិន្នន័យផ្លូវការ'
                                    : 'ទិន្នន័យសាកល្បង',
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
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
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
                      IconButton(
                        icon: Icon(
                          isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                          color: const Color(0xFF1B5E20),
                        ),
                        tooltip: isBookmarked ? 'ដកចេញពីរក្សាទុក' : 'រក្សាទុក Offline',
                        onPressed: () async {
                          final saved = await cropVM.toggleBookmark(crop);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  saved
                                      ? 'បានរក្សាទុក "${crop.nameKh}" សម្រាប់មើល Offline'
                                      : 'បានដក "${crop.nameKh}" ចេញពីបញ្ជីរក្សាទុក',
                                ),
                                action: saved
                                    ? SnackBarAction(
                                        label: 'មើលឥឡូវ',
                                        textColor: Colors.amberAccent,
                                        onPressed: () =>
                                            setState(() => _selectedTabIndex = 1),
                                      )
                                    : null,
                              ),
                            );
                          }
                        },
                      ),
                    ],
                  ),
                  if (crop.scientificName != null) ...[
                    Text(
                      crop.scientificName!,
                      style: TextStyle(
                        fontStyle: FontStyle.italic,
                        color: Colors.grey.shade600,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 6),
                  ],
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Text(
                      crop.descriptionKh,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Colors.grey.shade800, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCardGradient(CropModel crop) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: crop.isVerified
              ? [const Color(0xFF2E7D32), const Color(0xFF66BB6A)]
              : [const Color(0xFF455A64), const Color(0xFF78909C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
    );
  }

  Widget _buildAdminCropCard(
    BuildContext context,
    CropModel crop,
    CropViewModel cropVM,
  ) {
    final isBookmarked = cropVM.isCropBookmarked(crop.id);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.push('/crop-detail', extra: crop),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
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
              IconButton(
                icon: Icon(
                  isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                  color: const Color(0xFF1B5E20),
                ),
                tooltip: 'រក្សាទុក Offline',
                onPressed: () async {
                  final saved = await cropVM.toggleBookmark(crop);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          saved
                              ? 'បានរក្សាទុក "${crop.nameKh}"'
                              : 'បានដក "${crop.nameKh}" ចេញពីរក្សាទុក',
                        ),
                        action: saved
                            ? SnackBarAction(
                                label: 'មើលឥឡូវ',
                                textColor: Colors.amberAccent,
                                onPressed: () =>
                                    setState(() => _selectedTabIndex = 1),
                              )
                            : null,
                      ),
                    );
                  }
                },
              ),
              IconButton(
                icon: Icon(Icons.edit_outlined, color: Colors.blue.shade700),
                tooltip: 'កែប្រែ',
                onPressed: () => context.push('/edit-crop', extra: crop),
              ),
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