import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'ui.dart';

/// Loading screen: an original brass medallion (not the Aadhaar logo) whose rays unfold,
/// whose fingerprint-style arcs draw themselves, and whose surface catches a moving shine.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  );
  late final AnimationController _idle = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  )..repeat();

  @override
  void initState() {
    super.initState();
    _intro.forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _intro.value = 1;
      _idle.stop();
    }
  }

  @override
  void dispose() {
    _intro.dispose();
    _idle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.25),
            radius: 1.1,
            colors: [kLeatherTop, kLeatherBottom, Color(0xFF3A2210)],
            stops: [0.0, 0.6, 1.0],
          ),
        ),
        child: SafeArea(
          child: AnimatedBuilder(
            animation: Listenable.merge([_intro, _idle]),
            builder: (context, _) {
              final t = _intro.value;
              double seg(double a, double b, [Curve c = Curves.easeOutCubic]) =>
                  c.transform(((t - a) / (b - a)).clamp(0.0, 1.0).toDouble());
              final shine = t < 0.7
                  ? 0.0
                  : (t < 1.0
                        ? (t - 0.7) / 0.3
                        : (_idle.value < 0.45 ? _idle.value / 0.45 : 0.0));
              final title = seg(0.6, 1.0);
              return Column(
                children: [
                  const Spacer(flex: 3),
                  SizedBox(
                    width: 230,
                    height: 230,
                    child: CustomPaint(
                      painter: _MarkPainter(
                        pop: seg(0.0, 0.35, Curves.easeOutBack),
                        arcs: [
                          for (var i = 0; i < 5; i++)
                            seg(0.25 + 0.09 * i, 0.5 + 0.09 * i),
                        ],
                        rays: seg(0.3, 0.8),
                        spin: _idle.value,
                        shine: shine,
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Opacity(
                    opacity: title,
                    child: Transform.translate(
                      offset: Offset(0, (1 - title) * 12),
                      child: const Column(
                        children: [
                          Text(
                            'Aadhaar Mitra',
                            style: TextStyle(
                              color: Color(0xFFF6E7C8),
                              fontSize: 30,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'ஆதார் மித்ரா',
                            style: TextStyle(
                              color: Color(0xFFE6D2A8),
                              fontSize: 18,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Spacer(flex: 2),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var i = 0; i < 3; i++)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Opacity(
                            opacity:
                                0.25 +
                                0.75 *
                                    (0.5 +
                                        0.5 *
                                            math.sin(
                                              (_idle.value * 2 - i * 0.3) *
                                                  math.pi,
                                            )),
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: Color(0xFFD2AD74),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24),
                    child: Text(
                      'Unofficial guide app. Not affiliated with UIDAI.\nஅதிகாரப்பூர்வமற்ற வழிகாட்டி செயலி. UIDAI உடன் தொடர்பு இல்லை.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xB3F6E7C8),
                        fontSize: 11,
                        height: 1.4,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _MarkPainter extends CustomPainter {
  final double pop, rays, spin, shine;
  final List<double> arcs;
  const _MarkPainter({
    required this.pop,
    required this.arcs,
    required this.rays,
    required this.spin,
    required this.shine,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.scale(pop.clamp(0.0, 1.3).toDouble());
    canvas.translate(-c.dx, -c.dy);

    // sun rays (slow turn)
    final ray = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = r * 0.05
      ..color = const Color(0xFFD2AD74)
          .withAlpha((rays.clamp(0.0, 1.0) * 255).round());
    for (var i = 0; i < 16; i++) {
      final a = (i + spin) * 2 * math.pi / 16;
      final len = (i.isEven ? 0.20 : 0.12) * rays;
      canvas.drawLine(
        c + Offset(math.cos(a), math.sin(a)) * (r * 0.80),
        c + Offset(math.cos(a), math.sin(a)) * (r * (0.80 + len)),
        ray,
      );
    }

    // brass rim
    final rim = Rect.fromCircle(center: c, radius: r * 0.74);
    canvas.drawShadow(Path()..addOval(rim), Colors.black, 8, false);
    canvas.drawCircle(
      c,
      r * 0.74,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.3, -0.4),
          colors: [Color(0xFFF6E3A6), Color(0xFFD2AD74), Color(0xFF8E6A2A)],
          stops: [0.0, 0.55, 1.0],
        ).createShader(rim),
    );

    // leather dish
    final dish = Rect.fromCircle(center: c, radius: r * 0.62);
    canvas.drawCircle(
      c,
      r * 0.62,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [kLeatherBottom, kLeatherTop],
        ).createShader(dish),
    );
    canvas.drawCircle(
      c,
      r * 0.62,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.035
        ..color = const Color(0x66000000),
    );

    // fingerprint-style arcs that draw themselves
    for (var i = 0; i < arcs.length; i++) {
      final p = arcs[i];
      if (p <= 0) continue;
      final rad = r * (0.14 + 0.095 * i);
      final rect = Rect.fromCircle(center: c, radius: rad);
      final start = math.pi * (0.85 + 0.12 * i);
      final sweep = math.pi * 1.55 * p;
      canvas.drawArc(
        rect.shift(Offset(0, r * 0.014)),
        start,
        sweep,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = r * 0.05
          ..color = const Color(0x73000000),
      );
      canvas.drawArc(
        rect,
        start,
        sweep,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = r * 0.05
          ..color = const Color(0xFFF3DFA2),
      );
    }
    if (arcs.isNotEmpty && arcs.first > 0) {
      canvas.drawCircle(
        c,
        r * 0.045 * arcs.first,
        Paint()..color = const Color(0xFFF3DFA2),
      );
    }

    // moving shine across the medallion
    if (shine > 0 && shine < 1) {
      canvas.save();
      canvas.clipPath(Path()..addOval(rim));
      canvas.translate(c.dx + (shine * 2 - 1) * r * 1.6, c.dy);
      canvas.rotate(-0.5);
      final band = Rect.fromLTWH(-r * 0.18, -r * 1.6, r * 0.36, r * 3.2);
      canvas.drawRect(
        band,
        Paint()
          ..shader = const LinearGradient(
            colors: [Color(0x00FFFFFF), Color(0x59FFFFFF), Color(0x00FFFFFF)],
          ).createShader(band),
      );
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MarkPainter old) =>
      old.pop != pop ||
      old.rays != rays ||
      old.spin != spin ||
      old.shine != shine ||
      old.arcs != arcs;
}
