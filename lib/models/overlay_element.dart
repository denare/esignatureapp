import 'dart:typed_data';
import 'package:flutter/material.dart';

enum OverlayType {
  signature,
  minuteText,
  dateStamp,
  officialStamp,
  checkmark,
}

class OverlayElement {
  final String id;
  final OverlayType type;
  Offset position; // Normalized 0.0 to 1.0 on page
  double width;
  double height;
  double rotation; // Radians
  
  // Signature / Image Data
  Uint8List? imageBytes;
  
  // Text / Minute Data
  String? text;
  String fontFamily;
  Color color;
  double fontSize;

  // Stamp Data
  String? stampTitle;
  String? stampSubtitle;
  String? stampCode;

  OverlayElement({
    required this.id,
    required this.type,
    required this.position,
    this.width = 160.0,
    this.height = 80.0,
    this.rotation = 0.0,
    this.imageBytes,
    this.text,
    this.fontFamily = 'Caveat',
    this.color = const Color(0xFF1D4ED8), // Default Blue ink
    this.fontSize = 18.0,
    this.stampTitle,
    this.stampSubtitle,
    this.stampCode,
  });

  OverlayElement copyWith({
    Offset? position,
    double? width,
    double? height,
    double? rotation,
    Uint8List? imageBytes,
    String? text,
    String? fontFamily,
    Color? color,
    double? fontSize,
    String? stampTitle,
    String? stampSubtitle,
    String? stampCode,
  }) {
    return OverlayElement(
      id: id,
      type: type,
      position: position ?? this.position,
      width: width ?? this.width,
      height: height ?? this.height,
      rotation: rotation ?? this.rotation,
      imageBytes: imageBytes ?? this.imageBytes,
      text: text ?? this.text,
      fontFamily: fontFamily ?? this.fontFamily,
      color: color ?? this.color,
      fontSize: fontSize ?? this.fontSize,
      stampTitle: stampTitle ?? this.stampTitle,
      stampSubtitle: stampSubtitle ?? this.stampSubtitle,
      stampCode: stampCode ?? this.stampCode,
    );
  }
}
