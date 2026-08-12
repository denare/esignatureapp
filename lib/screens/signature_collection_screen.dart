import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:e_signature_app/providers/signature_provider.dart';
import 'package:e_signature_app/widgets/signature_pad.dart';
import 'package:e_signature_app/screens/signature_scanner_modal.dart';
import 'package:e_signature_app/utils/theme.dart';

class SignatureCollectionScreen extends StatelessWidget {
  const SignatureCollectionScreen({super.key});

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
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Chora Saini Mpya', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx)),
              ],
            ),
            const SizedBox(height: 12),
            SignaturePad(
              onSignatureCaptured: (bytes) {
                Provider.of<SignatureProvider>(context, listen: false).saveSignature(bytes);
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Saini mpya imehifadhiwa kwa mafanikio!')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _openScanPaperModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const SignatureScannerModal(),
    );
  }

  Future<void> _importFromGallery(BuildContext context) async {
    final picker = ImagePicker();
    final XFile? file = await picker.pickImage(source: ImageSource.gallery);
    if (file != null) {
      final bytes = await file.readAsBytes();
      if (context.mounted) {
        Provider.of<SignatureProvider>(context, listen: false).saveSignature(
          bytes,
          title: 'Saini Iliyotoka Kwenye Picha',
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Picha ya saini imeongezwa!')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final sigProvider = Provider.of<SignatureProvider>(context);
    final signatures = sigProvider.signatures;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Saini Zangu (My Signatures)'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Chora Saini',
            onPressed: () => _openDrawModal(context),
          ),
        ],
      ),
      body: Column(
        children: [
          // Action Palette Header
          Container(
            color: AppTheme.primaryNavy,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _openDrawModal(context),
                    icon: const Icon(Icons.edit, size: 18),
                    label: const Text('Chora Kidijitali'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.accentTeal,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _openScanPaperModal(context),
                    icon: const Icon(Icons.document_scanner, size: 18, color: Colors.white),
                    label: const Text('Kagua Karatasi', style: TextStyle(color: Colors.white)),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppTheme.accentTeal),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Signatures List / Grid
          Expanded(
            child: signatures.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.gesture, size: 64, color: Colors.grey.shade400),
                        const SizedBox(height: 12),
                        const Text(
                          'Huna saini iliyohifadhiwa.',
                          style: TextStyle(fontSize: 16, color: AppTheme.textMuted),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: () => _openDrawModal(context),
                          icon: const Icon(Icons.add),
                          label: const Text('Tengeneza Saini Ya Kwanza'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.accentTeal,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: signatures.length,
                    itemBuilder: (context, index) {
                      final sig = signatures[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(
                            color: sig.isDefault ? AppTheme.accentTeal : Colors.grey.shade200,
                            width: sig.isDefault ? 2 : 1,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        sig.title,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15,
                                        ),
                                      ),
                                      if (sig.isDefault) ...[
                                        const SizedBox(width: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: AppTheme.accentTeal.withValues(alpha: 0.1),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: const Text(
                                            'Msingi (Default)',
                                            style: TextStyle(
                                              fontSize: 10,
                                              color: AppTheme.accentTeal,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  PopupMenuButton<String>(
                                    onSelected: (val) {
                                      if (val == 'default') {
                                        sigProvider.setDefaultSignature(sig.id);
                                      } else if (val == 'delete') {
                                        sigProvider.removeSignature(sig.id);
                                      }
                                    },
                                    itemBuilder: (ctx) => [
                                      const PopupMenuItem(
                                        value: 'default',
                                        child: Text('Weka Kama Msingi (Default)'),
                                      ),
                                      const PopupMenuItem(
                                        value: 'delete',
                                        child: Text('Futa (Delete)', style: TextStyle(color: Colors.red)),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Container(
                                height: 100,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade50,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.grey.shade200),
                                ),
                                child: Center(
                                  child: Image.memory(sig.imageBytes, fit: BoxFit.contain),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _importFromGallery(context),
        icon: const Icon(Icons.image),
        label: const Text('Pakia Kutoka Picha'),
        backgroundColor: AppTheme.accentTeal,
      ),
    );
  }
}
