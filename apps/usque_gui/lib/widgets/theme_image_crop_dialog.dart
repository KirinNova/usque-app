import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

enum ThemeCropRatio {
  screen,
  square,
  portrait3x4,
  landscape4x3,
  portrait9x16,
  landscape16x9,
}

typedef ThemeImageCropResult = ({
  double cropX,
  double cropY,
  double cropScale,
  int quarterTurns,
});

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

/// Renders a local image with custom pan/zoom framing, 90-degree rotation,
/// optional Gaussian blur, and optional dim/brighten scrim.
class CroppedThemeImage extends StatelessWidget {
  const CroppedThemeImage({
    required this.path,
    this.cropX = 0.0,
    this.cropY = 0.0,
    this.cropScale = 1.0,
    this.quarterTurns = 0,
    this.blur = 0.0,
    this.maxBlurSigma = 24.0,
    this.dim = 0.0,
    this.cacheWidth,
    this.fallback,
    super.key,
  });

  final String path;
  final double cropX;
  final double cropY;
  final double cropScale;
  final int quarterTurns;
  final double blur;
  final double maxBlurSigma;
  final double dim;
  final int? cacheWidth;
  final Widget? fallback;

  @override
  Widget build(BuildContext context) {
    final trimmed = path.trim();
    final emptyWidget = fallback ?? const SizedBox.shrink();
    if (trimmed.isEmpty) return emptyWidget;

    final alignment = Alignment(cropX.clamp(-1.0, 1.0), cropY.clamp(-1.0, 1.0));
    Widget image = Image.file(
      File(trimmed),
      fit: BoxFit.cover,
      alignment: alignment,
      width: double.infinity,
      height: double.infinity,
      cacheWidth: cacheWidth,
      filterQuality: FilterQuality.medium,
      gaplessPlayback: true,
      errorBuilder: (_, _, _) => emptyWidget,
    );

    final turns = ((quarterTurns % 4) + 4) % 4;
    if (turns != 0) {
      image = RotatedBox(quarterTurns: turns, child: image);
    }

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

    return RepaintBoundary(
      child: ClipRect(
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
      ),
    );
  }
}

/// Opens a full-screen Material 3 Expressive image cropper modeled after
/// SukiSU-Nova's `BackgroundCropScreenMaterial` whenever the user selects
/// a wallpaper, card image, or custom icon.
Future<ThemeImageCropResult?> showThemeImageCropDialog(
  BuildContext context, {
  required String imagePath,
  required ThemeCropRatio initialRatio,
  required String title,
  required String hint,
  required String screenRatioLabel,
  required String useOriginalLabel,
  required String rotateLabel,
  required String zoomLabel,
  required String resetLabel,
  required String cancelLabel,
  required String applyLabel,
  double initialCropX = 0.0,
  double initialCropY = 0.0,
  double initialCropScale = 1.0,
  int initialQuarterTurns = 0,
  bool circularPreview = false,
}) {
  return Navigator.of(context, rootNavigator: true).push<ThemeImageCropResult>(
    MaterialPageRoute<ThemeImageCropResult>(
      fullscreenDialog: true,
      builder: (_) => _ThemeImageCropScreen(
        imagePath: imagePath,
        initialRatio: initialRatio,
        title: title,
        hint: hint,
        screenRatioLabel: screenRatioLabel,
        useOriginalLabel: useOriginalLabel,
        rotateLabel: rotateLabel,
        zoomLabel: zoomLabel,
        resetLabel: resetLabel,
        cancelLabel: cancelLabel,
        applyLabel: applyLabel,
        initialCropX: initialCropX,
        initialCropY: initialCropY,
        initialCropScale: initialCropScale,
        initialQuarterTurns: initialQuarterTurns,
        circularPreview: circularPreview,
      ),
    ),
  );
}

class _ThemeImageCropScreen extends StatefulWidget {
  const _ThemeImageCropScreen({
    required this.imagePath,
    required this.initialRatio,
    required this.title,
    required this.hint,
    required this.screenRatioLabel,
    required this.useOriginalLabel,
    required this.rotateLabel,
    required this.zoomLabel,
    required this.resetLabel,
    required this.cancelLabel,
    required this.applyLabel,
    required this.initialCropX,
    required this.initialCropY,
    required this.initialCropScale,
    required this.initialQuarterTurns,
    required this.circularPreview,
  });

  final String imagePath;
  final ThemeCropRatio initialRatio;
  final String title;
  final String hint;
  final String screenRatioLabel;
  final String useOriginalLabel;
  final String rotateLabel;
  final String zoomLabel;
  final String resetLabel;
  final String cancelLabel;
  final String applyLabel;
  final double initialCropX;
  final double initialCropY;
  final double initialCropScale;
  final int initialQuarterTurns;
  final bool circularPreview;

  @override
  State<_ThemeImageCropScreen> createState() => _ThemeImageCropScreenState();
}

class _ThemeImageCropScreenState extends State<_ThemeImageCropScreen> {
  late ThemeCropRatio _ratio;
  late double _cropX;
  late double _cropY;
  late double _cropScale;
  late int _quarterTurns;
  double _gestureStartScale = 1.0;

  @override
  void initState() {
    super.initState();
    _ratio = widget.initialRatio;
    _cropX = widget.initialCropX.clamp(-1.0, 1.0);
    _cropY = widget.initialCropY.clamp(-1.0, 1.0);
    _cropScale = widget.initialCropScale.clamp(1.0, 3.0);
    _quarterTurns = ((widget.initialQuarterTurns % 4) + 4) % 4;
  }

  double _resolveAspectRatio(Size screenSize) {
    final screenAspect = screenSize.height > 0
        ? (screenSize.width / screenSize.height).clamp(0.42, 2.2)
        : 9 / 16;
    return switch (_ratio) {
      ThemeCropRatio.screen => screenAspect,
      ThemeCropRatio.square => 1.0,
      ThemeCropRatio.portrait3x4 => 3 / 4,
      ThemeCropRatio.landscape4x3 => 4 / 3,
      ThemeCropRatio.portrait9x16 => 9 / 16,
      ThemeCropRatio.landscape16x9 => 16 / 9,
    };
  }

  String _ratioLabel(ThemeCropRatio ratio) => switch (ratio) {
    ThemeCropRatio.screen => widget.screenRatioLabel,
    ThemeCropRatio.square => '1:1',
    ThemeCropRatio.portrait3x4 => '3:4',
    ThemeCropRatio.landscape4x3 => '4:3',
    ThemeCropRatio.portrait9x16 => '9:16',
    ThemeCropRatio.landscape16x9 => '16:9',
  };

  void _resetAll() {
    setState(() {
      _cropX = 0.0;
      _cropY = 0.0;
      _cropScale = 1.0;
      _quarterTurns = 0;
    });
  }

  void _rotate90() {
    setState(() {
      _quarterTurns = (_quarterTurns + 1) % 4;
      _cropX = 0.0;
      _cropY = 0.0;
      _cropScale = 1.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final screenSize = MediaQuery.sizeOf(context);
    final viewportAspect = _resolveAspectRatio(screenSize);

    return Scaffold(
      backgroundColor: scheme.surface,
      appBar: AppBar(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          tooltip: widget.cancelLabel,
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.close_rounded),
        ),
        title: Text(widget.title),
        actions: <Widget>[
          IconButton(
            tooltip: widget.useOriginalLabel,
            onPressed: () => Navigator.of(
              context,
            ).pop((cropX: 0.0, cropY: 0.0, cropScale: 1.0, quarterTurns: 0)),
            icon: const Icon(Icons.image_outlined),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 4, right: 12),
            child: FilledButton(
              onPressed: () => Navigator.of(context).pop((
                cropX: _cropX,
                cropY: _cropY,
                cropScale: _cropScale,
                quarterTurns: _quarterTurns,
              )),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 20),
              ),
              child: Text(widget.applyLabel),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          child: Column(
            children: <Widget>[
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final maxW = constraints.maxWidth.clamp(1.0, 960.0);
                    final maxH = constraints.maxHeight.clamp(1.0, 960.0);
                    final double cropW;
                    final double cropH;
                    if (maxW / maxH > viewportAspect) {
                      cropH = maxH;
                      cropW = maxH * viewportAspect;
                    } else {
                      cropW = maxW;
                      cropH = maxW / viewportAspect;
                    }
                    return Center(
                      child: GestureDetector(
                        onScaleStart: (_) {
                          _gestureStartScale = _cropScale;
                        },
                        onScaleUpdate: (details) {
                          setState(() {
                            if ((details.scale - 1.0).abs() > 0.005) {
                              _cropScale = (_gestureStartScale * details.scale)
                                  .clamp(1.0, 3.0);
                            }
                            final sensitivity = 1.5 / _cropScale;
                            final rawDx =
                                details.focalPointDelta.dx /
                                cropW *
                                sensitivity;
                            final rawDy =
                                details.focalPointDelta.dy /
                                cropH *
                                sensitivity;
                            final (rotDx, rotDy) = switch (_quarterTurns) {
                              1 => (rawDy, -rawDx),
                              2 => (-rawDx, -rawDy),
                              3 => (-rawDy, rawDx),
                              _ => (rawDx, rawDy),
                            };
                            _cropX = (_cropX - rotDx).clamp(-1.0, 1.0);
                            _cropY = (_cropY - rotDy).clamp(-1.0, 1.0);
                          });
                        },
                        child: Container(
                          width: cropW,
                          height: cropH,
                          decoration: BoxDecoration(
                            color: Colors.black,
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(
                              color: scheme.outlineVariant.withValues(
                                alpha: 0.5,
                              ),
                              width: 1.5,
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
                                quarterTurns: _quarterTurns,
                              ),
                              IgnorePointer(
                                child: CustomPaint(
                                  painter: _CropRuleOfThirdsPainter(
                                    circular: widget.circularPreview,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      widget.hint,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    if (!widget.circularPreview) ...<Widget>[
                      const SizedBox(height: 10),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: <Widget>[
                            for (final ratio
                                in ThemeCropRatio.values) ...<Widget>[
                              FilterChip(
                                selected: _ratio == ratio,
                                showCheckmark: false,
                                avatar: _ratio == ratio
                                    ? const Icon(Icons.check_rounded, size: 17)
                                    : null,
                                label: Text(_ratioLabel(ratio)),
                                shape: const StadiumBorder(),
                                onSelected: (_) {
                                  setState(() {
                                    _ratio = ratio;
                                    _cropX = 0.0;
                                    _cropY = 0.0;
                                    _cropScale = 1.0;
                                  });
                                },
                              ),
                              const SizedBox(width: 8),
                            ],
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    Row(
                      children: <Widget>[
                        IconButton.filledTonal(
                          tooltip: widget.rotateLabel,
                          onPressed: _rotate90,
                          icon: const Icon(Icons.rotate_right_rounded),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filledTonal(
                          tooltip: widget.resetLabel,
                          onPressed: _resetAll,
                          icon: const Icon(Icons.restart_alt_rounded),
                        ),
                        const SizedBox(width: 12),
                        Icon(
                          LucideIcons.zoomIn,
                          size: 16,
                          color: scheme.onSurfaceVariant,
                        ),
                        Expanded(
                          child: Slider(
                            value: _cropScale,
                            min: 1.0,
                            max: 3.0,
                            divisions: 40,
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
            ],
          ),
        ),
      ),
    );
  }
}

class _CropRuleOfThirdsPainter extends CustomPainter {
  const _CropRuleOfThirdsPainter({this.circular = false});

  final bool circular;

  @override
  void paint(Canvas canvas, Size size) {
    if (circular) {
      final radius = (size.shortestSide / 2) - 4;
      final center = Offset(size.width / 2, size.height / 2);
      final veilPath = Path()
        ..addRect(Offset.zero & size)
        ..addOval(Rect.fromCircle(center: center, radius: radius))
        ..fillType = PathFillType.evenOdd;
      canvas.drawPath(
        veilPath,
        Paint()..color = Colors.black.withValues(alpha: 0.45),
      );
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.85)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );
      return;
    }
    final linePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.34)
      ..strokeWidth = 1.0;
    for (var i = 1; i <= 2; i++) {
      final dx = size.width * i / 3;
      final dy = size.height * i / 3;
      canvas.drawLine(Offset(dx, 0), Offset(dx, size.height), linePaint);
      canvas.drawLine(Offset(0, dy), Offset(size.width, dy), linePaint);
    }

    final cornerPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.85)
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    const len = 18.0;
    const pad = 12.0;
    canvas.drawLine(
      const Offset(pad, pad),
      const Offset(pad + len, pad),
      cornerPaint,
    );
    canvas.drawLine(
      const Offset(pad, pad),
      const Offset(pad, pad + len),
      cornerPaint,
    );
    canvas.drawLine(
      Offset(size.width - pad, pad),
      Offset(size.width - pad - len, pad),
      cornerPaint,
    );
    canvas.drawLine(
      Offset(size.width - pad, pad),
      Offset(size.width - pad, pad + len),
      cornerPaint,
    );
    canvas.drawLine(
      Offset(pad, size.height - pad),
      Offset(pad + len, size.height - pad),
      cornerPaint,
    );
    canvas.drawLine(
      Offset(pad, size.height - pad),
      Offset(pad, size.height - pad - len),
      cornerPaint,
    );
    canvas.drawLine(
      Offset(size.width - pad, size.height - pad),
      Offset(size.width - pad - len, size.height - pad),
      cornerPaint,
    );
    canvas.drawLine(
      Offset(size.width - pad, size.height - pad),
      Offset(size.width - pad, size.height - pad - len),
      cornerPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _CropRuleOfThirdsPainter oldDelegate) =>
      oldDelegate.circular != circular;
}
