import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Kartu Hero hijau botanical dengan motif lengkungan kontur topografi di sudut kanan
class TopographicHeroCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;

  const TopographicHeroCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.borderRadius = 22,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          color: AppColors.lightBotanical,
        ),
        child: CustomPaint(
          painter: _TopographicPainter(),
          child: Padding(
            padding: padding,
            child: child,
          ),
        ),
      ),
    );
  }
}

class _TopographicPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.065)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final center = Offset(size.width * 0.92, size.height * 0.35);
    for (int i = 1; i <= 5; i++) {
      final radius = i * 24.0;
      canvas.drawOval(
        Rect.fromCenter(center: center, width: radius * 2.1, height: radius * 1.65),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Titik status dengan efek denyut lembut saat aktif (online / measuring)
class PulsingDot extends StatefulWidget {
  final Color color;
  final bool active;
  final double size;

  const PulsingDot({
    super.key,
    required this.color,
    this.active = true,
    this.size = 7,
  });

  @override
  State<PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<PulsingDot> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.active) {
      return CircleAvatar(radius: widget.size / 2, backgroundColor: widget.color);
    }
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) {
        return Container(
          width: widget.size + 4,
          height: widget.size + 4,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: widget.color.withOpacity(0.18 + (_ctrl.value * 0.22)),
          ),
          child: CircleAvatar(
            radius: widget.size / 2,
            backgroundColor: widget.color,
          ),
        );
      },
    );
  }
}

/// Angka metrik yang bergulir mulus saat nilai sensor diperbarui
class AnimatedMetricText extends StatelessWidget {
  final double value;
  final int fractionDigits;
  final TextStyle style;

  const AnimatedMetricText({
    super.key,
    required this.value,
    this.fractionDigits = 1,
    required this.style,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: value),
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
      builder: (_, animatedVal, __) {
        return Text(
          animatedVal.toStringAsFixed(fractionDigits),
          style: style,
        );
      },
    );
  }
}
/// Bar indikator visual untuk melihat posisi bacaan terhadap zona ideal tanaman jeruk
class IdealRangeBar extends StatelessWidget {
  final double value;
  final double minScale;
  final double maxScale;
  final double idealStart;
  final double idealEnd;
  final Color activeColor;

  const IdealRangeBar({
    super.key,
    required this.value,
    required this.minScale,
    required this.maxScale,
    required this.idealStart,
    required this.idealEnd,
    required this.activeColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final trackColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    final span = (maxScale - minScale) == 0 ? 1.0 : (maxScale - minScale);
    final ratio = ((value - minScale) / span).clamp(0.0, 1.0);
    final idealStartRatio = ((idealStart - minScale) / span).clamp(0.0, 1.0);
    final idealEndRatio = ((idealEnd - minScale) / span).clamp(0.0, 1.0);

    return LayoutBuilder(
      builder: (context, constraints) {
        final totalW = constraints.maxWidth;
        final markerX = (totalW * ratio - 4).clamp(0.0, totalW - 8);
        final idealLeft = totalW * idealStartRatio;
        final idealWidth = (totalW * (idealEndRatio - idealStartRatio)).clamp(8.0, totalW);

        return SizedBox(
          height: 10,
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              // Track dasar
              Container(
                height: 4,
                width: totalW,
                decoration: BoxDecoration(
                  color: trackColor,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              // Zona ideal
              Positioned(
                left: idealLeft,
                child: Container(
                  height: 4,
                  width: idealWidth,
                  decoration: BoxDecoration(
                    color: activeColor.withOpacity(0.28),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              // Penanda posisi nilai saat ini
              Positioned(
                left: markerX,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: activeColor,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
/// Gelombang sonar konsentris di sekitar cincin timer saat pengukuran aktif
class SonarRippleRing extends StatefulWidget {
  final bool active;
  final Color color;
  final double size;
  final Widget child;

  const SonarRippleRing({
    super.key,
    required this.active,
    required this.color,
    this.size = 136,
    required this.child,
  });

  @override
  State<SonarRippleRing> createState() => _SonarRippleRingState();
}

class _SonarRippleRingState extends State<SonarRippleRing> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );
    if (widget.active) _ctrl.repeat();
  }

  @override
  void didUpdateWidget(covariant SonarRippleRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !_ctrl.isAnimating) {
      _ctrl.repeat();
    } else if (!widget.active && _ctrl.isAnimating) {
      _ctrl.stop();
      _ctrl.reset();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (widget.active)
            AnimatedBuilder(
              animation: _ctrl,
              builder: (_, __) {
                return CustomPaint(
                  size: Size(widget.size, widget.size),
                  painter: _SonarPainter(progress: _ctrl.value, color: widget.color),
                );
              },
            ),
          widget.child,
        ],
      ),
    );
  }
}

class _SonarPainter extends CustomPainter {
  final double progress;
  final Color color;

  _SonarPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = size.width / 2;

    for (int wave = 0; wave < 2; wave++) {
      final waveProgress = (progress + (wave * 0.5)) % 1.0;
      final radius = 54 + (maxRadius - 54) * waveProgress;
      final opacity = (1.0 - waveProgress).clamp(0.0, 1.0) * 0.35;

      final paint = Paint()
        ..color = color.withOpacity(opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6;

      canvas.drawCircle(center, radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SonarPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}

/// Animasi masuk bertahap (fade + slide halus) untuk elemen halaman
class StaggeredEntrance extends StatefulWidget {
  final int index;
  final Widget child;

  const StaggeredEntrance({
    super.key,
    required this.index,
    required this.child,
  });

  @override
  State<StaggeredEntrance> createState() => _StaggeredEntranceState();
}

class _StaggeredEntranceState extends State<StaggeredEntrance> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.045),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));

    Future.delayed(Duration(milliseconds: 55 * widget.index), () {
      if (mounted) _ctrl.forward();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(
        position: _slide,
        child: widget.child,
      ),
    );
  }
}

/// Efek tekan taktil (mengecil halus ke 0.97x saat disentuh jari)
class ScaleTapWrapper extends StatefulWidget {
  final VoidCallback? onTap;
  final Widget child;

  const ScaleTapWrapper({
    super.key,
    required this.onTap,
    required this.child,
  });

  @override
  State<ScaleTapWrapper> createState() => _ScaleTapWrapperState();
}

class _ScaleTapWrapperState extends State<ScaleTapWrapper> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: widget.onTap == null ? null : (_) => setState(() => _pressed = true),
      onTapUp: widget.onTap == null ? null : (_) => setState(() => _pressed = false),
      onTapCancel: widget.onTap == null ? null : () => setState(() => _pressed = false),
      onTap: widget.onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeOutQuad,
        child: widget.child,
      ),
    );
  }
}