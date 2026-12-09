import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/crop_model.dart';
import '../services/offline_cache_service.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/crop_viewmodel.dart';

import '../widgets/farming_tools_sheet.dart';

class CropDetailScreen extends StatefulWidget {
  final CropModel crop;

  const CropDetailScreen({super.key, required this.crop});

  @override
  State<CropDetailScreen> createState() => _CropDetailScreenState();
}

class _CropDetailScreenState extends State<CropDetailScreen> {
  final OfflineCacheService _cacheService = OfflineCacheService();

  late CropModel _currentCrop;
  bool _isLoadingDetail = true;
  bool _detailFetchFailed = false;
  bool _isUsingOfflineCache = false;
  Set<int> _completedSteps = {};
  String _pestFilter = 'all'; // 'all', 'pest', 'disease'
  DateTime? _plantingDate;

  @override
  void initState() {
    super.initState();
    _currentCrop = widget.crop;
    _loadChecklist();
    _loadPlantingDate();
    _fetchDetail();
  }

  Future<void> _loadPlantingDate() async {
    if (widget.crop.id == null) return;
    final dt = await _cacheService.getPlantingDate(widget.crop.id!);
    if (mounted) setState(() => _plantingDate = dt);
  }

  Future<void> _pickPlantingDate() async {
    if (_currentCrop.id == null) return;
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _plantingDate ?? now,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 2),
    );
    if (picked == null) return;
    await _cacheService.savePlantingDate(_currentCrop.id!, picked);
    if (mounted) setState(() => _plantingDate = picked);
  }

  Future<void> _clearPlantingDate() async {
    if (_currentCrop.id == null) return;
    await _cacheService.savePlantingDate(_currentCrop.id!, null);
    if (mounted) setState(() => _plantingDate = null);
  }

  String _formatKhDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }


  Future<void> _showGuideModal({CultivationGuideModel? existing}) async {
    final formKey = GlobalKey<FormState>();
    final stageCtrl = TextEditingController(text: existing?.stageNameKh ?? '');
    final orderCtrl = TextEditingController(
      text: (existing?.stepOrder ?? (_currentCrop.cultivationGuides.length + 1))
          .toString(),
    );
    final daysCtrl = TextEditingController(
      text: existing?.durationDays?.toString() ?? '',
    );
    final instrCtrl = TextEditingController(text: existing?.instructionsKh ?? '');
    final cropVM = context.read<CropViewModel>();

    try {
      await showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (ctx) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    existing == null
                        ? 'បន្ថែមដំណាក់កាលដាំដុះ'
                        : 'កែប្រែដំណាក់កាលដាំដុះ',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: orderCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'លំដាប់ជំហាន (Step Order) *',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) {
                      final parsed = int.tryParse((v ?? '').trim());
                      if (parsed == null || parsed < 1) {
                        return 'សូមបញ្ចូលលំដាប់ជំហានត្រឹមត្រូវ (>= 1)';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: stageCtrl,
                    decoration: const InputDecoration(
                      labelText: 'ឈ្មោះដំណាក់កាល *',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'សូមបញ្ចូលឈ្មោះដំណាក់កាល'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: daysCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'រយៈពេល (ថ្ងៃ - ស្រេចចិត្ត)',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) {
                      final text = (v ?? '').trim();
                      if (text.isEmpty) return null;
                      final parsed = int.tryParse(text);
                      if (parsed == null || parsed < 1) {
                        return 'រយៈពេលត្រូវតែជាលេខវិជ្ជមាន';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: instrCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'ការណែនាំលម្អិត *',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'សូមបញ្ចូលការណែនាំលម្អិត'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1B5E20),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: () async {
                      if (!formKey.currentState!.validate() ||
                          _currentCrop.id == null) {
                        return;
                      }
                      final payload = {
                        'step_order': int.parse(orderCtrl.text.trim()),
                        'stage_name_kh': stageCtrl.text.trim(),
                        'duration_days': int.tryParse(daysCtrl.text.trim()),
                        'instructions_kh': instrCtrl.text.trim(),
                      };
                      try {
                        await cropVM.saveCultivationGuide(
                          guideId: existing?.id,
                          cropId: _currentCrop.id!,
                          data: payload,
                        );
                        if (ctx.mounted) Navigator.pop(ctx);
                        await _fetchDetail();
                      } catch (e) {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(e.toString()),
                              backgroundColor: Colors.red.shade700,
                            ),
                          );
                        }
                      }
                    },
                    child: const Text('រក្សាទុក'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    } finally {
      stageCtrl.dispose();
      orderCtrl.dispose();
      daysCtrl.dispose();
      instrCtrl.dispose();
    }
  }

  Future<void> _showPestModal({PestDiseaseModel? existing}) async {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: existing?.nameKh ?? '');
    final sympCtrl = TextEditingController(text: existing?.symptomsKh ?? '');
    final prevCtrl = TextEditingController(text: existing?.preventionKh ?? '');
    final treatCtrl = TextEditingController(text: existing?.treatmentKh ?? '');
    String selectedType = existing?.type ?? 'pest';
    final cropVM = context.read<CropViewModel>();

    try {
      await showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (ctx) => StatefulBuilder(
          builder: (ctx, setModalState) => Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              20,
              20,
              MediaQuery.of(ctx).viewInsets.bottom + 20,
            ),
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      existing == null
                          ? 'បន្ថែមសត្វល្អិត ឬជំងឺ'
                          : 'កែប្រែសត្វល្អិត ឬជំងឺ',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      initialValue: selectedType,
                      decoration: const InputDecoration(
                        labelText: 'ប្រភេទ *',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'pest',
                          child: Text('សត្វល្អិត (Pest)'),
                        ),
                        DropdownMenuItem(
                          value: 'disease',
                          child: Text('ជំងឺដំណាំ (Disease)'),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) setModalState(() => selectedType = v);
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'ឈ្មោះសត្វល្អិត ឬជំងឺ *',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'សូមបញ្ចូលឈ្មោះសត្វល្អិត ឬជំងឺ'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: sympCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'រោគសញ្ញា *',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'សូមបញ្ចូលរោគសញ្ញា'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: prevCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'វិធីការពារ *',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'សូមបញ្ចូលវិធីការពារ'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: treatCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'វិធីព្យាបាល *',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'សូមបញ្ចូលវិធីព្យាបាល'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1B5E20),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: () async {
                        if (!formKey.currentState!.validate() ||
                            _currentCrop.id == null) {
                          return;
                        }
                        final payload = {
                          'type': selectedType,
                          'name_kh': nameCtrl.text.trim(),
                          'symptoms_kh': sympCtrl.text.trim(),
                          'prevention_kh': prevCtrl.text.trim(),
                          'treatment_kh': treatCtrl.text.trim(),
                        };
                        try {
                          await cropVM.savePestDisease(
                            pestId: existing?.id,
                            cropId: _currentCrop.id!,
                            data: payload,
                          );
                          if (ctx.mounted) Navigator.pop(ctx);
                          await _fetchDetail();
                        } catch (e) {
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(e.toString()),
                                backgroundColor: Colors.red.shade700,
                              ),
                            );
                          }
                        }
                      },
                      child: const Text('រក្សាទុក'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    } finally {
      nameCtrl.dispose();
      sympCtrl.dispose();
      prevCtrl.dispose();
      treatCtrl.dispose();
    }
  }

  Future<void> _loadChecklist() async {
    if (widget.crop.id == null) return;
    final steps = await _cacheService.getCompletedSteps(widget.crop.id!);
    if (mounted) setState(() => _completedSteps = steps);
  }

  Future<void> _fetchDetail() async {
    if (widget.crop.id == null) return;
    setState(() {
      _isLoadingDetail = true;
      _detailFetchFailed = false;
      _isUsingOfflineCache = false;
    });

    try {
      final cropVM = context.read<CropViewModel>();
      final fullCrop = await cropVM.fetchCropDetailStrict(widget.crop.id!);
      if (fullCrop.id != null && await _cacheService.isCropSaved(fullCrop.id!)) {
        await _cacheService.saveOrUpdateOfflineCrop(fullCrop);
      }
      if (mounted) {
        setState(() {
          _currentCrop = fullCrop;
          _isLoadingDetail = false;
        });
      }
    } catch (_) {
      final cached = await _cacheService.getCachedCropById(widget.crop.id!);
      if (mounted) {
        setState(() {
          if (cached != null) {
            _currentCrop = cached;
            _isUsingOfflineCache = true;
          } else {
            _detailFetchFailed = true;
          }
          _isLoadingDetail = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = context.watch<AuthViewModel>().isAdmin;
    final cropVM = context.watch<CropViewModel>();
    final isBookmarked = cropVM.isCropBookmarked(_currentCrop.id);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        body: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) {
            return [
              SliverAppBar(
                expandedHeight: 210,
                pinned: true,
                backgroundColor: const Color(0xFF1B5E20),
                foregroundColor: Colors.white,
                title: Text(
                  _currentCrop.nameKh,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.calculate_outlined),
                    tooltip: 'គណនាគ្រាប់ពូជ & ជី',
                    onPressed: () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                        ),
                        builder: (_) => FarmingCalculatorSheet(cropNameKh: _currentCrop.nameKh),
                      );
                    },
                  ),
                  IconButton(
                    icon: Icon(
                      isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                    ),
                    
                    tooltip: isBookmarked ? 'ដកចេញពីរក្សាទុក' : 'រក្សាទុក Offline',
                    onPressed: () async {
                      final saved = await cropVM.toggleBookmark(_currentCrop);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              saved
                                  ? 'បានរក្សាទុក "${_currentCrop.nameKh}" សម្រាប់មើល Offline'
                                  : 'បានដក "${_currentCrop.nameKh}" ចេញពីបញ្ជីរក្សាទុក',
                            ),
                          ),
                        );
                      }
                    },
                  ),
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
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (_currentCrop.imageUrl != null &&
                          _currentCrop.imageUrl!.isNotEmpty)
                        Image.network(
                          _currentCrop.imageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => _buildGradientBanner(),
                        )
                      else
                        _buildGradientBanner(),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.black.withValues(alpha: 0.65),
                              Colors.black.withValues(alpha: 0.25),
                            ],
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 88, 20, 56),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              '${_currentCrop.nameKh} (${_currentCrop.nameEn})',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (_currentCrop.scientificName != null)
                              Text(
                                _currentCrop.scientificName!,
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
          body: Column(
            children: [
              if (_isUsingOfflineCache)
                Container(
                  width: double.infinity,
                  color: Colors.amber.shade100,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      Icon(Icons.offline_pin, size: 18, color: Colors.amber.shade900),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'កំពុងបង្ហាញទិន្នន័យរក្សាទុក Offline',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: Colors.amber.shade900,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: _fetchDetail,
                        child: const Text('ភ្ជាប់ឡើងវិញ'),
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: TabBarView(
                  children: [
                    _buildOverviewTab(),
                    _buildCultivationTab(isAdmin),
                    _buildPestsTab(isAdmin),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGradientBanner() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: _currentCrop.isVerified
              ? [const Color(0xFF1B5E20), const Color(0xFF43A047)]
              : [const Color(0xFF37474F), const Color(0xFF607D8B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
    );
  }

  Widget _buildOverviewTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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

  Widget _buildCultivationTab(bool isAdmin) {
    if (_isLoadingDetail) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_detailFetchFailed && _currentCrop.cultivationGuides.isEmpty) {
      return _buildRetryState();
    }

    if (_currentCrop.cultivationGuides.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'មិនទាន់មានទិន្នន័យណែនាំការដាំដុះនៅឡើយទេ។',
              style: TextStyle(color: Colors.grey, fontSize: 15),
            ),
            if (isAdmin) ...[
              const SizedBox(height: 14),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1B5E20),
                  foregroundColor: Colors.white,
                ),
                onPressed: () => _showGuideModal(),
                icon: const Icon(Icons.add),
                label: const Text('បន្ថែមដំណាក់កាលដាំដុះ'),
              ),
            ],
          ],
        ),
      );
    }

    final totalSteps = _currentCrop.cultivationGuides.length;
    final doneCount = _currentCrop.cultivationGuides
        .where((g) => _completedSteps.contains(g.stepOrder))
        .length;
    final totalDurationDays = _currentCrop.cultivationGuides.fold<int>(
      0,
      (sum, g) => sum + (g.durationDays ?? 0),
    );

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: totalSteps + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildPlantingScheduleCard(totalDurationDays),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Text(
                        'បញ្ជីតាមដានការដាំដុះ (Checklist)',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    Chip(
                      label: Text(
                        'រួចរាល់ $doneCount / $totalSteps ជំហាន',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1B5E20),
                        ),
                      ),
                      backgroundColor: const Color(0xFFE8F5E9),
                    ),
                  ],
                ),
                if (isAdmin) ...[
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: OutlinedButton.icon(
                      onPressed: () => _showGuideModal(),
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('បន្ថែមដំណាក់កាល'),
                    ),
                  ),
                ],
              ],
            ),
          );
        }

        final guide = _currentCrop.cultivationGuides[index - 1];
        final isLast = index == totalSteps;
        final isDone = _completedSteps.contains(guide.stepOrder);

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Column(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor:
                        isDone ? Colors.teal : const Color(0xFF1B5E20),
                    child: isDone
                        ? const Icon(Icons.check, color: Colors.white, size: 18)
                        : Text(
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
              Expanded(
                child: Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  color: isDone ? const Color(0xFFF1F8E9) : Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                guide.stageNameKh,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  decoration: isDone
                                      ? TextDecoration.lineThrough
                                      : null,
                                  color: const Color(0xFF1B5E20),
                                ),
                              ),
                            ),
                            Checkbox(
                              value: isDone,
                              activeColor: const Color(0xFF1B5E20),
                              onChanged: (_) async {
                                if (_currentCrop.id != null) {
                                  await _cacheService.toggleStepCompletion(
                                    _currentCrop.id!,
                                    guide.stepOrder,
                                  );
                                  await _loadChecklist();
                                }
                              },
                            ),
                          ],
                        ),
                        if (guide.durationDays != null) ...[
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
                          const SizedBox(height: 8),
                        ],
                        Text(
                          guide.instructionsKh,
                          style: const TextStyle(fontSize: 14.5, height: 1.6),
                        ),
                        if (isAdmin && guide.id != null) ...[
                          const Divider(height: 18),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton.icon(
                                onPressed: () =>
                                    _showGuideModal(existing: guide),
                                icon: const Icon(Icons.edit_outlined, size: 18),
                                label: const Text('កែប្រែ'),
                              ),
                              TextButton.icon(
                                style: TextButton.styleFrom(
                                  foregroundColor: Colors.red.shade700,
                                ),
                                onPressed: () => _confirmDeleteChild(
                                  label: guide.stageNameKh,
                                  onConfirm: () => context
                                      .read<CropViewModel>()
                                      .deleteCultivationGuide(guide.id!),
                                ),
                                icon: const Icon(Icons.delete_outline, size: 18),
                                label: const Text('លុប'),
                              ),
                            ],
                          ),
                        ],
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

  Widget _buildPlantingScheduleCard(int totalDurationDays) {
    final harvestDate = (_plantingDate != null && totalDurationDays > 0)
        ? _plantingDate!.add(Duration(days: totalDurationDays))
        : null;

    return Card(
      color: const Color(0xFFF1F8E9),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            const Icon(Icons.calendar_month, color: Color(0xFF1B5E20)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _plantingDate == null
                        ? 'ថ្ងៃចាប់ផ្តើមដាំដុះ (មិនទាន់កំណត់)'
                        : 'ថ្ងៃចាប់ផ្តើមដាំ៖ ${_formatKhDate(_plantingDate!)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13.5,
                    ),
                  ),
                  if (harvestDate != null)
                    Text(
                      'រំពឹងប្រមូលផល៖ ${_formatKhDate(harvestDate)} ($totalDurationDays ថ្ងៃ)',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: Colors.grey.shade700,
                      ),
                    ),
                ],
              ),
            ),
            if (_plantingDate != null)
              IconButton(
                tooltip: 'លុបថ្ងៃដាំ',
                icon: const Icon(Icons.close, size: 18),
                onPressed: _clearPlantingDate,
              ),
            TextButton(
              onPressed: _pickPlantingDate,
              child: Text(_plantingDate == null ? 'កំណត់ថ្ងៃដាំ' : 'កែថ្ងៃ'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPestsTab(bool isAdmin) {
    if (_isLoadingDetail) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_detailFetchFailed && _currentCrop.pestsDiseases.isEmpty) {
      return _buildRetryState();
    }

    final filtered = _currentCrop.pestsDiseases.where((item) {
      if (_pestFilter == 'pest') return item.type == 'pest';
      if (_pestFilter == 'disease') return item.type == 'disease';
      return true;
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildPestFilterChip('ទាំងអស់', 'all'),
                      const SizedBox(width: 8),
                      _buildPestFilterChip('សត្វល្អិត (Pests)', 'pest'),
                      const SizedBox(width: 8),
                      _buildPestFilterChip('ជំងឺដំណាំ (Diseases)', 'disease'),
                    ],
                  ),
                ),
              ),
              if (isAdmin)
                IconButton(
                  tooltip: 'បន្ថែមសត្វល្អិត ឬជំងឺ',
                  icon: const Icon(
                    Icons.add_circle,
                    color: Color(0xFF1B5E20),
                  ),
                  onPressed: () => _showPestModal(),
                ),
            ],
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? const Center(
                  child: Text(
                    'មិនមានទិន្នន័យសត្វល្អិត ឬជំងឺក្នុងប្រភេទនេះទេ។',
                    style: TextStyle(color: Colors.grey, fontSize: 15),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final item = filtered[index];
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
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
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
                                if (isAdmin && item.id != null) ...[
                                  const Divider(height: 18),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      TextButton.icon(
                                        onPressed: () =>
                                            _showPestModal(existing: item),
                                        icon: const Icon(
                                          Icons.edit_outlined,
                                          size: 18,
                                        ),
                                        label: const Text('កែប្រែ'),
                                      ),
                                      TextButton.icon(
                                        style: TextButton.styleFrom(
                                          foregroundColor: Colors.red.shade700,
                                        ),
                                        onPressed: () => _confirmDeleteChild(
                                          label: item.nameKh,
                                          onConfirm: () => context
                                              .read<CropViewModel>()
                                              .deletePestDisease(item.id!),
                                        ),
                                        icon: const Icon(
                                          Icons.delete_outline,
                                          size: 18,
                                        ),
                                        label: const Text('លុប'),
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Future<void> _confirmDeleteChild({
    required String label,
    required Future<void> Function() onConfirm,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('បញ្ជាក់ការលុប'),
        content: Text('តើអ្នកពិតជាចង់លុប "$label" មែនទេ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('បោះបង់'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('លុប', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      await onConfirm();
      await _fetchDetail();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    }
  }

  Widget _buildPestFilterChip(String label, String value) {
    final isSelected = _pestFilter == value;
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
      onSelected: (_) => setState(() => _pestFilter = value),
    );
  }

  Widget _buildRetryState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.wifi_off, size: 54, color: Colors.red),
            const SizedBox(height: 12),
            const Text(
              'មិនអាចទាញយកទិន្នន័យលម្អិតបានទេ។ សូមពិនិត្យការភ្ជាប់អ៊ីនធឺណិតរបស់អ្នក។',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1B5E20),
                foregroundColor: Colors.white,
              ),
              onPressed: _fetchDetail,
              icon: const Icon(Icons.refresh),
              label: const Text('ព្យាយាមម្តងទៀត (Retry)'),
            ),
          ],
        ),
      ),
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
                final success = await context
                    .read<CropViewModel>()
                    .deleteCrop(_currentCrop.id!);
                if (success && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('លុបទិន្នន័យបានជោគជ័យ')),
                  );
                  context.pop();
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