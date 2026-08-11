import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:e_signature_app/models/overlay_element.dart';
import 'package:e_signature_app/utils/theme.dart';

class InteractiveOverlayCanvas extends StatefulWidget {
  final Uint8List pageImageBytes;
  final List<OverlayElement> overlays;
  final String? selectedOverlayId;
  final Function(String? id) onSelectOverlay;
  final Function(OverlayElement updated) onUpdateOverlay;
  final Function(String id) onDeleteOverlay;

  const InteractiveOverlayCanvas({
    super.key,
    required this.pageImageBytes,
    required this.overlays,
    required this.selectedOverlayId,
    required this.onSelectOverlay,
    required this.onUpdateOverlay,
    required this.onDeleteOverlay,
  });

  @override
  State<InteractiveOverlayCanvas> createState() => _InteractiveOverlayCanvasState();
}

class _InteractiveOverlayCanvasState extends State<InteractiveOverlayCanvas> {
  final GlobalKey _containerKey = GlobalKey();

  TextStyle _getHandwrittenStyle(String fontFamily, Color color, double fontSize) {
    switch (fontFamily) {
      case 'Kalam':
        return GoogleFonts.kalam(color: color, fontSize: fontSize, fontWeight: FontWeight.bold);
      case 'Dancing Script':
        return GoogleFonts.dancingScript(color: color, fontSize: fontSize, fontWeight: FontWeight.bold);
      case 'Pacifico':
        return GoogleFonts.pacifico(color: color, fontSize: fontSize);
      case 'Caveat':
      default:
        return GoogleFonts.caveat(color: color, fontSize: fontSize, fontWeight: FontWeight.bold);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => widget.onSelectOverlay(null),
      child: Container(
        key: _containerKey,
        margin: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Page Document Image
              Image.memory(
                widget.pageImageBytes,
                fit: BoxFit.contain,
                width: double.infinity,
              ),

              // Overlays Stack
              ...widget.overlays.map((overlay) {
                final isSelected = overlay.id == widget.selectedOverlayId;

                return Positioned(
                  left: overlay.position.dx,
                  top: overlay.position.dy,
                  child: GestureDetector(
                    onTap: () => widget.onSelectOverlay(overlay.id),
                    onPanUpdate: (details) {
                      widget.onSelectOverlay(overlay.id);
                      final updated = overlay.copyWith(
                        position: Offset(
                          overlay.position.dx + details.delta.dx,
                          overlay.position.dy + details.delta.dy,
                        ),
                      );
                      widget.onUpdateOverlay(updated);
                    },
                    child: Transform.rotate(
                      angle: overlay.rotation,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          border: isSelected
                              ? Border.all(color: AppTheme.accentTeal, width: 2)
                              : Border.all(color: Colors.transparent, width: 2),
                          borderRadius: BorderRadius.circular(6),
                          color: isSelected
                              ? AppTheme.accentTeal.withValues(alpha: 0.05)
                              : Colors.transparent,
                        ),
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            _buildOverlayContent(overlay),

                            // Selected Overlay Toolbar & Controls
                            if (isSelected) ...[
                              // Delete Button Top Right
                              Positioned(
                                top: -14,
                                right: -14,
                                child: GestureDetector(
                                  onTap: () => widget.onDeleteOverlay(overlay.id),
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: const BoxDecoration(
                                      color: Colors.redAccent,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.close,
                                      color: Colors.white,
                                      size: 14,
                                    ),
                                  ),
                                ),
                              ),

                              // Resize Handle Bottom Right
                              Positioned(
                                bottom: -14,
                                right: -14,
                                child: GestureDetector(
                                  onPanUpdate: (details) {
                                    final newWidth = (overlay.width + details.delta.dx).clamp(60.0, 450.0);
                                    final newHeight = (overlay.height + details.delta.dy).clamp(30.0, 350.0);
                                    widget.onUpdateOverlay(
                                      overlay.copyWith(width: newWidth, height: newHeight),
                                    );
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: const BoxDecoration(
                                      color: AppTheme.accentTeal,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.open_in_full,
                                      color: Colors.white,
                                      size: 14,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOverlayContent(OverlayElement overlay) {
    switch (overlay.type) {
      case OverlayType.signature:
      case OverlayType.officialStamp:
        if (overlay.imageBytes != null) {
          return Image.memory(
            overlay.imageBytes!,
            width: overlay.width,
            height: overlay.height,
            fit: BoxFit.contain,
          );
        }
        return const Icon(Icons.broken_image, color: Colors.grey);

      case OverlayType.minuteText:
      case OverlayType.dateStamp:
      case OverlayType.checkmark:
        return SizedBox(
          width: overlay.width,
          child: Text(
            overlay.text ?? '',
            style: _getHandwrittenStyle(
              overlay.fontFamily,
              overlay.color,
              overlay.fontSize,
            ),
          ),
        );
    }
  }
}
