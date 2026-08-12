import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import 'package:share_plus/share_plus.dart';
import 'package:e_signature_app/utils/theme.dart';

class DocumentPreviewScreen extends StatefulWidget {
  final Uint8List pdfBytes;
  final String documentTitle;

  const DocumentPreviewScreen({
    super.key,
    required this.pdfBytes,
    required this.documentTitle,
  });

  @override
  State<DocumentPreviewScreen> createState() => _DocumentPreviewScreenState();
}

class _DocumentPreviewScreenState extends State<DocumentPreviewScreen> {
  late final TextEditingController _nameController = TextEditingController(
    text: widget.documentTitle.replaceFirst(
      RegExp(r'\.pdf$', caseSensitive: false),
      '',
    ),
  );

  String get _fileName {
    final name = _nameController.text.trim().isEmpty
        ? 'document'
        : _nameController.text.trim();
    return name.toLowerCase().endsWith('.pdf') ? name : '$name.pdf';
  }

  Future<void> _renameDocument() async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Rename PDF'),
        content: TextField(
          controller: _nameController,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'File name',
            suffixText: '.pdf',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              setState(() {});
              Navigator.pop(dialogContext);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _shareDocument() async {
    try {
      final xFile = XFile.fromData(
        widget.pdfBytes,
        name: _fileName,
        mimeType: 'application/pdf',
      );
      await SharePlus.instance.share(
        ShareParams(files: [xFile], text: 'Signed document: $_fileName'),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Shida katika kusambaza: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Preview: $_fileName'),
        actions: [
          IconButton(
            icon: const Icon(Icons.drive_file_rename_outline),
            tooltip: 'Rename PDF',
            onPressed: _renameDocument,
          ),
          IconButton(
            icon: const Icon(Icons.share, color: Colors.white),
            tooltip: 'Sambaza Dokumenti (Share)',
            onPressed: _shareDocument,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: PdfPreview(
              build: (format) => widget.pdfBytes,
              pageFormats: const {'A4': PdfPageFormat.a4},
              allowSharing:
                  false, // Prevents duplicate share icon in PdfPreview toolbar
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
                onPressed: _shareDocument,
                icon: const Icon(Icons.share),
                label: const Text('Sambaza Dokumenti Iliyosainiwa'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.accentTeal,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
