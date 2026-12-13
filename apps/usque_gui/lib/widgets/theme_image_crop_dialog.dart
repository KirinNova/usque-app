import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

typedef ThemeImageCropResult = ({double cropX, double cropY, double cropScale});

/// SukiSU-Nova style concentric decorative rings drawn on Expressive hero cards.
class ConcentricRingsPainter extends CustomPainter {
  const ConcentricRingsPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.86, size.height * 0.25);
    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, size.height * 0.14, fillPaint);

    final strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    canvas.drawCircle(center, size.height * 0.36, strokePaint);
    canvas.drawCircle(center, size.height * 0.62, strokePaint);
    canvas.drawCircle(center, size.height * 0.88, strokePaint);
  }

  @override
  bool shouldRepaint(covariant ConcentricRingsPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Renders a local background image with custom pan/zoom framing, optional
/// Gaussian blur, and optional dim/brighten scrim.
class CroppedThemeImage extends StatelessWidget {
  const CroppedThemeImage({
    required this.path,
    this.cropX = 0.0,
    this.cropY = 0.0,
    this.cropScale = 1.0,
    this.blur = 0.0,
    this.maxBlurSigma = 24.0,
    this.dim = 0.0,
    super.key,
  });

  final String path;
  final double cropX;
  final double cropY;
  final double cropScale;
  final double blur;
  final double maxBlurSigma;
  final double dim;

  @override
  Widget build(BuildContext context) {
    final trimmed = path.trim();
    if (trimmed.isEmpty) return const SizedBox.shrink();

    final alignment = Alignment(cropX.clamp(-1.0, 1.0), cropY.clamp(-1.0, 1.0));
    Widget image = Image.file(
      File(trimmed),
      fit: BoxFit.cover,
      alignment: alignment,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (_, _, _) => const SizedBox.shrink(),
    );

    final effectiveScale = cropScale.clamp(1.0, 3.0);
    if (effectiveScale > 1.001) {
      image = Transform.scale(
        scale: effectiveScale,
        alignment: alignment,
        child: image,
      );
    }

    if (blur > 0.001) {
      final sigma = blur * maxBlurSigma;
      image = ImageFiltered(
        imageFilter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
        child: image,
      );
    }

    return ClipRect(
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          image,
          if (dim.abs() > 0.001)
            ColoredBox(
              color: (dim > 0 ? Colors.black : Colors.white).withValues(
                alpha: dim.abs().clamp(0.0, 0.8),
              ),
            ),
        ],
      ),
    );
  }
}

/// Opens an interactive drag, pinch-to-zoom, and slider crop dialog for any
/// local theme or card background image.
Future<ThemeImageCropResult?> showThemeImageCropDialog(
  BuildContext context, {
  required String imagePath,
  required double aspectRatio,
  required String title,
  required String hint,
  required String zoomLabel,
  required String resetLabel,
  required String cancelLabel,
  required String applyLabel,
  double initialCropX = 0.0,
  double initialCropY = 0.0,
  double initialCropScale = 1.0,
}) {
  return showDialog<ThemeImageCropResult>(
    context: context,
    builder: (dialogContext) => _ThemeImageCropDialog(
      imagePath: imagePath,
      aspectRatio: aspectRatio,
      title: title,
      hint: hint,
      zoomLabel: zoomLabel,
      resetLabel: resetLabel,
      cancelLabel: cancelLabel,
      applyLabel: applyLabel,
      initialCropX: initialCropX,
      initialCropY: initialCropY,
      initialCropScale: initialCropScale,
    ),
  );
}

class _ThemeImageCropDialog extends StatefulWidget {
  const _ThemeImageCropDialog({
    required this.imagePath,
    required this.aspectRatio,
    required this.title,
    required this.hint,
    required this.zoomLabel,
    required this.resetLabel,
    required this.cancelLabel,
    required this.applyLabel,
    required this.initialCropX,
    required this.initialCropY,
    required this.initialCropScale,
  });

  final String imagePath;
  final double aspectRatio;
  final String title;
  final String hint;
  final String zoomLabel;
  final String resetLabel;
  final String cancelLabel;
  final String applyLabel;
  final double initialCropX;
  final double initialCropY;
  final double initialCropScale;

  @override
  State<_ThemeImageCropDialog> createState() => _ThemeImageCropDialogState();
}

class _ThemeImageCropDialogState extends State<_ThemeImageCropDialog> {
  late double _cropX;
  late double _cropY;
  late double _cropScale;
  double _gestureStartScale = 1.0;

  @override
  void initState() {
    super.initState();
    _cropX = widget.initialCropX.clamp(-1.0, 1.0);
    _cropY = widget.initialCropY.clamp(-1.0, 1.0);
    _cropScale = widget.initialCropScale.clamp(1.0, 3.0);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final previewWidth = widget.aspectRatio < 1.0 ? 220.0 : 300.0;
    final previewHeight = (previewWidth / widget.aspectRatio).clamp(
      140.0,
      360.0,
    );

    return AlertDialog(
      title: Row(
        children: <Widget>[
          Expanded(child: Text(widget.title)),
          TextButton.icon(
            onPressed: () => setState(() {
              _cropX = 0.0;
              _cropY = 0.0;
              _cropScale = 1.0;
            }),
            icon: const Icon(LucideIcons.rotateCcw, size: 15),
            label: Text(widget.resetLabel),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              widget.hint,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            GestureDetector(
              onScaleStart: (_) {
                _gestureStartScale = _cropScale;
              },
              onScaleUpdate: (details) {
                setState(() {
                  if ((details.scale - 1.0).abs() > 0.005) {
                    _cropScale = (_gestureStartScale * details.scale).clamp(
                      1.0,
                      3.0,
                    );
                  }
                  final sensitivity = 1.4 / _cropScale;
                  _cropX =
                      (_cropX -
                              details.focalPointDelta.dx /
                                  previewWidth *
                                  sensitivity)
                          .clamp(-1.0, 1.0);
                  _cropY =
                      (_cropY -
                              details.focalPointDelta.dy /
                                  previewHeight *
                                  sensitivity)
                          .clamp(-1.0, 1.0);
                });
              },
              child: Container(
                width: previewWidth,
                height: previewHeight,
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: scheme.primary.withValues(alpha: 0.7),
                    width: 2,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    CroppedThemeImage(
                      path: widget.imagePath,
                      cropX: _cropX,
                      cropY: _cropY,
                      cropScale: _cropScale,
                    ),
                    const IgnorePointer(
                      child: CustomPaint(painter: _CropRuleOfThirdsPainter()),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: <Widget>[
                Text(widget.zoomLabel, style: theme.textTheme.labelMedium),
                Expanded(
                  child: Slider(
                    value: _cropScale,
                    min: 1.0,
                    max: 3.0,
                    divisions: 20,
                    onChanged: (v) => setState(() => _cropScale = v),
                  ),
                ),
                Text(
                  '${_cropScale.toStringAsFixed(1)}x',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.primary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(widget.cancelLabel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(
            context,
          ).pop((cropX: _cropX, cropY: _cropY, cropScale: _cropScale)),
          child: Text(widget.applyLabel),
        ),
      ],
    );
  }
}

class _CropRuleOfThirdsPainter extends CustomPainter {
  const _CropRuleOfThirdsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.45)
      ..strokeWidth = 1;
    final thirdW = size.width / 3;
    final thirdH = size.height / 3;
    canvas.drawLine(Offset(thirdW, 0), Offset(thirdW, size.height), paint);
    canvas.drawLine(
      Offset(thirdW * 2, 0),
      Offset(thirdW * 2, size.height),
      paint,
    );
    canvas.drawLine(Offset(0, thirdH), Offset(size.width, thirdH), paint);
    canvas.drawLine(
      Offset(0, thirdH * 2),
      Offset(size.width, thirdH * 2),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _CropRuleOfThirdsPainter oldDelegate) => false;
}
