import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:e_signature_app/models/document_item.dart';
import 'package:e_signature_app/providers/document_provider.dart';
import 'package:e_signature_app/providers/language_provider.dart';
import 'package:e_signature_app/screens/document_editor_screen.dart';
import 'package:e_signature_app/utils/theme.dart';

class DocumentListScreen extends StatelessWidget {
  const DocumentListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final documents = context.watch<DocumentProvider>().documents;
    final isSwahili = context.watch<LanguageProvider>().isSwahili;
    return Scaffold(
      appBar: AppBar(
        title: Text(isSwahili ? 'Dokumenti zote' : 'All documents'),
      ),
      body: documents.isEmpty
          ? Center(
              child: Text(
                isSwahili ? 'Hakuna dokumenti bado.' : 'No documents yet.',
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: documents.length,
              separatorBuilder: (_, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final document = documents[index];
                final signed = document.status == DocumentStatus.signed;
                return Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    leading: Icon(
                      document.isPdf ? Icons.picture_as_pdf : Icons.image,
                      color: signed
                          ? AppTheme.accentTeal
                          : AppTheme.primaryNavy,
                    ),
                    title: Text(
                      document.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      DateFormat('dd MMM yyyy').format(document.createdAt),
                    ),
                    trailing: Chip(
                      label: Text(
                        signed
                            ? (isSwahili ? 'Imesainiwa' : 'Signed')
                            : (isSwahili ? 'Inasubiri' : 'Pending'),
                      ),
                    ),
                    onTap: () async {
                      await context.read<DocumentProvider>().selectDocument(
                        document,
                      );
                      if (context.mounted) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const DocumentEditorScreen(),
                          ),
                        );
                      }
                    },
                  ),
                );
              },
            ),
    );
  }
}
