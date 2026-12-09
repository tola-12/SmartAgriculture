import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';

import '../models/crop_model.dart';
import '../viewmodels/crop_viewmodel.dart';

class SeedVerifyScreen extends StatefulWidget {
  const SeedVerifyScreen({super.key});

  @override
  State<SeedVerifyScreen> createState() => _SeedVerifyScreenState();
}

class _SeedVerifyScreenState extends State<SeedVerifyScreen> {
  final TextEditingController _codeController = TextEditingController();
  bool _isScannerActive = false;
  bool _isLoading = false;
  String? _errorMessage;
  Map<String, dynamic>? _verifiedBatch;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  String _extractBatchCode(String raw) {
    final trimmed = raw.trim();
    final uri = Uri.tryParse(trimmed);
    if (uri != null && uri.queryParameters['code'] != null) {
      return uri.queryParameters['code']!.trim();
    }
    return trimmed;
  }

  Future<void> _verifyCode(String code) async {
    final trimmed = _extractBatchCode(code);
    if (trimmed.isEmpty) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _verifiedBatch = null;
      _isScannerActive = false;
      _codeController.text = trimmed;
    });

    try {
      final result =
          await context.read<CropViewModel>().verifySeedBatch(trimmed);
      if (mounted) {
        setState(() {
          _verifiedBatch = result;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'ផ្ទៀងផ្ទាត់ប្រភពគ្រាប់ពូជ (QR)',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF1B5E20),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Camera Scanner Card
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  if (_isScannerActive)
                    SizedBox(
                      height: 240,
                      child: MobileScanner(
                        onDetect: (capture) {
                          if (_isLoading) return;
                          final barcodes = capture.barcodes;
                          if (barcodes.isNotEmpty &&
                              barcodes.first.rawValue != null) {
                            _verifyCode(barcodes.first.rawValue!);
                          }
                        },
                      ),
                    )
                  else
                    Container(
                      padding: const EdgeInsets.all(24),
                      color: const Color(0xFFE8F5E9),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.qr_code_scanner,
                            size: 56,
                            color: Color(0xFF1B5E20),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'ស្កេន QR Code លើកញ្ចប់គ្រាប់ពូជ',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'ដើម្បីពិនិត្យភាពត្រឹមត្រូវ អត្រាដំណុះ និងថ្ងៃផុតកំណត់',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade700,
                            ),
                          ),
                          const SizedBox(height: 14),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1B5E20),
                              foregroundColor: Colors.white,
                            ),
                            onPressed: () =>
                                setState(() => _isScannerActive = true),
                            icon: const Icon(Icons.camera_alt_outlined),
                            label: const Text('បើកកាមេរ៉ាស្កេន QR'),
                          ),
                        ],
                      ),
                    ),
                  if (_isScannerActive)
                    TextButton.icon(
                      onPressed: () =>
                          setState(() => _isScannerActive = false),
                      icon: const Icon(Icons.close, color: Colors.red),
                      label: const Text(
                        'បិទកាមេរ៉ា',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Manual Batch Code Input (Great for Simulator & Damaged Labels)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'ឬ បញ្ចូលលេខកូដសម្គាល់គ្រាប់ពូជដោយដៃ',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _codeController,
                            textCapitalization: TextCapitalization.characters,
                            decoration: InputDecoration(
                              hintText: 'ឧ. NUBB-CORN-2026-001',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1B5E20),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 14,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: _isLoading
                              ? null
                              : () => _verifyCode(_codeController.text),
                          child: const Text('ពិនិត្យ'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        ActionChip(
                          avatar: const Icon(Icons.bolt, size: 16),
                          label: const Text('សាកល្បង៖ NUBB-CORN-2026-001'),
                          onPressed: () => _verifyCode('NUBB-CORN-2026-001'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            if (_isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: CircularProgressIndicator(),
                ),
              ),

            if (_errorMessage != null)
              Card(
                color: Colors.red.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(Icons.warning_amber_rounded,
                          color: Colors.red.shade800, size: 32),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: TextStyle(
                            color: Colors.red.shade900,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            if (_verifiedBatch != null) _buildCertificateCard(_verifiedBatch!),
          ],
        ),
      ),
    );
  }

  Widget _buildCertificateCard(Map<String, dynamic> batch) {
    final isAuthentic = batch['is_authentic'] == true;
    final cropJson = batch['crop'] as Map<String, dynamic>?;
    final crop = cropJson != null ? CropModel.fromJson(cropJson) : null;

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isAuthentic ? const Color(0xFF1B5E20) : Colors.red,
          width: 1.5,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  isAuthentic ? Icons.verified : Icons.gpp_bad,
                  color: isAuthentic ? const Color(0xFF1B5E20) : Colors.red,
                  size: 32,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isAuthentic
                            ? 'គ្រាប់ពូជមានប្រភពត្រឹមត្រូវ (Verified)'
                            : 'ការព្រមាន៖ គ្រាប់ពូជមិនត្រឹមត្រូវ',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: isAuthentic
                              ? const Color(0xFF1B5E20)
                              : Colors.red,
                        ),
                      ),
                      Text(
                        'លេខកូដ៖ ${batch['batch_code']}',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            _infoRow('ពូជដំណាំ', batch['variety_name_kh'] ?? ''),
            _infoRow('ប្រភពផលិត', batch['producer_name'] ?? ''),
            _infoRow('ខេត្ត/តំបន់', batch['origin_province'] ?? ''),
            _infoRow('អត្រាដំណុះ (Germination)', '${batch['germination_rate']}%'),
            _infoRow('ថ្ងៃផលិត', batch['production_date'] ?? ''),
            _infoRow('ថ្ងៃផុតកំណត់', batch['expiry_date'] ?? ''),
            if (crop != null) ...[
              const SizedBox(height: 16),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1B5E20),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                onPressed: () => context.push('/crop-detail', extra: crop),
                icon: const Icon(Icons.menu_book),
                label: Text('មើលបច្ចេកទេសដាំដុះ "${crop.nameKh}"'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey.shade700)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}