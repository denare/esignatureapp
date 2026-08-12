import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import 'package:e_signature_app/models/document_item.dart';
import 'package:e_signature_app/providers/document_provider.dart';
import 'package:e_signature_app/providers/signature_provider.dart';
import 'package:e_signature_app/screens/document_editor_screen.dart';
import 'package:e_signature_app/screens/signature_collection_screen.dart';
import 'package:e_signature_app/screens/document_scanner_screen.dart';
import 'package:e_signature_app/widgets/app_drawer.dart';
import 'package:e_signature_app/utils/theme.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _pickFile(BuildContext context) async {
    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
      );

      if (file != null) {
        final bytes = await file.readAsBytes();
        if (!context.mounted) return;
        final docProvider = Provider.of<DocumentProvider>(context, listen: false);
        final isPdf = file.extension?.toLowerCase() == 'pdf';
        
        await docProvider.uploadCustomFile(bytes, file.name, isPdf);

        if (context.mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const DocumentEditorScreen()),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Shida katika kupakia faili: $e')),
        );
      }
    }
  }

  void _openSignatureDrawer(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SignatureCollectionScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final docProvider = Provider.of<DocumentProvider>(context);
    final sigProvider = Provider.of<SignatureProvider>(context);

    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.draw, color: AppTheme.accentTealLight),
            SizedBox(width: 10),
            Text('E-Saini Ya Afisa (Officer Sign)'),
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Officer Profile & Status Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppTheme.primaryDark, AppTheme.primaryNavy],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 26,
                        backgroundColor: AppTheme.accentTeal.withValues(alpha: 0.2),
                        child: const Icon(Icons.person, color: Colors.white, size: 30),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              sigProvider.officerName,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${sigProvider.officerTitle} • ${sigProvider.department}',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.8),
                                fontSize: 12,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Saved Signature Banner Status
                  GestureDetector(
                    onTap: () => _openSignatureDrawer(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: sigProvider.savedSignatureBytes != null
                              ? AppTheme.accentTeal
                              : Colors.amber,
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            sigProvider.savedSignatureBytes != null
                                ? Icons.verified_user
                                : Icons.warning_amber_rounded,
                            color: sigProvider.savedSignatureBytes != null
                                ? AppTheme.accentTealLight
                                : Colors.amber,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              sigProvider.savedSignatureBytes != null
                                  ? 'Saini Zako (${sigProvider.signatures.length}) Zimehifadhiwa (Tayari Kusaini)'
                                  : 'Gusa hapa kutengeneza au kukagua saini kwenye karatasi',
                              style: const TextStyle(color: Colors.white, fontSize: 12),
                            ),
                          ),
                          const Icon(Icons.chevron_right, color: Colors.white54, size: 18),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Action Cards Grid
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Njia Za Haraka Za Kusaini (Quick Actions)',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textDark,
                    ),
                  ),
                  const SizedBox(height: 12),

                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.25,
                    children: [
                      _buildActionCard(
                        context,
                        title: 'Pakia PDF / Picha',
                        subtitle: 'Kutoka Kwenye Simu',
                        icon: Icons.upload_file,
                        color: AppTheme.accentTeal,
                        onTap: () => _pickFile(context),
                      ),
                      _buildActionCard(
                        context,
                        title: 'Kagua Karatasi',
                        subtitle: 'Piga Picha Karatasi',
                        icon: Icons.document_scanner,
                        color: Colors.indigo,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const DocumentScannerScreen()),
                        ),
                      ),
                      _buildActionCard(
                        context,
                        title: 'Saini Zangu',
                        subtitle: 'Matunzio Ya Saini',
                        icon: Icons.gesture,
                        color: Colors.teal.shade700,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const SignatureCollectionScreen()),
                        ),
                      ),
                      _buildActionCard(
                        context,
                        title: 'Dokumenti Ya Mfano',
                        subtitle: 'Jaribu Saini Sasa',
                        icon: Icons.article,
                        color: AppTheme.accentGold,
                        onTap: () {
                          if (docProvider.documents.isNotEmpty) {
                            docProvider.selectDocument(docProvider.documents.first);
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const DocumentEditorScreen(),
                              ),
                            );
                          }
                        },
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Recent Documents Section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Dokumenti Za Hivi Karibuni',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textDark,
                        ),
                      ),
                      Text(
                        'Total: ${docProvider.documents.length}',
                        style: const TextStyle(color: AppTheme.textMuted, fontSize: 13),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  docProvider.documents.isEmpty
                      ? Container(
                          padding: const EdgeInsets.all(30),
                          alignment: Alignment.center,
                          child: const Column(
                            children: [
                              Icon(Icons.folder_open, size: 48, color: Colors.grey),
                              SizedBox(height: 8),
                              Text('Hakuna dokumenti bado. Pakia PDF kuanza.'),
                            ],
                          ),
                        )
                      : ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: docProvider.documents.length,
                          itemBuilder: (context, index) {
                            final doc = docProvider.documents[index];
                            final isSigned = doc.status == DocumentStatus.signed;

                            return Card(
                              margin: const EdgeInsets.only(bottom: 10),
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 6,
                                ),
                                leading: Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: isSigned
                                        ? AppTheme.accentTeal.withValues(alpha: 0.1)
                                        : Colors.blue.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    doc.isPdf ? Icons.picture_as_pdf : Icons.image,
                                    color: isSigned ? AppTheme.accentTeal : Colors.blue,
                                  ),
                                ),
                                title: Text(
                                  doc.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                subtitle: Text(
                                  'Iliundwa: ${DateFormat('dd/MM/yyyy HH:mm').format(doc.createdAt)}',
                                  style: const TextStyle(fontSize: 11),
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isSigned
                                            ? Colors.green.shade100
                                            : Colors.amber.shade100,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        isSigned ? 'Imesainiwa' : 'Inasubiri Saini',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: isSigned
                                              ? Colors.green.shade900
                                              : Colors.amber.shade900,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    IconButton(
                                      icon: const Icon(Icons.edit, color: AppTheme.accentTeal),
                                      onPressed: () {
                                        docProvider.selectDocument(doc);
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => const DocumentEditorScreen(),
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.3)),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(color: AppTheme.textMuted, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}
