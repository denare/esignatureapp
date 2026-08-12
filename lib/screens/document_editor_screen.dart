import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:e_signature_app/models/overlay_element.dart';
import 'package:e_signature_app/providers/document_provider.dart';
import 'package:e_signature_app/providers/signature_provider.dart';
import 'package:e_signature_app/screens/minute_preset_modal.dart';
import 'package:e_signature_app/screens/stamp_builder_modal.dart';
import 'package:e_signature_app/screens/document_preview_screen.dart';
import 'package:e_signature_app/screens/signature_selector_modal.dart';
import 'package:e_signature_app/widgets/signature_pad.dart';
import 'package:e_signature_app/widgets/interactive_overlay_canvas.dart';
import 'package:e_signature_app/utils/theme.dart';

class DocumentEditorScreen extends StatefulWidget {
  const DocumentEditorScreen({super.key});

  @override
  State<DocumentEditorScreen> createState() => _DocumentEditorScreenState();
}

class _DocumentEditorScreenState extends State<DocumentEditorScreen> {
  void _openDrawSignatureModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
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
                    'Chora Saini Yako (Draw Signature)',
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
                  final docProvider = Provider.of<DocumentProvider>(
                    context,
                    listen: false,
                  );

                  final overlay = OverlayElement(
                    id: 'sig_${DateTime.now().millisecondsSinceEpoch}',
                    type: OverlayType.signature,
                    position: const Offset(150, 150),
                    width: 170,
                    height: 85,
                    imageBytes: bytes,
                  );

                  docProvider.addOverlay(overlay);
                  Navigator.pop(ctx);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _openMinuteModal(BuildContext context) {
    final docProvider = Provider.of<DocumentProvider>(context, listen: false);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => MinutePresetModal(
        onMinuteSelected: (overlay) {
          docProvider.addOverlay(overlay);
        },
      ),
    );
  }

  void _openStampModal(BuildContext context) {
    final docProvider = Provider.of<DocumentProvider>(context, listen: false);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StampBuilderModal(
        onStampCreated: (overlay) {
          docProvider.addOverlay(overlay);
        },
      ),
    );
  }

  void _addDateStamp(BuildContext context) {
    final docProvider = Provider.of<DocumentProvider>(context, listen: false);
    final today = DateFormat('dd/MM/yyyy').format(DateTime.now());

    final overlay = OverlayElement(
      id: 'date_${DateTime.now().millisecondsSinceEpoch}',
      type: OverlayType.dateStamp,
      position: const Offset(200, 120),
      width: 140,
      height: 35,
      text: today,
      fontFamily: 'Caveat',
      color: const Color(0xFF1D4ED8),
      fontSize: 22,
    );

    docProvider.addOverlay(overlay);
  }

  void _openSignatureStore(BuildContext context) {
    final docProvider = Provider.of<DocumentProvider>(context, listen: false);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => SignatureSelectorModal(
        onSignatureSelected: (bytes) {
          final overlay = OverlayElement(
            id: 'sig_${DateTime.now().millisecondsSinceEpoch}',
            type: OverlayType.signature,
            position: const Offset(150, 150),
            width: 170,
            height: 85,
            imageBytes: bytes,
          );
          docProvider.addOverlay(overlay);
        },
      ),
    );
  }

  Future<void> _exportDocument(BuildContext context) async {
    final docProvider = Provider.of<DocumentProvider>(context, listen: false);
    final pdfBytes = await docProvider.exportActiveDocument();

    if (pdfBytes != null && context.mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => DocumentPreviewScreen(
            pdfBytes: pdfBytes,
            documentTitle:
                docProvider.currentDocument?.title ??
                'Dokumenti_Iliyosainiwa.pdf',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final docProvider = Provider.of<DocumentProvider>(context);
    final sigProvider = Provider.of<SignatureProvider>(context);

    if (docProvider.isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Inapakia...')),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: AppTheme.accentTeal),
              SizedBox(height: 16),
              Text('Inatengeneza dokumenti na saini...'),
            ],
          ),
        ),
      );
    }

    final activeImages = docProvider.activePageImages;
    if (activeImages.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Dokumenti')),
        body: const Center(child: Text('Hakuna kurasa zilizopatikana.')),
      );
    }

    final currentImageBytes = activeImages[docProvider.currentPageIndex];

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              docProvider.currentDocument?.title ?? 'Editing Document',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              'Ukurasa ${docProvider.currentPageIndex + 1} kati ya ${activeImages.length}',
              style: const TextStyle(fontSize: 11, color: Colors.white70),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.check_circle,
              color: AppTheme.accentTealLight,
              size: 28,
            ),
            tooltip: 'Kamilisha & Sambaza',
            onPressed: () => _exportDocument(context),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // Page Navigation Bar (if multi-page)
          if (activeImages.length > 1)
            Container(
              color: AppTheme.primaryNavy,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.arrow_back_ios,
                      color: Colors.white,
                      size: 16,
                    ),
                    onPressed: docProvider.currentPageIndex > 0
                        ? () => docProvider.setPageIndex(
                            docProvider.currentPageIndex - 1,
                          )
                        : null,
                  ),
                  Text(
                    'Ukurasa ${docProvider.currentPageIndex + 1} / ${activeImages.length}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.arrow_forward_ios,
                      color: Colors.white,
                      size: 16,
                    ),
                    onPressed:
                        docProvider.currentPageIndex < activeImages.length - 1
                        ? () => docProvider.setPageIndex(
                            docProvider.currentPageIndex + 1,
                          )
                        : null,
                  ),
                ],
              ),
            ),

          // Main Interactive Canvas
          Expanded(
            child: SingleChildScrollView(
              child: InteractiveOverlayCanvas(
                pageImageBytes: currentImageBytes,
                overlays: docProvider.currentOverlays,
                selectedOverlayId: docProvider.selectedOverlayId,
                onSelectOverlay: (id) => docProvider.selectOverlay(id),
                onUpdateOverlay: (updated) =>
                    docProvider.updateOverlay(updated),
                onDeleteOverlay: (id) => docProvider.removeOverlay(id),
              ),
            ),
          ),

          // Bottom Toolset Palette for Officer
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 12,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: SafeArea(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    // 1. Draw Signature
                    _buildToolButton(
                      context,
                      icon: Icons.gesture,
                      label: 'Chora Saini',
                      color: AppTheme.accentTeal,
                      onTap: () => _openDrawSignatureModal(context),
                    ),
                    const SizedBox(width: 8),

                    // 2. 1-Tap Quick Sign
                    _buildToolButton(
                      context,
                      icon: Icons.touch_app,
                      label: 'Saini Moja',
                      color: Colors.blue.shade700,
                      isHighlighted: sigProvider.savedSignatureBytes != null,
                      onTap: () => _openSignatureStore(context),
                    ),
                    const SizedBox(width: 8),

                    // 3. Officer Minute / Remark
                    _buildToolButton(
                      context,
                      icon: Icons.edit_note,
                      label: 'Maelekezo',
                      color: Colors.purple.shade700,
                      onTap: () => _openMinuteModal(context),
                    ),
                    const SizedBox(width: 8),

                    // 4. Official Seal/Stamp Builder
                    _buildToolButton(
                      context,
                      icon: Icons.verified,
                      label: 'Mhuri Rasmi',
                      color: AppTheme.accentGold,
                      onTap: () => _openStampModal(context),
                    ),
                    const SizedBox(width: 8),

                    // 5. Date Stamp
                    _buildToolButton(
                      context,
                      icon: Icons.calendar_today,
                      label: 'Weka Tarehe',
                      color: Colors.teal.shade800,
                      onTap: () => _addDateStamp(context),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToolButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
    bool isHighlighted = false,
  }) {
    return Material(
      color: isHighlighted ? color : color.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isHighlighted ? color : color.withValues(alpha: 0.3),
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              Icon(icon, size: 18, color: isHighlighted ? Colors.white : color),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: isHighlighted ? Colors.white : color,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
