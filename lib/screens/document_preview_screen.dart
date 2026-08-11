import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import 'package:share_plus/share_plus.dart';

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
        title: Text('Hakiki & Sambaza ($documentTitle)'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share, color: Colors.white),
            tooltip: 'Sambaza kwa WhatsApp / Email',
            onPressed: () => _shareDocument(context),
          ),
        ],
      ),
      body: PdfPreview(
        build: (format) => pdfBytes,
        pageFormats: const {
          'A4': PdfPageFormat.a4,
        },
        canChangeOrientation: false,
        canChangePageFormat: false,
        actions: [
          PdfPreviewAction(
            icon: const Icon(Icons.share),
            onPressed: (context, build, pageFormat) => _shareDocument(context),
          ),
        ],
      ),
    );
  }
}
