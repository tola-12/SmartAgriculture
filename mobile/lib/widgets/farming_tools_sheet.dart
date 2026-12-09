import 'package:flutter/material.dart';

class FarmingCalculatorSheet extends StatefulWidget {
  final String cropNameKh;

  const FarmingCalculatorSheet({super.key, required this.cropNameKh});

  @override
  State<FarmingCalculatorSheet> createState() => _FarmingCalculatorSheetState();
}

class _FarmingCalculatorSheetState extends State<FarmingCalculatorSheet> {
  final TextEditingController _areaController = TextEditingController(text: '1.0');
  String _unit = 'hectare'; // 'hectare' or 'are' (1 hectare = 100 are)

  @override
  void dispose() {
    _areaController.dispose();
    super.dispose();
  }

  double get _areaInHectares {
    final raw = double.tryParse(_areaController.text.trim()) ?? 0;
    if (raw <= 0) return 0;
    return _unit == 'hectare' ? raw : raw / 100.0;
  }

  @override
  Widget build(BuildContext context) {
    final ha = _areaInHectares;
    final rawText = _areaController.text.trim();
    final parsedRaw = double.tryParse(rawText);
    final String? areaError = rawText.isNotEmpty && (parsedRaw == null || parsedRaw <= 0)
        ? 'សូមបញ្ចូលទំហំផ្ទៃដីវិជ្ជមាន (> 0)'
        : null;
    // Standard Cambodian agronomy baseline estimates per hectare:
    // Seed: ~20 kg/ha (for row crops like corn/beans), Basal NPK: ~150 kg/ha, Urea: ~100 kg/ha
    final seedKg = (ha * 20).toStringAsFixed(1);
    final npkKg = (ha * 150).toStringAsFixed(1);
    final ureaKg = (ha * 100).toStringAsFixed(1);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.calculate, color: Color(0xFF1B5E20)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'ឧបករណ៍គណនាគ្រាប់ពូជ & ជី',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'សម្រាប់ដំណាំ៖ ${widget.cropNameKh}',
                        style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: TextField(
                    controller: _areaController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: 'ទំហំផ្ទៃដីដាំដុះ *',
                      errorText: areaError,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: DropdownButtonFormField<String>(
                    initialValue: _unit,
                    decoration: InputDecoration(
                      labelText: 'ខ្នាត',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'hectare', child: Text('ហិកតា (Ha)')),
                      DropdownMenuItem(value: 'are', child: Text('អា (Are)')),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _unit = v);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F8E9),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFA5D6A7)),
              ),
              child: Column(
                children: [
                  _buildResultRow(
                    Icons.grass,
                    'បរិមាណគ្រាប់ពូជត្រូវការ',
                    '$seedKg គីឡូក្រាម (kg)',
                  ),
                  const Divider(height: 20),
                  _buildResultRow(
                    Icons.eco,
                    'ជីទ្រាប់បាត (NPK 15-15-15)',
                    '$npkKg គីឡូក្រាម (kg)',
                  ),
                  const Divider(height: 20),
                  _buildResultRow(
                    Icons.water_drop_outlined,
                    'ជីបំប៉ន (Urea 46-0-0)',
                    '$ureaKg គីឡូក្រាម (kg)',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              '* កំណត់សម្គាល់៖ តួលេខខាងលើជាការប៉ាន់ស្មានតាមស្តង់ដារកសិកម្មទូទៅ (១ ហិកតា = ១០០ អា)។',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF1B5E20), size: 22),
        const SizedBox(width: 10),
        Expanded(
          child: Text(label, style: const TextStyle(fontSize: 14)),
        ),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
            color: Color(0xFF1B5E20),
          ),
        ),
      ],
    );
  }
}