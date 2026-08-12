import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;

class SignatureScannerHelper {
  /// Processes raw paper photo bytes:
  /// - Removes white/light paper background (makes transparent)
  /// - Applies ink tinting (e.g. Blue, Black, Red)
  /// - Auto-crops around the signature bounds with padding
  /// - Adjusts threshold (0.0 to 1.0)
  static Uint8List processPaperSignature({
    required Uint8List inputBytes,
    double threshold = 0.75, // Higher = captures lighter strokes, lower = cleaner paper removal
    Color inkColor = const Color(0xFF1D4ED8), // Royal Blue
  }) {
    final originalImage = img.decodeImage(inputBytes);
    if (originalImage == null) return inputBytes;

    // Scale down image if extremely large for fast performance
    img.Image processed = originalImage;
    if (processed.width > 1200 || processed.height > 1200) {
      processed = img.copyResize(processed, width: 1000);
    }

    final width = processed.width;
    final height = processed.height;

    // Prepare a transparent image of same dimensions
    final transparentImage = img.Image(width: width, height: height, numChannels: 4);

    int minX = width;
    int minY = height;
    int maxX = 0;
    int maxY = 0;
    bool foundPixel = false;

    final targetR = (inkColor.r * 255).round();
    final targetG = (inkColor.g * 255).round();
    final targetB = (inkColor.b * 255).round();

    // Loop through pixels
    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        final pixel = processed.getPixel(x, y);
        final r = pixel.r.toInt();
        final g = pixel.g.toInt();
        final b = pixel.b.toInt();

        // Calculate luminance (0.0 dark to 1.0 bright white)
        final luminance = (0.299 * r + 0.587 * g + 0.114 * b) / 255.0;

        // If pixel is darker than threshold, it's part of the signature stroke!
        if (luminance < threshold) {
          // Calculate opacity based on darkness
          final alpha = ((1.0 - (luminance / threshold)) * 255).clamp(100, 255).toInt();
          
          transparentImage.setPixelRgba(x, y, targetR, targetG, targetB, alpha);

          if (x < minX) minX = x;
          if (x > maxX) maxX = x;
          if (y < minY) minY = y;
          if (y > maxY) maxY = y;
          foundPixel = true;
        } else {
          // Paper background -> 100% transparent
          transparentImage.setPixelRgba(x, y, 0, 0, 0, 0);
        }
      }
    }

    if (!foundPixel || maxX <= minX || maxY <= minY) {
      return Uint8List.fromList(img.encodePng(transparentImage));
    }

    // Auto-crop with 15px padding
    const padding = 15;
    final cropX = (minX - padding).clamp(0, width - 1);
    final cropY = (minY - padding).clamp(0, height - 1);
    final cropW = ((maxX - minX) + padding * 2).clamp(10, width - cropX);
    final cropH = ((maxY - minY) + padding * 2).clamp(10, height - cropY);

    final croppedImage = img.copyCrop(
      transparentImage,
      x: cropX,
      y: cropY,
      width: cropW,
      height: cropH,
    );

    return Uint8List.fromList(img.encodePng(croppedImage));
  }
}
