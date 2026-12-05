import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/crop_model.dart';
import '../viewmodels/crop_viewmodel.dart';

class CropFormScreen extends StatefulWidget {
  final CropModel? existingCrop;

  const CropFormScreen({super.key, this.existingCrop});

  @override
  State<CropFormScreen> createState() => _CropFormScreenState();
}

class _CropFormScreenState extends State<CropFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameEnController;
  late TextEditingController _nameKhController;
  late TextEditingController _scientificNameController;
  late TextEditingController _imageUrlController;
  late TextEditingController _descriptionKhController;
  late TextEditingController _sourceNameController;
  bool _isVerified = false;

  bool get _isEditing => widget.existingCrop != null;

  @override
  void initState() {
    super.initState();
    final crop = widget.existingCrop;
    _nameEnController = TextEditingController(text: crop?.nameEn ?? '');
    _nameKhController = TextEditingController(text: crop?.nameKh ?? '');
    _scientificNameController =
        TextEditingController(text: crop?.scientificName ?? '');
    _imageUrlController = TextEditingController(text: crop?.imageUrl ?? '');
    _descriptionKhController =
        TextEditingController(text: crop?.descriptionKh ?? '');
    _sourceNameController = TextEditingController(
      text: crop?.sourceName ?? 'Synthetic Sample Data',
    );
    _isVerified = crop?.isVerified ?? false;
  }

  @override
  void dispose() {
    _nameEnController.dispose();
    _nameKhController.dispose();
    _scientificNameController.dispose();
    _imageUrlController.dispose();
    _descriptionKhController.dispose();
    _sourceNameController.dispose();
    super.dispose();
  }

  Future<void> _saveForm() async {
    if (!_formKey.currentState!.validate()) return;

    final cropData = CropModel(
      id: widget.existingCrop?.id,
      nameEn: _nameEnController.text.trim(),
      nameKh: _nameKhController.text.trim(),
      scientificName: _scientificNameController.text.trim().isEmpty
          ? null
          : _scientificNameController.text.trim(),
      imageUrl: _imageUrlController.text.trim().isEmpty
          ? null
          : _imageUrlController.text.trim(),
      descriptionKh: _descriptionKhController.text.trim(),
      sourceName: _sourceNameController.text.trim().isEmpty
          ? 'Synthetic Sample Data'
          : _sourceNameController.text.trim(),
      isVerified: _isVerified,
    );

    final viewModel = context.read<CropViewModel>();
    bool success;

    if (_isEditing) {
      success = await viewModel.updateCrop(widget.existingCrop!.id!, cropData);
    } else {
      success = await viewModel.addCrop(cropData);
    }

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing
                ? 'កែប្រែព័ត៌មានដំណាំបានជោគជ័យ'
                : 'បន្ថែមដំណាំថ្មីបានជោគជ័យ',
          ),
          backgroundColor: const Color(0xFF1B5E20),
        ),
      );
      context.go('/');
    } else if (mounted && viewModel.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(viewModel.errorMessage!),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<CropViewModel>().isLoading;
    final previewUrl = _imageUrlController.text.trim();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing ? 'កែប្រែព័ត៌មានដំណាំ' : 'បន្ថែមដំណាំថ្មី',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF1B5E20),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _nameKhController,
                    decoration: InputDecoration(
                      labelText: 'ឈ្មោះដំណាំជាភាសាខ្មែរ *',
                      hintText: 'ឧ. ស្រូវ, ពោត, ប៉េងប៉ោះ',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'សូមបញ្ចូលឈ្មោះដំណាំជាភាសាខ្មែរ'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _nameEnController,
                    decoration: InputDecoration(
                      labelText: 'ឈ្មោះដំណាំជាភាសាអង់គ្លេស *',
                      hintText: 'ឧ. Rice, Corn, Tomato',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'សូមបញ្ចូលឈ្មោះដំណាំជាភាសាអង់គ្លេស'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _scientificNameController,
                    decoration: InputDecoration(
                      labelText: 'ឈ្មោះវិទ្យាសាស្ត្រ (ស្រេចចិត្ត)',
                      hintText: 'ឧ. Zea mays',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _imageUrlController,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: 'តំណភ្ជាប់រូបភាពដំណាំ (Image URL - ស្រេចចិត្ត)',
                      hintText: 'https://example.com/corn.jpg',
                      prefixIcon: const Icon(Icons.image_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  if (previewUrl.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        previewUrl,
                        height: 130,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Container(
                          height: 60,
                          color: Colors.red.shade50,
                          alignment: Alignment.center,
                          child: Text(
                            'មិនអាចបង្ហាញរូបភាពពី URL នេះបានទេ',
                            style: TextStyle(color: Colors.red.shade700, fontSize: 12),
                          ),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _descriptionKhController,
                    maxLines: 4,
                    decoration: InputDecoration(
                      labelText: 'សេចក្តីពិពណ៌នាអំពីដំណាំ *',
                      alignLabelWithHint: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'សូមបញ្ចូលសេចក្តីពិពណ៌នា'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _sourceNameController,
                    decoration: InputDecoration(
                      labelText: 'ប្រភពទិន្នន័យ (Source)',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    activeThumbColor: const Color(0xFF1B5E20),
                    title: const Text(
                      'ទិន្នន័យផ្លូវការ (Verified Data)',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: const Text(
                      'បើកប្រសិនបើទិន្នន័យនេះដកស្រង់ចេញពីស្ថាប័នជំនាញ',
                    ),
                    value: _isVerified,
                    onChanged: (val) => setState(() => _isVerified = val),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 50,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1B5E20),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: isLoading ? null : _saveForm,
                      icon: isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(Icons.save_outlined),
                      label: Text(
                        _isEditing ? 'រក្សាទុកការកែប្រែ' : 'រក្សាទុកដំណាំថ្មី',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}