import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;

/// A conservative, on-device paper detector. It finds the largest bright area
/// in a photo and deliberately falls back to the full image when unsure.
class PaperCropHelper {
  static Rect detectPaperBounds(Uint8List bytes) {
    final image = img.decodeImage(bytes);
    if (image == null) return const Rect.fromLTWH(0, 0, 1, 1);

    var minX = image.width;
    var minY = image.height;
    var maxX = 0;
    var maxY = 0;
    var count = 0;
    const step = 8;
    for (var y = 0; y < image.height; y += step) {
      for (var x = 0; x < image.width; x += step) {
        final pixel = image.getPixel(x, y);
        final luminance =
            (0.299 * pixel.r + 0.587 * pixel.g + 0.114 * pixel.b) / 255;
        if (luminance > .70) {
          minX = x < minX ? x : minX;
          minY = y < minY ? y : minY;
          maxX = x > maxX ? x : maxX;
          maxY = y > maxY ? y : maxY;
          count++;
        }
      }
    }
    if (count == 0 ||
        maxX - minX < image.width * .45 ||
        maxY - minY < image.height * .45) {
      return const Rect.fromLTWH(0, 0, 1, 1);
    }
    return Rect.fromLTRB(
      (minX / image.width).clamp(0, 1),
      (minY / image.height).clamp(0, 1),
      ((maxX + step) / image.width).clamp(0, 1),
      ((maxY + step) / image.height).clamp(0, 1),
    );
  }

  static Uint8List crop(Uint8List bytes, Rect normalizedBounds) {
    final image = img.decodeImage(bytes);
    if (image == null) return bytes;
    final left = (normalizedBounds.left * image.width).round().clamp(
      0,
      image.width - 1,
    );
    final top = (normalizedBounds.top * image.height).round().clamp(
      0,
      image.height - 1,
    );
    final right = (normalizedBounds.right * image.width).round().clamp(
      left + 1,
      image.width,
    );
    final bottom = (normalizedBounds.bottom * image.height).round().clamp(
      top + 1,
      image.height,
    );
    return Uint8List.fromList(
      img.encodeJpg(
        img.copyCrop(
          image,
          x: left,
          y: top,
          width: right - left,
          height: bottom - top,
        ),
      ),
    );
  }
}
