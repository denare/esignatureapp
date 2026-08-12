import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:e_signature_app/models/overlay_element.dart';

class PdfHelper {
  /// Cache loaded fonts for speed
  static pw.Font? _caveatFont;
  static pw.Font? _dancingFont;
  static pw.Font? _kalamFont;
  static pw.Font? _pacificoFont;

  static Future<void> _preloadFonts() async {
    try {
      _caveatFont ??= await PdfGoogleFonts.caveatBold();
      _dancingFont ??= await PdfGoogleFonts.dancingScriptBold();
      _kalamFont ??= await PdfGoogleFonts.kalamBold();
      _pacificoFont ??= await PdfGoogleFonts.pacificoRegular();
    } catch (_) {
      // Fallback if offline
    }
  }

  static pw.Font? _getFontForFamily(String fontFamily) {
    switch (fontFamily) {
      case 'Kalam':
        return _kalamFont ?? _caveatFont;
      case 'Dancing Script':
        return _dancingFont ?? _caveatFont;
      case 'Pacifico':
        return _pacificoFont ?? _caveatFont;
      case 'Caveat':
      default:
        return _caveatFont;
    }
  }

  /// Converts PDF bytes into a list of page images for crisp UI rendering & editing.
  static Future<List<Uint8List>> convertPdfToImages(Uint8List pdfBytes) async {
    final images = <Uint8List>[];
    await for (final page in Printing.raster(pdfBytes, dpi: 150)) {
      final pngBytes = await page.toPng();
      images.add(pngBytes);
    }
    return images;
  }

  /// Flattens document page images and overlays into a finalized PDF document.
  static Future<Uint8List> generateFlattenedPdf({
    required List<Uint8List> pageImages,
    required Map<int, List<OverlayElement>> pageOverlays,
    required List<Size> pageSizes,
  }) async {
    await _preloadFonts();

    final pdf = pw.Document();

    for (int i = 0; i < pageImages.length; i++) {
      final pageImageBytes = pageImages[i];
      final overlays = pageOverlays[i] ?? [];
      final imageProvider = pw.MemoryImage(pageImageBytes);

      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: pw.EdgeInsets.zero,
          build: (pw.Context context) {
            return pw.Stack(
              children: [
                // Base Document Image (Fills 100% of A4 page to prevent white margin shifts)
                pw.Positioned.fill(
                  child: pw.Image(imageProvider, fit: pw.BoxFit.fill),
                ),

                // Overlays
                ...overlays.map((overlay) {
                  return pw.Positioned(
                    left: overlay.position.dx,
                    top: overlay.position.dy,
                    child: pw.Transform.rotate(
                      angle: overlay.rotation,
                      child: _buildPdfOverlayWidget(overlay),
                    ),
                  );
                }),
              ],
            );
          },
        ),
      );
    }

    return pdf.save();
  }

  static pw.Widget _buildPdfOverlayWidget(OverlayElement overlay) {
    switch (overlay.type) {
      case OverlayType.signature:
      case OverlayType.officialStamp:
        if (overlay.imageBytes != null) {
          return pw.Image(
            pw.MemoryImage(overlay.imageBytes!),
            width: overlay.width,
            height: overlay.height,
            fit: pw.BoxFit.contain,
          );
        }
        return pw.SizedBox();

      case OverlayType.minuteText:
      case OverlayType.dateStamp:
      case OverlayType.checkmark:
        final pdfColor = PdfColor.fromInt(overlay.color.toARGB32());
        final pwFont = _getFontForFamily(overlay.fontFamily);
        return pw.SizedBox(
          width: overlay.width,
          child: pw.Text(
            overlay.text ?? '',
            style: pw.TextStyle(
              fontSize: overlay.fontSize,
              color: pdfColor,
              font: pwFont,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
        );
    }
  }
}
