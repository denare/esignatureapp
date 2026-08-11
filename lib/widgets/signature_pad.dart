import 'dart:ui' as ui;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:e_signature_app/utils/theme.dart';

class DrawnLine {
  final List<Offset> path;
  final Color color;
  final double strokeWidth;

  DrawnLine({
    required this.path,
    required this.color,
    required this.strokeWidth,
  });
}

class SignaturePad extends StatefulWidget {
  final Color initialColor;
  final double initialWidth;
  final Function(Uint8List bytes) onSignatureCaptured;

  const SignaturePad({
    super.key,
    this.initialColor = const Color(0xFF1D4ED8),
    this.initialWidth = 3.5,
    required this.onSignatureCaptured,
  });

  @override
  State<SignaturePad> createState() => _SignaturePadState();
}

class _SignaturePadState extends State<SignaturePad> {
  final List<DrawnLine> _lines = [];
  DrawnLine? _currentLine;
  late Color _selectedColor;
  late double _selectedWidth;

  final List<Color> _availableColors = [
    const Color(0xFF1D4ED8), // Royal Blue
    const Color(0xFF0F172A), // Dark Ink
    const Color(0xFFDC2626), // Official Red
    const Color(0xFF047857), // Official Emerald
  ];

  @override
  void initState() {
    super.initState();
    _selectedColor = widget.initialColor;
    _selectedWidth = widget.initialWidth;
  }

  void _clear() {
    setState(() {
      _lines.clear();
      _currentLine = null;
    });
  }

  void _undo() {
    if (_lines.isNotEmpty) {
      setState(() {
        _lines.removeLast();
      });
    }
  }

  Future<void> _captureSignature() async {
    if (_lines.isEmpty && _currentLine == null) return;

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(
      recorder,
      Rect.fromPoints(const Offset(0, 0), const Offset(600, 300)),
    );

    final painter = _SignaturePainter(
      lines: _lines,
      currentLine: _currentLine,
    );
    painter.paint(canvas, const Size(600, 300));

    final picture = recorder.endRecording();
    final img = await picture.toImage(600, 300);
    final pngBytes = await img.toByteData(format: ui.ImageByteFormat.png);

    if (pngBytes != null) {
      widget.onSignatureCaptured(pngBytes.buffer.asUint8List());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Pen Color & Width Toolbar
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          color: AppTheme.bgLight,
          child: Row(
            children: [
              const Text('Wino (Ink):', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(width: 12),
              ..._availableColors.map((color) {
                final isSelected = _selectedColor == color;
                return GestureDetector(
                  onTap: () => setState(() => _selectedColor = color),
                  child: Container(
                    margin: const EdgeInsets.only(right: 10),
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: isSelected
                          ? Border.all(color: AppTheme.accentTeal, width: 2.5)
                          : null,
                    ),
                    child: CircleAvatar(
                      radius: 12,
                      backgroundColor: color,
                    ),
                  ),
                );
              }),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.undo, size: 20),
                tooltip: 'Tengua (Undo)',
                onPressed: _lines.isNotEmpty ? _undo : null,
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
                tooltip: 'Futa (Clear)',
                onPressed: _lines.isNotEmpty ? _clear : null,
              ),
            ],
          ),
        ),

        // Drawing Canvas Box
        Container(
          height: 220,
          margin: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.accentTeal.withValues(alpha: 0.4), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Stack(
            children: [
              // Signature Guideline
              Positioned(
                bottom: 45,
                left: 30,
                right: 30,
                child: Container(
                  height: 1,
                  color: Colors.grey.shade300,
                ),
              ),
              const Positioned(
                bottom: 20,
                right: 30,
                child: Text(
                  'Saini Hapa (Sign Above Line)',
                  style: TextStyle(color: Colors.grey, fontSize: 11, fontStyle: FontStyle.italic),
                ),
              ),

              // Touch GestureDetector
              GestureDetector(
                onPanStart: (details) {
                  setState(() {
                    _currentLine = DrawnLine(
                      path: [details.localPosition],
                      color: _selectedColor,
                      strokeWidth: _selectedWidth,
                    );
                  });
                },
                onPanUpdate: (details) {
                  if (_currentLine != null) {
                    setState(() {
                      _currentLine!.path.add(details.localPosition);
                    });
                  }
                },
                onPanEnd: (details) {
                  if (_currentLine != null) {
                    setState(() {
                      _lines.add(_currentLine!);
                      _currentLine = null;
                    });
                  }
                },
                child: CustomPaint(
                  painter: _SignaturePainter(
                    lines: _lines,
                    currentLine: _currentLine,
                  ),
                  size: Size.infinite,
                ),
              ),
            ],
          ),
        ),

        // Bottom Actions
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.refresh, size: 18),
                  label: const Text('Anza Upya'),
                  onPressed: _clear,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.check, size: 18),
                  label: const Text('Weka Saini'),
                  onPressed: (_lines.isNotEmpty || _currentLine != null)
                      ? _captureSignature
                      : null,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    backgroundColor: AppTheme.accentTeal,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SignaturePainter extends CustomPainter {
  final List<DrawnLine> lines;
  final DrawnLine? currentLine;

  _SignaturePainter({
    required this.lines,
    this.currentLine,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (final line in lines) {
      _drawLine(canvas, line);
    }
    if (currentLine != null) {
      _drawLine(canvas, currentLine!);
    }
  }

  void _drawLine(Canvas canvas, DrawnLine line) {
    if (line.path.isEmpty) return;

    final paint = Paint()
      ..color = line.color
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = line.strokeWidth
      ..style = PaintingStyle.stroke;

    if (line.path.length == 1) {
      canvas.drawCircle(line.path.first, line.strokeWidth / 2, paint);
      return;
    }

    final path = Path();
    path.moveTo(line.path.first.dx, line.path.first.dy);

    for (int i = 0; i < line.path.length - 1; i++) {
      final p0 = line.path[i];
      final p1 = line.path[i + 1];
      final mid = Offset((p0.dx + p1.dx) / 2, (p0.dy + p1.dy) / 2);
      path.quadraticBezierTo(p0.dx, p0.dy, mid.dx, mid.dy);
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _SignaturePainter oldDelegate) => true;
}
