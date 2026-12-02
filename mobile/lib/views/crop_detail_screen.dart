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
    return Scaffold(
      appBar: AppBar(
        title: Text(_currentCrop.nameKh),
        backgroundColor: Colors.blue.shade800,
        foregroundColor: Colors.white,
        actions: [
          if (context.watch<AuthViewModel>().isAdmin) ...[
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => context.push('/edit-crop', extra: _currentCrop),
            ),
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () => _confirmDelete(context),
            ),
          ],
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${_currentCrop.nameKh} (${_currentCrop.nameEn})',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            if (_currentCrop.scientificName != null) ...[
              const SizedBox(height: 4),
              Text(
                'ឈ្មោះវិទ្យាសាស្ត្រ៖ ${_currentCrop.scientificName}',
                style: TextStyle(
                  fontSize: 16,
                  fontStyle: FontStyle.italic,
                  color: Colors.grey.shade700,
                ),
              ),
            ],
            const SizedBox(height: 16),

            // ស្លាកប្រភពទិន្នន័យ
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: _currentCrop.isVerified
                    ? Colors.green.shade50
                    : Colors.orange.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: _currentCrop.isVerified ? Colors.green : Colors.orange,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    _currentCrop.isVerified ? Icons.verified : Icons.info_outline,
                    color: _currentCrop.isVerified ? Colors.green : Colors.orange,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'ប្រភព៖ ${_currentCrop.sourceName} (${_currentCrop.isVerified ? "ទិន្នន័យផ្លូវការ" : "ទិន្នន័យសាកល្បង"})',
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 32),

            const Text(
              'ព័ត៌មានទូទៅ',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              _currentCrop.descriptionKh,
              style: const TextStyle(fontSize: 16, height: 1.6),
            ),
            const SizedBox(height: 24),

            if (_isLoadingDetail)
              const Center(child: CircularProgressIndicator())
            else ...[
              // ផ្នែកទី ១៖ ការណែនាំអំពីការដាំដុះ
              const Text(
                'ការណែនាំអំពីការដាំដុះតាមដំណាក់កាល',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              if (_currentCrop.cultivationGuides.isEmpty)
                const Text('មិនទាន់មានទិន្នន័យណែនាំការដាំដុះនៅឡើយទេ។')
              else
                ..._currentCrop.cultivationGuides.map(
                  (guide) => Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            guide.stageNameKh,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.green.shade800,
                              fontSize: 16,
                            ),
                          ),
                          if (guide.durationDays != null)
                            Text(
                              'រយៈពេល៖ ប្រហែល ${guide.durationDays} ថ្ងៃ',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          const SizedBox(height: 6),
                          Text(guide.instructionsKh, style: const TextStyle(height: 1.5)),
                        ],
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 24),

              // ផ្នែកទី ២៖ សត្វល្អិត និងជំងឺដំណាំ
              const Text(
                'សត្វល្អិត និងជំងឺដំណាំ',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              if (_currentCrop.pestsDiseases.isEmpty)
                const Text('មិនទាន់មានទិន្នន័យសត្វល្អិត និងជំងឺនៅឡើយទេ។')
              else
                ..._currentCrop.pestsDiseases.map(
                  (pest) => Card(
                    color: Colors.red.shade50,
                    margin: const EdgeInsets.only(bottom: 10),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            pest.nameKh,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.red.shade900,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text('• រោគសញ្ញា៖ ${pest.symptomsKh}'),
                          const SizedBox(height: 4),
                          Text('• វិធីការពារ៖ ${pest.preventionKh}'),
                          const SizedBox(height: 4),
                          Text('• វិធីព្យាបាល៖ ${pest.treatmentKh}'),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('បញ្ជាក់ការលុប'),
        content: Text('តើអ្នកពិតជាចង់លុបព័ត៌មានដំណាំ "${_currentCrop.nameKh}" មែនទេ?'),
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