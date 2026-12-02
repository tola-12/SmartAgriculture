import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/crop_model.dart';
import '../viewmodels/crop_viewmodel.dart';

class CropFormScreen extends StatefulWidget {
  final CropModel? existingCrop; // បើ null = បង្កើតថ្មី, បើមានទិន្នន័យ = កែប្រែ

  const CropFormScreen({super.key, this.existingCrop});

  @override
  State<CropFormScreen> createState() => _CropFormScreenState();
}

class _CropFormScreenState extends State<CropFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameEnController;
  late TextEditingController _nameKhController;
  late TextEditingController _scientificController;
  late TextEditingController _descKhController;
  late TextEditingController _sourceController;
  bool _isVerified = false;

  @override
  void initState() {
    super.initState();
    final crop = widget.existingCrop;
    _nameEnController = TextEditingController(text: crop?.nameEn ?? '');
    _nameKhController = TextEditingController(text: crop?.nameKh ?? '');
    _scientificController = TextEditingController(text: crop?.scientificName ?? '');
    _descKhController = TextEditingController(text: crop?.descriptionKh ?? '');
    _sourceController = TextEditingController(
      text: crop?.sourceName ?? 'Synthetic Sample Data',
    );
    _isVerified = crop?.isVerified ?? false;
  }

  @override
  void dispose() {
    _nameEnController.dispose();
    _nameKhController.dispose();
    _scientificController.dispose();
    _descKhController.dispose();
    _sourceController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    final cropData = CropModel(
      nameEn: _nameEnController.text.trim(),
      nameKh: _nameKhController.text.trim(),
      scientificName: _scientificController.text.trim().isEmpty
          ? null
          : _scientificController.text.trim(),
      descriptionKh: _descKhController.text.trim(),
      imageUrl: widget.existingCrop?.imageUrl,
      sourceName: _sourceController.text.trim(),
      isVerified: _isVerified,
    );

    final viewModel = context.read<CropViewModel>();
    bool success;

    if (widget.existingCrop == null) {
      success = await viewModel.addCrop(cropData);
    } else {
      success = await viewModel.updateCrop(widget.existingCrop!.id!, cropData);
    }

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.existingCrop == null
                ? 'បន្ថែមដំណាំថ្មីបានជោគជ័យ!'
                : 'កែប្រែព័ត៌មានបានជោគជ័យ!',
          ),
          backgroundColor: Colors.green,
        ),
      );
      context.go('/'); // ត្រឡប់ទៅអេក្រង់ដើមវិញ
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(viewModel.errorMessage ?? 'មានបញ្ហាក្នុងការរក្សាទុក'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingCrop != null;
    final isLoading = context.watch<CropViewModel>().isLoading;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'កែប្រែព័ត៌មានដំណាំ' : 'បន្ថែមដំណាំថ្មី'),
        backgroundColor: Colors.blue.shade800,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameKhController,
                decoration: const InputDecoration(
                  labelText: 'ឈ្មោះដំណាំ (ភាសាខ្មែរ) *',
                  border: OutlineInputBorder(),
                ),
                validator: (val) =>
                    val == null || val.trim().isEmpty ? 'សូមបញ្ចូលឈ្មោះដំណាំជាភាសាខ្មែរ' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameEnController,
                decoration: const InputDecoration(
                  labelText: 'ឈ្មោះដំណាំ (ភាសាអង់គ្លេស) *',
                  border: OutlineInputBorder(),
                ),
                validator: (val) =>
                    val == null || val.trim().isEmpty ? 'សូមបញ្ចូលឈ្មោះដំណាំជាភាសាអង់គ្លេស' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _scientificController,
                decoration: const InputDecoration(
                  labelText: 'ឈ្មោះវិទ្យាសាស្ត្រ (ស្រេចចិត្ត)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descKhController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'ការពិពណ៌នា និងការណែនាំ (ភាសាខ្មែរ) *',
                  border: OutlineInputBorder(),
                ),
                validator: (val) =>
                    val == null || val.trim().isEmpty ? 'សូមបញ្ចូលការពិពណ៌នា' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _sourceController,
                decoration: const InputDecoration(
                  labelText: 'ប្រភពទិន្នន័យ (Source Name)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                title: const Text('ទិន្នន័យផ្លូវការ (Verified Data)'),
                value: _isVerified,
                onChanged: (val) => setState(() => _isVerified = val),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade800,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: isLoading ? null : _submitForm,
                  child: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                          isEditing ? 'រក្សាទុកការកែប្រែ' : 'បង្កើតដំណាំ',
                          style: const TextStyle(fontSize: 16),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}