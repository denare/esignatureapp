import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:e_signature_app/models/saved_signature_item.dart';
import 'package:e_signature_app/utils/database_helper.dart';

class SignatureProvider with ChangeNotifier {
  List<SavedSignatureItem> _signatures = [];
  String _officerName = 'Mgeni';
  String _officerTitle = 'Akaunti haijaundwa';
  String _department = '';
  String _email = '';
  bool _isGuest = true;

  Color _penColor = const Color(0xFF1D4ED8); // Royal Blue
  double _penWidth = 3.0;

  List<SavedSignatureItem> get signatures => List.unmodifiable(_signatures);
  String get officerName => _officerName;
  String get officerTitle => _officerTitle;
  String get department => _department;
  String get email => _email;
  bool get isGuest => _isGuest;
  Color get penColor => _penColor;
  double get penWidth => _penWidth;

  SignatureProvider() {
    _loadFromDatabase();
  }

  Future<void> _loadFromDatabase() async {
    final db = DatabaseHelper();
    final profile = await db.getUserProfile();
    if (profile != null) {
      _officerName = profile['full_name'] as String;
      _officerTitle = profile['title'] as String;
      _department = profile['department'] as String;
      _email = (profile['email'] as String?) ?? '';
      _isGuest = (profile['is_guest'] as int) == 1;
    }

    _signatures = await db.getSignatures();
    notifyListeners();
  }

  Uint8List? get savedSignatureBytes {
    if (_signatures.isEmpty) return null;
    final defaultItem = _signatures.firstWhere(
      (sig) => sig.isDefault,
      orElse: () => _signatures.first,
    );
    return defaultItem.imageBytes;
  }

  Future<void> saveSignature(
    Uint8List bytes, {
    String title = 'Saini Yangu Rasmi',
  }) async {
    final newItem = SavedSignatureItem(
      id: 'sig_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      imageBytes: bytes,
      createdAt: DateTime.now(),
      inkColor: _penColor,
      isDefault: _signatures.isEmpty,
    );

    _signatures.insert(0, newItem);
    await DatabaseHelper().saveSignature(newItem);
    notifyListeners();
  }

  Future<void> addSavedSignatureItem(SavedSignatureItem item) async {
    _signatures.insert(0, item);
    await DatabaseHelper().saveSignature(item);
    if (_signatures.length == 1) {
      await setDefaultSignature(item.id);
    } else {
      notifyListeners();
    }
  }

  Future<void> removeSignature(String id) async {
    _signatures.removeWhere((sig) => sig.id == id);
    await DatabaseHelper().deleteSignature(id);
    if (_signatures.isNotEmpty && !_signatures.any((sig) => sig.isDefault)) {
      await setDefaultSignature(_signatures.first.id);
    }
    notifyListeners();
  }

  Future<void> setDefaultSignature(String id) async {
    for (int i = 0; i < _signatures.length; i++) {
      final isDef = _signatures[i].id == id;
      _signatures[i] = _signatures[i].copyWith(isDefault: isDef);
    }
    await DatabaseHelper().setDefaultSignature(id);
    notifyListeners();
  }

  Future<void> updateOfficerDetails({
    required String name,
    required String title,
    required String department,
    required String email,
    required bool isGuest,
  }) async {
    _officerName = name;
    _officerTitle = title;
    _department = department;
    _email = email;
    _isGuest = isGuest;

    await DatabaseHelper().updateUserProfile(
      fullName: name,
      title: title,
      department: department,
      email: email,
      isGuest: isGuest,
    );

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
