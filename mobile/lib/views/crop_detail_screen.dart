import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/crop_model.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/crop_viewmodel.dart';

class CropDetailScreen extends StatefulWidget {
  final CropModel crop;

  const CropDetailScreen({super.key, required this.crop});

  @override
  State<CropDetailScreen> createState() => _CropDetailScreenState();
}

class _CropDetailScreenState extends State<CropDetailScreen> {
  late CropModel _currentCrop;
  bool _isLoadingDetail = true;

  @override
  void initState() {
    super.initState();
    _currentCrop = widget.crop;
    _fetchDetail();
  }

  Future<void> _fetchDetail() async {
    if (widget.crop.id == null) {
      if (mounted) setState(() => _isLoadingDetail = false);
      return;
    }
    final fullCrop = await context
        .read<CropViewModel>()
        .fetchCropDetail(widget.crop.id!);
    if (mounted) {
      setState(() {
        if (fullCrop != null) {
          _currentCrop = fullCrop;
        }
        _isLoadingDetail = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = context.watch<AuthViewModel>().isAdmin;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        body: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) {
            return [
              SliverAppBar(
                expandedHeight: 220,
                pinned: true,
                backgroundColor: const Color(0xFF1B5E20),
                foregroundColor: Colors.white,
                title: Text(
                  _currentCrop.nameKh,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                actions: [
                  if (isAdmin) ...[
                    IconButton(
                      icon: const Icon(Icons.edit_outlined),
                      tooltip: 'កែប្រែដំណាំ',
                      onPressed: () =>
                          context.push('/edit-crop', extra: _currentCrop),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      tooltip: 'លុបដំណាំ',
                      onPressed: () => _confirmDelete(context),
                    ),
                  ],
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: _currentCrop.isVerified
                            ? [const Color(0xFF1B5E20), const Color(0xFF43A047)]
                            : [const Color(0xFF37474F), const Color(0xFF607D8B)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    padding: const EdgeInsets.fromLTRB(20, 88, 20, 56),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.eco,
                                color: Colors.white,
                                size: 28,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${_currentCrop.nameKh} (${_currentCrop.nameEn})',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  if (_currentCrop.scientificName != null)
                                    Text(
                                      _currentCrop.scientificName!,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: Colors.white.withValues(alpha: 0.9),
                                        fontStyle: FontStyle.italic,
                                        fontSize: 14,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                bottom: const TabBar(
                  indicatorColor: Colors.white,
                  indicatorWeight: 3,
                  labelColor: Colors.white,
                  unselectedLabelColor: Colors.white70,
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                  tabs: [
                    Tab(text: 'ទូទៅ'),
                    Tab(text: 'ការដាំដុះ'),
                    Tab(text: 'សត្វល្អិត & ជំងឺ'),
                  ],
                ),
              ),
            ];
          },
          body: TabBarView(
            children: [
              _buildOverviewTab(),
              _buildCultivationTab(),
              _buildPestsTab(),
            ],
          ),
        ),
      ),
    );
  }

  // Tab 1: Overview & Verification Metadata
  Widget _buildOverviewTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Verification Status Card
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: _currentCrop.isVerified
                  ? const Color(0xFFE8F5E9)
                  : Colors.orange.shade50,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: _currentCrop.isVerified
                    ? const Color(0xFF2E7D32)
                    : Colors.orange.shade400,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  _currentCrop.isVerified ? Icons.verified : Icons.science_outlined,
                  color: _currentCrop.isVerified
                      ? const Color(0xFF1B5E20)
                      : Colors.orange.shade800,
                  size: 26,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _currentCrop.isVerified
                            ? 'ទិន្នន័យផ្លូវការ (Verified Source)'
                            : 'ទិន្នន័យសាកល្បង (Sample Data)',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: _currentCrop.isVerified
                              ? const Color(0xFF1B5E20)
                              : Colors.orange.shade900,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'ប្រភព៖ ${_currentCrop.sourceName}',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade800,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // General Agronomic Description
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.description_outlined, color: Color(0xFF1B5E20)),
                      SizedBox(width: 8),
                      Text(
                        'សេចក្តីពិពណ៌នាអំពីដំណាំ',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  Text(
                    _currentCrop.descriptionKh,
                    style: const TextStyle(fontSize: 15, height: 1.7),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Tab 2: Stage-by-Stage Cultivation Timeline
  Widget _buildCultivationTab() {
    if (_isLoadingDetail) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_currentCrop.cultivationGuides.isEmpty) {
      return const Center(
        child: Text(
          'មិនទាន់មានទិន្នន័យណែនាំការដាំដុះនៅឡើយទេ។',
          style: TextStyle(color: Colors.grey, fontSize: 15),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _currentCrop.cultivationGuides.length,
      itemBuilder: (context, index) {
        final guide = _currentCrop.cultivationGuides[index];
        final isLast = index == _currentCrop.cultivationGuides.length - 1;

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Timeline Stepper Column
              Column(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: const Color(0xFF1B5E20),
                    child: Text(
                      '${guide.stepOrder}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  if (!isLast)
                    Expanded(
                      child: Container(
                        width: 2.5,
                        color: const Color(0xFFA5D6A7),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 12),
              // Stage Instruction Card
              Expanded(
                child: Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          guide.stageNameKh,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Color(0xFF1B5E20),
                          ),
                        ),
                        if (guide.durationDays != null) ...[
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE8F5E9),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.schedule,
                                  size: 14,
                                  color: Color(0xFF1B5E20),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'រយៈពេល៖ ប្រហែល ${guide.durationDays} ថ្ងៃ',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF1B5E20),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 10),
                        Text(
                          guide.instructionsKh,
                          style: const TextStyle(fontSize: 14.5, height: 1.6),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // Tab 3: Pests & Diseases Expandable Cards
  Widget _buildPestsTab() {
    if (_isLoadingDetail) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_currentCrop.pestsDiseases.isEmpty) {
      return const Center(
        child: Text(
          'មិនទាន់មានទិន្នន័យសត្វល្អិត និងជំងឺនៅឡើយទេ។',
          style: TextStyle(color: Colors.grey, fontSize: 15),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _currentCrop.pestsDiseases.length,
      itemBuilder: (context, index) {
        final item = _currentCrop.pestsDiseases[index];
        final isPest = item.type == 'pest';
        final accentColor =
            isPest ? Colors.amber.shade800 : Colors.red.shade800;

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          clipBehavior: Clip.antiAlias,
          child: ExpansionTile(
            initiallyExpanded: true,
            leading: CircleAvatar(
              backgroundColor: accentColor.withValues(alpha: 0.12),
              child: Icon(
                isPest ? Icons.bug_report : Icons.coronavirus_outlined,
                color: accentColor,
              ),
            ),
            title: Text(
              item.nameKh,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: accentColor,
                fontSize: 15.5,
              ),
            ),
            subtitle: Text(
              isPest ? 'ប្រភេទ៖ សត្វល្អិតបំផ្លាញ' : 'ប្រភេទ៖ ជំងឺដំណាំ',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Divider(),
                    _buildAdvisoryRow(
                      Icons.visibility_outlined,
                      'រោគសញ្ញា',
                      item.symptomsKh,
                      Colors.orange.shade800,
                    ),
                    const SizedBox(height: 10),
                    _buildAdvisoryRow(
                      Icons.shield_outlined,
                      'វិធីការពារ',
                      item.preventionKh,
                      const Color(0xFF1B5E20),
                    ),
                    const SizedBox(height: 10),
                    _buildAdvisoryRow(
                      Icons.healing_outlined,
                      'វិធីព្យាបាល',
                      item.treatmentKh,
                      Colors.blue.shade800,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAdvisoryRow(
    IconData icon,
    String title,
    String content,
    Color color,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 19, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: DefaultTextStyle.of(context).style.copyWith(
                    fontSize: 14,
                    height: 1.5,
                  ),
              children: [
                TextSpan(
                  text: '$title៖ ',
                  style: TextStyle(fontWeight: FontWeight.bold, color: color),
                ),
                TextSpan(text: content),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('បញ្ជាក់ការលុប'),
        content: Text(
          'តើអ្នកពិតជាចង់លុបព័ត៌មានដំណាំ "${_currentCrop.nameKh}" មែនទេ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('បោះបង់'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(ctx);
              if (_currentCrop.id != null) {
                final viewModel = context.read<CropViewModel>();
                final success = await viewModel.deleteCrop(_currentCrop.id!);
                if (!context.mounted) return;
                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('លុបទិន្នន័យបានជោគជ័យ')),
                  );
                  context.pop();
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        viewModel.errorMessage ?? 'មានបញ្ហាក្នុងការលុបទិន្នន័យ',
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
}