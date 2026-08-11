import 'dart:ui' as ui;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:e_signature_app/utils/theme.dart';

class OfficialStampWidget extends StatelessWidget {
  final String title; // e.g. HALMASHAURI YA WILAYA YA CHALINZE
  final String titleSub; // e.g. MKURUGENZI MTENDAJI
  final String dateText;
  final Color color;

  const OfficialStampWidget({
    super.key,
    this.title = 'HALMASHAURI YA WILAYA YA CHALINZE',
    this.titleSub = 'MKURUGENZI MTENDAJI WILAYA',
    this.dateText = '22/04/2026',
    this.color = AppTheme.stampBlue,
  });

  static Future<Uint8List> generateStampBytes({
    String title = 'HALMASHAURI YA WILAYA YA CHALINZE',
    String titleSub = 'MKURUGENZI MTENDAJI WILAYA',
    String dateText = '22/04/2026',
    Color color = AppTheme.stampBlue,
  }) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(
      recorder,
      Rect.fromPoints(const Offset(0, 0), const Offset(250, 250)),
    );

    final painter = _StampPainter(
      title: title,
      titleSub: titleSub,
      dateText: dateText,
      color: color,
    );
    painter.paint(canvas, const Size(250, 250));

    final picture = recorder.endRecording();
    final img = await picture.toImage(250, 250);
    final pngBytes = await img.toByteData(format: ui.ImageByteFormat.png);
    return pngBytes!.buffer.asUint8List();
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(180, 180),
      painter: _StampPainter(
        title: title,
        titleSub: titleSub,
        dateText: dateText,
        color: color,
      ),
    );
  }
}

class _StampPainter extends CustomPainter {
  final String title;
  final String titleSub;
  final String dateText;
  final Color color;

  _StampPainter({
    required this.title,
    required this.titleSub,
    required this.dateText,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - 8;

    final outerPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5;

    final innerPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    // Outer Circle
    canvas.drawCircle(center, radius, outerPaint);
    // Inner Circle
    canvas.drawCircle(center, radius - 8, innerPaint);

    // Center Details Text
    final textPainterCenter = TextPainter(
      text: TextSpan(
        children: [
          TextSpan(
            text: '$titleSub\n',
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
          TextSpan(
            text: dateText,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );

    textPainterCenter.layout(maxWidth: radius * 1.4);
    textPainterCenter.paint(
      canvas,
      Offset(
        center.dx - (textPainterCenter.width / 2),
        center.dy - (textPainterCenter.height / 2),
      ),
    );

    // Top Title Arc Text
    final titlePainter = TextPainter(
      text: TextSpan(
        text: title.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 8.5,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );
    titlePainter.layout(maxWidth: radius * 1.7);
    titlePainter.paint(
      canvas,
      Offset(
        center.dx - (titlePainter.width / 2),
        center.dy - radius + 12,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant _StampPainter oldDelegate) => true;
}
