import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:e_signature_app/utils/paper_crop_helper.dart';
import 'package:e_signature_app/utils/theme.dart';

class PaperCropScreen extends StatefulWidget {
  final Uint8List imageBytes;
  final bool selectSignature;
  const PaperCropScreen({
    super.key,
    required this.imageBytes,
    this.selectSignature = false,
  });

  @override
  State<PaperCropScreen> createState() => _PaperCropScreenState();
}

class _PaperCropScreenState extends State<PaperCropScreen> {
  late Rect _crop = widget.selectSignature
      ? const Rect.fromLTWH(.15, .30, .70, .40)
      : PaperCropHelper.detectPaperBounds(widget.imageBytes);
  late final img.Image? _source = img.decodeImage(widget.imageBytes);

  void _moveHandle(int index, Offset point) {
    final x = point.dx.clamp(0.0, 1.0).toDouble();
    final y = point.dy.clamp(0.0, 1.0).toDouble();
    setState(() {
      switch (index) {
        case 0:
          _crop = Rect.fromLTRB(
            x.clamp(0, _crop.right - .05),
            y.clamp(0, _crop.bottom - .05),
            _crop.right,
            _crop.bottom,
          );
          break;
        case 1:
          _crop = Rect.fromLTRB(
            _crop.left,
            y.clamp(0, _crop.bottom - .05),
            x.clamp(_crop.left + .05, 1),
            _crop.bottom,
          );
          break;
        case 2:
          _crop = Rect.fromLTRB(
            _crop.left,
            _crop.top,
            x.clamp(_crop.left + .05, 1),
            y.clamp(_crop.top + .05, 1),
          );
          break;
        default:
          _crop = Rect.fromLTRB(
            x.clamp(0, _crop.right - .05),
            _crop.top,
            _crop.right,
            y.clamp(_crop.top + .05, 1),
          );
      }
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        widget.selectSignature
            ? 'Select signature'
            : 'Rekebisha kingo za karatasi',
      ),
    ),
    body: Column(
      children: [
        Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            widget.selectSignature
                ? 'Move the four points around the signature only. Paper and other writing will be removed.'
                : 'Kingo zimegunduliwa moja kwa moja. Vuta nukta nne ikiwa karatasi haijachaguliwa vizuri.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppTheme.textMuted),
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final size = Size(constraints.maxWidth, constraints.maxHeight);
              final aspect = (_source?.width ?? 1) / (_source?.height ?? 1);
              final displaySize = size.width / size.height > aspect
                  ? Size(size.height * aspect, size.height)
                  : Size(size.width, size.width / aspect);
              final imageRect = Rect.fromCenter(
                center: size.center(Offset.zero),
                width: displaySize.width,
                height: displaySize.height,
              );
              return GestureDetector(
                onPanUpdate: (details) {},
                child: Stack(
                  children: [
                    Positioned.fromRect(
                      rect: imageRect,
                      child: Image.memory(widget.imageBytes, fit: BoxFit.fill),
                    ),
                    // The displayed image is fitted within this area; keeping the crop interaction
                    // in the same normalized coordinate space makes its edges predictable.
                    Positioned.fill(
                      child: LayoutBuilder(
                        builder: (context, box) {
                          final r = Rect.fromLTRB(
                            imageRect.left + _crop.left * imageRect.width,
                            imageRect.top + _crop.top * imageRect.height,
                            imageRect.left + _crop.right * imageRect.width,
                            imageRect.top + _crop.bottom * imageRect.height,
                          );
                          final points = [
                            r.topLeft,
                            r.topRight,
                            r.bottomRight,
                            r.bottomLeft,
                          ];
                          return Stack(
                            children: [
                              Positioned.fromRect(
                                rect: r,
                                child: IgnorePointer(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: AppTheme.accentTeal,
                                        width: 3,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              for (var i = 0; i < points.length; i++)
                                Positioned(
                                  left: points[i].dx - 16,
                                  top: points[i].dy - 16,
                                  child: GestureDetector(
                                    onPanUpdate: (d) => _moveHandle(
                                      i,
                                      Offset(
                                        (points[i].dx +
                                                d.delta.dx -
                                                imageRect.left) /
                                            imageRect.width,
                                        (points[i].dy +
                                                d.delta.dy -
                                                imageRect.top) /
                                            imageRect.height,
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.radio_button_checked,
                                      color: AppTheme.accentTeal,
                                      size: 32,
                                    ),
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.accentTeal,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(16),
                ),
                onPressed: () => Navigator.pop(
                  context,
                  PaperCropHelper.crop(widget.imageBytes, _crop),
                ),
                icon: const Icon(Icons.check),
                label: Text(
                  widget.selectSignature
                      ? 'Use selected signature'
                      : 'Tumia kingo hizi',
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
