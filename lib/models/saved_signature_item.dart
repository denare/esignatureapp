import 'dart:typed_data';
import 'package:flutter/material.dart';

class SavedSignatureItem {
  final String id;
  final String title;
  final Uint8List imageBytes;
  final DateTime createdAt;
  final Color inkColor;
  final bool isDefault;

  SavedSignatureItem({
    required this.id,
    required this.title,
    required this.imageBytes,
    required this.createdAt,
    this.inkColor = const Color(0xFF1D4ED8),
    this.isDefault = false,
  });

  SavedSignatureItem copyWith({
    String? title,
    Uint8List? imageBytes,
    Color? inkColor,
    bool? isDefault,
  }) {
    return SavedSignatureItem(
      id: id,
      title: title ?? this.title,
      imageBytes: imageBytes ?? this.imageBytes,
      createdAt: createdAt,
      inkColor: inkColor ?? this.inkColor,
      isDefault: isDefault ?? this.isDefault,
    );
  }
}
