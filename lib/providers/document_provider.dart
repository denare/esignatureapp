import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:e_signature_app/models/document_item.dart';
import 'package:e_signature_app/models/overlay_element.dart';
import 'package:e_signature_app/utils/pdf_helper.dart';
import 'package:e_signature_app/utils/sample_documents.dart';

class DocumentProvider with ChangeNotifier {
  final List<DocumentItem> _documents = [];
  DocumentItem? _currentDocument;
  int _currentPageIndex = 0;
  List<Uint8List> _activePageImages = [];
  bool _isLoading = false;
  String? _selectedOverlayId;

  List<DocumentItem> get documents => List.unmodifiable(_documents);
  DocumentItem? get currentDocument => _currentDocument;
  int get currentPageIndex => _currentPageIndex;
  List<Uint8List> get activePageImages => _activePageImages;
  bool get isLoading => _isLoading;
  String? get selectedOverlayId => _selectedOverlayId;

  List<OverlayElement> get currentOverlays {
    if (_currentDocument == null) return [];
    return _currentDocument!.pageOverlays[_currentPageIndex] ?? [];
  }

  OverlayElement? get selectedOverlay {
    if (_selectedOverlayId == null) return null;
    return currentOverlays.firstWhere(
      (element) => element.id == _selectedOverlayId,
      orElse: () => currentOverlays.first,
    );
  }

  DocumentProvider() {
    _initDefaultSample();
  }

  Future<void> _initDefaultSample() async {
    _isLoading = true;
    notifyListeners();

    try {
      final samplePdfBytes = await SampleDocuments.generateOfficialLetterPdf();
      final doc = DocumentItem(
        id: 'doc_sample_1',
        title: 'Barua_Ya_Kuazimwa_NIDA_Chalinze.pdf',
        fileBytes: samplePdfBytes,
        isPdf: true,
        createdAt: DateTime.now(),
        status: DocumentStatus.pending,
      );

      _documents.add(doc);
      await selectDocument(doc);
    } catch (e) {
      debugPrint('Error initializing sample document: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> selectDocument(DocumentItem doc) async {
    _isLoading = true;
    _currentDocument = doc;
    _currentPageIndex = 0;
    _selectedOverlayId = null;
    notifyListeners();

    try {
      if (doc.isPdf) {
        _activePageImages = await PdfHelper.convertPdfToImages(doc.fileBytes);
      } else {
        _activePageImages = [doc.fileBytes];
      }
    } catch (e) {
      debugPrint('Error rasterizing document: $e');
      _activePageImages = [doc.fileBytes];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> uploadCustomFile(Uint8List bytes, String title, bool isPdf) async {
    final doc = DocumentItem(
      id: 'doc_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      fileBytes: bytes,
      isPdf: isPdf,
      createdAt: DateTime.now(),
      status: DocumentStatus.pending,
    );

    _documents.insert(0, doc);
    await selectDocument(doc);
  }

  void setPageIndex(int index) {
    if (index >= 0 && index < _activePageImages.length) {
      _currentPageIndex = index;
      _selectedOverlayId = null;
      notifyListeners();
    }
  }

  void addOverlay(OverlayElement overlay) {
    if (_currentDocument == null) return;
    
    final currentList = List<OverlayElement>.from(
      _currentDocument!.pageOverlays[_currentPageIndex] ?? [],
    );
    currentList.add(overlay);

    _currentDocument!.pageOverlays[_currentPageIndex] = currentList;
    _selectedOverlayId = overlay.id;
    notifyListeners();
  }

  void updateOverlay(OverlayElement updated) {
    if (_currentDocument == null) return;

    final currentList = List<OverlayElement>.from(
      _currentDocument!.pageOverlays[_currentPageIndex] ?? [],
    );

    final index = currentList.indexWhere((el) => el.id == updated.id);
    if (index != -1) {
      currentList[index] = updated;
      _currentDocument!.pageOverlays[_currentPageIndex] = currentList;
      notifyListeners();
    }
  }

  void removeOverlay(String id) {
    if (_currentDocument == null) return;

    final currentList = List<OverlayElement>.from(
      _currentDocument!.pageOverlays[_currentPageIndex] ?? [],
    );

    currentList.removeWhere((el) => el.id == id);
    _currentDocument!.pageOverlays[_currentPageIndex] = currentList;
    if (_selectedOverlayId == id) {
      _selectedOverlayId = null;
    }
    notifyListeners();
  }

  void selectOverlay(String? id) {
    _selectedOverlayId = id;
    notifyListeners();
  }

  Future<Uint8List?> exportActiveDocument() async {
    if (_currentDocument == null || _activePageImages.isEmpty) return null;

    _isLoading = true;
    notifyListeners();

    try {
      final flattenedPdf = await PdfHelper.generateFlattenedPdf(
        pageImages: _activePageImages,
        pageOverlays: _currentDocument!.pageOverlays,
        pageSizes: const [Size(595, 842)], // A4 size
      );

      _currentDocument!.status = DocumentStatus.signed;
      _currentDocument!.exportedPdfBytes = flattenedPdf;

      _isLoading = false;
      notifyListeners();
      return flattenedPdf;
    } catch (e) {
      debugPrint('Error exporting document: $e');
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  void deleteDocument(String id) {
    _documents.removeWhere((doc) => doc.id == id);
    if (_currentDocument?.id == id) {
      _currentDocument = _documents.isNotEmpty ? _documents.first : null;
      if (_currentDocument != null) {
        selectDocument(_currentDocument!);
      } else {
        _activePageImages = [];
      }
    }
    notifyListeners();
  }
}
