import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:e_signature_app/models/saved_signature_item.dart';
import 'package:e_signature_app/providers/signature_provider.dart';
import 'package:e_signature_app/utils/signature_scanner_helper.dart';
import 'package:e_signature_app/utils/theme.dart';
import 'package:e_signature_app/screens/paper_crop_screen.dart';

class SignatureScannerModal extends StatefulWidget {
  final Function(Uint8List processedSignatureBytes)? onSignatureScanned;

  const SignatureScannerModal({super.key, this.onSignatureScanned});

  @override
  State<SignatureScannerModal> createState() => _SignatureScannerModalState();
}

class _SignatureScannerModalState extends State<SignatureScannerModal> {
  final ImagePicker _picker = ImagePicker();
  Uint8List? _rawImageBytes;
  Uint8List? _processedBytes;

  double _threshold = 0.75;
  Color _selectedInkColor = const Color(0xFF1D4ED8); // Royal Blue
  final String _signatureTitle = 'Saini Iliyochanganuliwa (Paper Scanned)';
  bool _isProcessing = false;

  final List<Color> _inkColors = const [
    Color(0xFF1D4ED8), // Royal Blue
    Color(0xFF0F172A), // Onyx Black
    Color(0xFFDC2626), // Crimson Red
    Color(0xFF0D9488), // Teal
    Color(0xFF7C3AED), // Deep Purple
  ];

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? file = await _picker.pickImage(
        source: source,
        imageQuality: 90,
      );
      if (file != null) {
        final bytes = await file.readAsBytes();
        if (!mounted) return;
        final selected = await Navigator.push<Uint8List>(
          context,
          MaterialPageRoute(
            builder: (_) =>
                PaperCropScreen(imageBytes: bytes, selectSignature: true),
          ),
        );
        if (selected == null || !mounted) return;
        setState(() {
          _rawImageBytes = selected;
        });
        _processSignature();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Shida katika kupiga picha: $e')),
        );
      }
    }
  }

  void _processSignature() {
    if (_rawImageBytes == null) return;
    setState(() => _isProcessing = true);

    Future.microtask(() {
      final processed = SignatureScannerHelper.processPaperSignature(
        inputBytes: _rawImageBytes!,
        threshold: _threshold,
        inkColor: _selectedInkColor,
      );

      if (mounted) {
        setState(() {
          _processedBytes = processed;
          _isProcessing = false;
        });
      }
    });
  }

  void _saveAndUse() {
    if (_processedBytes == null) return;

    final sigProvider = Provider.of<SignatureProvider>(context, listen: false);

    final item = SavedSignatureItem(
      id: 'sig_scanned_${DateTime.now().millisecondsSinceEpoch}',
      title: _signatureTitle,
      imageBytes: _processedBytes!,
      createdAt: DateTime.now(),
      inkColor: _selectedInkColor,
    );

    sigProvider.addSavedSignatureItem(item);

    if (widget.onSignatureScanned != null) {
      widget.onSignatureScanned!(_processedBytes!);
    }

    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Saini ya karatasi imesindikwa na kuhifadhiwa!'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.all(20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.document_scanner, color: AppTheme.accentTeal),
                    SizedBox(width: 8),
                    Text(
                      'Kagua Saini Kwenye Karatasi',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const Text(
              'Piga picha saini iliyochorwa kwenye karatasi nyeupe ili kutoa karatasi na kupata saini safi ya kidijitali.',
              style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
            ),
            const SizedBox(height: 16),

            // Step 1: Pick Buttons (Camera vs Gallery)
            if (_rawImageBytes == null)
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _pickImage(ImageSource.camera),
                      icon: const Icon(Icons.camera_alt),
                      label: const Text('Kamera (Piga Picha)'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.accentTeal,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickImage(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library),
                      label: const Text('Matunzio (Gallery)'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                ],
              )
            else ...[
              // Preview Box with Checkerboard transparent background effect
              Container(
                height: 180,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Center(
                  child: _isProcessing
                      ? const CircularProgressIndicator(
                          color: AppTheme.accentTeal,
                        )
                      : _processedBytes != null
                      ? Image.memory(_processedBytes!, fit: BoxFit.contain)
                      : const Text('Inasindika picha...'),
                ),
              ),

              const SizedBox(height: 16),

              // Ink Color Selection
              const Text(
                'Chagua Rangi Ya Wino (Ink Color):',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              const SizedBox(height: 8),
              Row(
                children: _inkColors.map((color) {
                  final isSelected = color == _selectedInkColor;
                  return GestureDetector(
                    onTap: () {
                      setState(() => _selectedInkColor = color);
                      _processSignature();
                    },
                    child: Container(
                      margin: const EdgeInsets.only(right: 12),
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected
                              ? AppTheme.accentTeal
                              : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: CircleAvatar(
                        radius: 14,
                        backgroundColor: color,
                        child: isSelected
                            ? const Icon(
                                Icons.check,
                                size: 14,
                                color: Colors.white,
                              )
                            : null,
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 16),

              // Threshold Slider (Sensitivity / Paper Removal)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Umakini Wa Karatasi (Sensitivity):',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  Text(
                    '${(_threshold * 100).toInt()}%',
                    style: const TextStyle(
                      color: AppTheme.accentTeal,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Slider(
                value: _threshold,
                min: 0.4,
                max: 0.95,
                divisions: 20,
                activeColor: AppTheme.accentTeal,
                onChanged: (val) {
                  setState(() => _threshold = val);
                  _processSignature();
                },
              ),

              const SizedBox(height: 12),

              // Action Buttons: Retake & Save
              Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: () => setState(() {
                      _rawImageBytes = null;
                      _processedBytes = null;
                    }),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Piga Tena'),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _processedBytes != null ? _saveAndUse : null,
                      icon: const Icon(Icons.check),
                      label: const Text('Hifadhi Na Tumia Saini'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.accentTeal,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
