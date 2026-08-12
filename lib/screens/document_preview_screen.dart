import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import 'package:share_plus/share_plus.dart';
import 'package:e_signature_app/utils/theme.dart';

class DocumentPreviewScreen extends StatelessWidget {
  final Uint8List pdfBytes;
  final String documentTitle;

  const DocumentPreviewScreen({
    super.key,
    required this.pdfBytes,
    required this.documentTitle,
  });

  void _shareDocument(BuildContext context) async {
    try {
      final xFile = XFile.fromData(
        pdfBytes,
        name: documentTitle,
        mimeType: 'application/pdf',
      );
      await SharePlus.instance.share(
        ShareParams(
          files: [xFile],
          text: 'Barua/Dokumenti iliyosainiwa kielektroniki: $documentTitle',
        ),
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Shida katika kusambaza: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Hakiki & Sambaza: $documentTitle'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share, color: Colors.white),
            tooltip: 'Sambaza Dokumenti (Share)',
            onPressed: () => _shareDocument(context),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: PdfPreview(
              build: (format) => pdfBytes,
              pageFormats: const {
                'A4': PdfPageFormat.a4,
              },
              allowSharing: false, // Prevents duplicate share icon in PdfPreview toolbar
              allowPrinting: true,
              canChangeOrientation: false,
              canChangePageFormat: false,
              canDebug: false,
            ),
          ),
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _shareDocument(context),
                icon: const Icon(Icons.share),
                label: const Text('Sambaza Dokumenti Iliyosainiwa'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.accentTeal,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
