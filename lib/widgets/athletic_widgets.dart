import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:muscle_mapper/muscle_mapper.dart' as mm;
import '../data/granular_muscle_catalog.dart';
import '../models/fitness_models.dart';
import '../theme/app_theme.dart';

/// Glass / Bento surface card with subtle 1px border (no muddy shadows)
class BentoCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;
  final Color? borderColor;
  final Gradient? gradient;
  final double radius;

  const BentoCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.onTap,
    this.color,
    this.borderColor,
    this.gradient,
    this.radius = 22,
  });

  @override
  Widget build(BuildContext context) {
    final isLight = Theme.of(context).brightness == Brightness.light;
    final defaultBg = isLight ? Colors.white : AppColors.surface;
    final defaultBorder =
        isLight ? const Color(0x1F6D28D9) : AppColors.border;
    final useGradient = gradient != null && !isLight;
    final container = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: useGradient ? null : (color ?? defaultBg),
        gradient: useGradient ? gradient : null,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor ?? defaultBorder),
      ),
      child: child,
    );

    if (onTap == null) return container;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        child: container,
      ),
    );
  }
}

/// Glowing circular progress ring used in Home Weekly Target & Nutrition Calories
class SingleMetricRing extends StatelessWidget {
  final double progress;
  final double size;
  final double strokeWidth;
  final Color color;
  final Widget center;

  const SingleMetricRing({
    super.key,
    required this.progress,
    required this.center,
    this.size = 76,
    this.strokeWidth = 7,
    this.color = AppColors.volt,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _SingleRingPainter(
          progress: progress.clamp(0.0, 1.0),
          strokeWidth: strokeWidth,
          color: color,
        ),
        child: Center(child: center),
      ),
    );
  }
}

class _SingleRingPainter extends CustomPainter {
  final double progress;
  final double strokeWidth;
  final Color color;

  _SingleRingPainter({
    required this.progress,
    required this.strokeWidth,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - strokeWidth / 2;
    final bg = Paint()
      ..color = color.withValues(alpha: 0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    final fg = Paint()
      ..shader = SweepGradient(
        startAngle: -math.pi / 2,
        endAngle: 1.5 * math.pi,
        colors: [color.withValues(alpha: 0.7), color],
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, bg);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      fg,
    );
  }

  @override
  bool shouldRepaint(covariant _SingleRingPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}

/// Section micro-header (uppercase tracked athletic label)
class SectionLabel extends StatelessWidget {
  final String text;
  final Widget? trailing;
  const SectionLabel(this.text, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            text.toUpperCase(),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.4,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

/// Apple Fitness+ style concentric activity rings
class ActivityRingsWidget extends StatelessWidget {
  final double outerProgress;
  final double midProgress;
  final double innerProgress;
  final double size;

  const ActivityRingsWidget({
    super.key,
    required this.outerProgress,
    required this.midProgress,
    required this.innerProgress,
    this.size = 112,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _ActivityRingsPainter(
          outer: outerProgress.clamp(0.05, 1.0),
          mid: midProgress.clamp(0.05, 1.0),
          inner: innerProgress.clamp(0.05, 1.0),
        ),
        child: Center(
          child: Text(
            '${(outerProgress * 100).round()}%',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
              letterSpacing: -0.5,
            ),
          ),
        ),
      ),
    );
  }
}

class _ActivityRingsPainter extends CustomPainter {
  final double outer;
  final double mid;
  final double inner;

  _ActivityRingsPainter({
    required this.outer,
    required this.mid,
    required this.inner,
  });

  void _drawRing(
    Canvas canvas,
    Offset center,
    double radius,
    double stroke,
    double progress,
    Color color,
  ) {
    final bgPaint = Paint()
      ..color = color.withValues(alpha: 0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    final fgPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, bgPaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      fgPaint,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final stroke = size.width * 0.085;
    _drawRing(
      canvas,
      center,
      size.width / 2 - stroke * 0.7,
      stroke,
      outer,
      AppColors.volt,
    );
    _drawRing(
      canvas,
      center,
      size.width / 2 - stroke * 1.9,
      stroke,
      mid,
      AppColors.cyan,
    );
    _drawRing(
      canvas,
      center,
      size.width / 2 - stroke * 3.1,
      stroke,
      inner,
      AppColors.coral,
    );
  }

  @override
  bool shouldRepaint(covariant _ActivityRingsPainter oldDelegate) =>
      oldDelegate.outer != outer ||
      oldDelegate.mid != mid ||
      oldDelegate.inner != inner;
}

/// Clean mini bar sparkline (no cluttered axes)
class MiniBarChart extends StatelessWidget {
  final List<double> values;
  final Color color;
  final double height;

  const MiniBarChart({
    super.key,
    required this.values,
    this.color = AppColors.volt,
    this.height = 48,
  });

  @override
  Widget build(BuildContext context) {
    if (values.isEmpty) return SizedBox(height: height);
    final maxVal = values.reduce(math.max).clamp(1.0, double.infinity);

    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: values.asMap().entries.map((entry) {
          final isLast = entry.key == values.length - 1;
          final ratio = (entry.value / maxVal).clamp(0.12, 1.0);
          return Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 3),
              height: height * ratio,
              decoration: BoxDecoration(
                color: isLast ? color : color.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

/// Ultra-detailed 36-muscle anatomical SVG atlas powered by `muscle_mapper`.
/// Supports White Cinematic Studio mode (PDF spec: matte white/light-grey surface,
/// crisp shadow, crimson primary / amber secondary / blue stabilizer contrast).
class InteractiveBodySilhouette extends StatelessWidget {
  final bool isFront;
  final MuscleRegionId selected;
  final mm.Muscle? selectedGranular;
  final mm.AnatomyGender gender;
  final mm.AnatomyStyle style;
  final Map<MuscleRegionId, double> fatigue;
  final bool heatmap;
  final bool whiteStudio;
  final ValueChanged<MuscleRegionId> onSelect;
  final ValueChanged<mm.Muscle>? onSelectGranular;

  const InteractiveBodySilhouette({
    super.key,
    required this.isFront,
    required this.selected,
    this.selectedGranular,
    this.gender = mm.AnatomyGender.male,
    this.style = mm.AnatomyStyle.minimal,
    required this.fatigue,
    required this.heatmap,
    this.whiteStudio = true,
    required this.onSelect,
    this.onSelectGranular,
  });

  Set<mm.Muscle> _activeSet() {
    if (selectedGranular != null) return {selectedGranular!};
    return granularMuscleCatalog.values
        .where((info) => info.region == selected)
        .map((info) => info.muscle)
        .toSet();
  }

  @override
  Widget build(BuildContext context) {
    final active = _activeSet();
    final colors = <mm.Muscle, Color>{};

    if (heatmap) {
      for (final info in granularMuscleCatalog.values) {
        final pct = fatigue[info.region] ?? 0;
        if (pct >= 70) {
          colors[info.muscle] = const Color(0xFFDC2626);
        } else if (pct >= 40) {
          colors[info.muscle] = const Color(0xFFF59E0B);
        }
      }
    }
    for (final m in active) {
      colors[m] = whiteStudio ? const Color(0xFFDC2626) : AppColors.volt;
    }

    final mapper = SizedBox(
      width: 170,
      height: 355,
      child: mm.MuscleMapper(
        gender: gender,
        view: isFront ? mm.AnatomyView.front : mm.AnatomyView.back,
        assetProvider: mm.DefaultAnatomyProvider(style: style),
        activeMuscles: active,
        muscleColors: colors,
        highlightColor: whiteStudio ? const Color(0xFFDC2626) : AppColors.volt,
        baseColor: whiteStudio
            ? const Color(0xFFD6DAE2)
            : const Color(0xFF2B323E),
        onMuscleTapped: (m) {
          onSelectGranular?.call(m);
          final info = granularMuscleCatalog[m];
          if (info != null) onSelect(info.region);
        },
        loadingWidget: const SizedBox.shrink(),
      ),
    );

    if (!whiteStudio) return mapper;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const RadialGradient(
          center: Alignment(0, -0.15),
          radius: 0.95,
          colors: [Color(0xFFFFFFFF), Color(0xFFE7EAEF)],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x28000000),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: mapper,
    );
  }
}

/// Studio-rendered 3D warm-cream porcelain human figure that dynamically adapts
/// to the user's real body-fat % and waist ratio (sex-aware thresholds).
class RealisticBodyAvatar extends StatelessWidget {
  final double bodyFatPct;
  final double waistCm;
  final bool isMale;
  final double height;

  const RealisticBodyAvatar({
    super.key,
    required this.bodyFatPct,
    this.waistCm = 82.0,
    this.isMale = true,
    this.height = 285,
  });

  int get _tier {
    final highThresh = isMale ? 22.0 : 29.0;
    final midThresh = isMale ? 15.5 : 22.5;
    if (bodyFatPct >= highThresh) return 2;
    if (bodyFatPct >= midThresh) return 1;
    return 0;
  }

  String get _assetPath {
    switch (_tier) {
      case 2:
        return 'assets/images/body_highfat.jpg';
      case 1:
        return 'assets/images/body_average.jpg';
      default:
        return 'assets/images/body_lean.jpg';
    }
  }

  String get _tierLabel {
    final pct = '%${bodyFatPct.toStringAsFixed(1)}';
    switch (_tier) {
      case 2:
        return 'Yüksek Yağ • $pct';
      case 1:
        return 'Orta Form • $pct';
      default:
        return 'Fit Form • $pct';
    }
  }

  Color get _tierColor {
    switch (_tier) {
      case 2:
        return AppColors.orange;
      case 1:
        return AppColors.cyan;
      default:
        return AppColors.emerald;
    }
  }

  @override
  Widget build(BuildContext context) {
    final baseWaist = isMale ? 81.0 : 71.0;
    final widthScale = (waistCm / baseWaist).clamp(0.88, 1.24);
    return Container(
      width: height * 0.62,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _tierColor.withValues(alpha: 0.45), width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x28000000),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            child: Transform.scale(
              key: ValueKey('$_assetPath-${widthScale.toStringAsFixed(2)}'),
              scaleX: widthScale,
              scaleY: 1.0,
              child: Image.asset(
                _assetPath,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const Center(
                  child: Icon(
                    Icons.accessibility_new_rounded,
                    size: 56,
                    color: Color(0xFF9CA3AF),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 8,
            right: 8,
            bottom: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xDD090711),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: _tierColor.withValues(alpha: 0.6)),
              ),
              child: Text(
                _tierLabel,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w800,
                  color: _tierColor,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
