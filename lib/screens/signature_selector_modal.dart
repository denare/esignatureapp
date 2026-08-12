import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:e_signature_app/providers/signature_provider.dart';
import 'package:e_signature_app/providers/language_provider.dart';
import 'package:e_signature_app/screens/signature_scanner_modal.dart';
import 'package:e_signature_app/widgets/signature_pad.dart';
import 'package:e_signature_app/utils/theme.dart';

class SignatureSelectorModal extends StatelessWidget {
  final Function(dynamic imageBytes) onSignatureSelected;

  const SignatureSelectorModal({super.key, required this.onSignatureSelected});

  void _openDrawModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Chora Saini Mpya',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SignaturePad(
              onSignatureCaptured: (bytes) {
                Provider.of<SignatureProvider>(
                  context,
                  listen: false,
                ).saveSignature(bytes, title: 'Saini mpya');
                onSignatureSelected(bytes);
                Navigator.pop(ctx);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _openScanModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => SignatureScannerModal(
        onSignatureScanned: (bytes) {
          onSignatureSelected(bytes);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sigProvider = Provider.of<SignatureProvider>(context);
    final langProvider = Provider.of<LanguageProvider>(context);
    final isSwahili = langProvider.isSwahili;
    final savedSignatures = sigProvider.signatures;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.touch_app,
                    color: AppTheme.accentTeal,
                    size: 24,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    isSwahili
                        ? 'Saini Moja (Chagua Saini)'
                        : 'One-Tap Signature Store',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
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

          const SizedBox(height: 16),

          // Saved Signatures Grid
          if (savedSignatures.isNotEmpty) ...[
            Text(
              isSwahili
                  ? 'Saini Zilizohifadhiwa Kwenye Database:'
                  : 'Saved Signatures in Database:',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade700,
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: savedSignatures.length,
                itemBuilder: (ctx, idx) {
                  final item = savedSignatures[idx];
                  return GestureDetector(
                    onTap: () {
                      onSignatureSelected(item.imageBytes);
                      Navigator.pop(context);
                    },
                    child: Container(
                      width: 140,
                      margin: const EdgeInsets.only(right: 12),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: item.isDefault
                              ? AppTheme.accentTeal
                              : Colors.grey.shade300,
                          width: item.isDefault ? 2 : 1,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Image.memory(
                              item.imageBytes,
                              fit: BoxFit.contain,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item.title,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
          ],

          // Action Buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    _openScanModal(context);
                  },
                  icon: const Icon(Icons.document_scanner, size: 18),
                  label: Text(
                    isSwahili ? 'Kagua Karatasi' : 'Scan Paper',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    side: const BorderSide(color: AppTheme.accentTeal),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    _openDrawModal(context);
                  },
                  icon: const Icon(Icons.gesture, size: 18),
                  label: Text(
                    isSwahili ? 'Chora Saini' : 'Draw Signature',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.accentTeal,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}
