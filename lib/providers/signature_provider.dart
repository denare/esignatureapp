import 'dart:typed_data';
import 'package:flutter/material.dart';

class SignatureProvider with ChangeNotifier {
  Uint8List? _savedSignatureBytes;
  String _officerName = 'Ivan Geofrey Mushumbusi';
  String _officerTitle = 'Afisa Tehama II';
  String _department = 'HALMASHAURI YA WILAYA YA CHALINZE';
  Color _penColor = const Color(0xFF1D4ED8); // Royal Blue
  double _penWidth = 3.0;

  Uint8List? get savedSignatureBytes => _savedSignatureBytes;
  String get officerName => _officerName;
  String get officerTitle => _officerTitle;
  String get department => _department;
  Color get penColor => _penColor;
  double get penWidth => _penWidth;

  void saveSignature(Uint8List bytes) {
    _savedSignatureBytes = bytes;
    notifyListeners();
  }

  void clearSavedSignature() {
    _savedSignatureBytes = null;
    notifyListeners();
  }

  void updateOfficerDetails({
    String? name,
    String? title,
    String? department,
  }) {
    if (name != null) _officerName = name;
    if (title != null) _officerTitle = title;
    if (department != null) _department = department;
    notifyListeners();
  }

  void setPenColor(Color color) {
    _penColor = color;
    notifyListeners();
  }

  void setPenWidth(double width) {
    _penWidth = width;
    notifyListeners();
  }
}
