import 'dart:math';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

Future<void> openLink(Uri uri) async {
  await launchUrl(uri);
}

/// A rounded "bento" card that lifts slightly on mouse hover.
class BentoCard extends StatefulWidget {
  const BentoCard({super.key, required this.child, this.title, this.icon});

  final Widget child;
  final String? title;
  final IconData? icon;

  @override
  State<BentoCard> createState() => _BentoCardState();
}

class _BentoCardState extends State<BentoCard> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        transform: Matrix4.translationValues(0, _hover ? -4 : 0, 0),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: scheme.surface.withValues(alpha: 0.88),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: _hover
                ? scheme.primary.withValues(alpha: 0.6)
                : scheme.onSurface.withValues(alpha: 0.09),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: _hover ? 0.18 : 0.07),
              blurRadius: _hover ? 32 : 18,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.title != null) ...[
              Row(
                children: [
                  Icon(widget.icon, size: 20, color: scheme.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      widget.title!.toUpperCase(),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.8,
                        color: scheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
            ],
            widget.child,
          ],
        ),
      ),
    );
  }
}

/// Fades and slides a child in when the page loads.
class FadeIn extends StatelessWidget {
  const FadeIn({super.key, required this.order, required this.child});

  final int order;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final delay = order * 120;
    final total = delay + 600;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      curve: Interval(delay / total, 1, curve: Curves.easeOutCubic),
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(offset: Offset(0, 28 * (1 - t)), child: child),
      ),
      child: child,
    );
  }
}

/// Animated network topology behind the page: nodes, links and packets.
class NetworkBackground extends StatefulWidget {
  const NetworkBackground({super.key});

  @override
  State<NetworkBackground> createState() => _NetworkBackgroundState();
}

class _NetworkBackgroundState extends State<NetworkBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 40),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Respect the visitor's "reduce motion" setting.
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.infinite,
          painter: _NetworkPainter(_controller, scheme.primary),
        ),
      ),
    );
  }
}

class _NetworkPainter extends CustomPainter {
  _NetworkPainter(this.animation, this.color) : super(repaint: animation);

  final Animation<double> animation;
  final Color color;

  static final List<List<double>> _nodes = () {
    final random = Random(7);
    return List.generate(
      46,
      (_) => [random.nextDouble(), random.nextDouble(), random.nextDouble()],
    );
  }();

  @override
  void paint(Canvas canvas, Size size) {
    final t = animation.value;
    final points = [
      for (final n in _nodes)
        Offset(
          n[0] * size.width + sin((t + n[2]) * 2 * pi) * 24,
          n[1] * size.height + cos((t + n[2]) * 2 * pi) * 24,
        ),
    ];
    final line = Paint()..strokeWidth = 1;
    final dot = Paint()..color = color.withValues(alpha: 0.35);
    final packet = Paint()..color = color.withValues(alpha: 0.8);

    for (var i = 0; i < points.length; i++) {
      canvas.drawCircle(points[i], 2.2, dot);
      for (var j = i + 1; j < points.length; j++) {
        final distance = (points[i] - points[j]).distance;
        if (distance > 170) continue;
        final strength = 1 - distance / 170;
        line.color = color.withValues(alpha: 0.18 * strength);
        canvas.drawLine(points[i], points[j], line);
        // Send a "packet" along a few of the links.
        if ((i * 31 + j) % 9 == 0) {
          final position = (t * 12 + _nodes[i][2]) % 1.0;
          canvas.drawCircle(
            Offset.lerp(points[i], points[j], position)!,
            2,
            packet,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(_NetworkPainter old) => old.color != color;
}
