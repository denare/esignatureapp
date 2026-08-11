import 'dart:typed_data';
import 'package:e_signature_app/models/overlay_element.dart';

enum DocumentStatus {
  pending,
  signed,
  dispatched,
}

class DocumentItem {
  final String id;
  final String title;
  final Uint8List fileBytes;
  final bool isPdf;
  final DateTime createdAt;
  DocumentStatus status;
  final Map<int, List<OverlayElement>> pageOverlays; // pageIndex -> list of overlays
  Uint8List? exportedPdfBytes;

  DocumentItem({
    required this.id,
    required this.title,
    required this.fileBytes,
    required this.isPdf,
    required this.createdAt,
    this.status = DocumentStatus.pending,
    Map<int, List<OverlayElement>>? pageOverlays,
    this.exportedPdfBytes,
  }) : pageOverlays = pageOverlays ?? {};

  DocumentItem copyWith({
    String? title,
    DocumentStatus? status,
    Map<int, List<OverlayElement>>? pageOverlays,
    Uint8List? exportedPdfBytes,
  }) {
    return DocumentItem(
      id: id,
      title: title ?? this.title,
      fileBytes: fileBytes,
      isPdf: isPdf,
      createdAt: createdAt,
      status: status ?? this.status,
      pageOverlays: pageOverlays ?? Map.from(this.pageOverlays),
      exportedPdfBytes: exportedPdfBytes ?? this.exportedPdfBytes,
    );
  }
}
