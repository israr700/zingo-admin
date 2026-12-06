import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../kit/kit.dart';
import 'auth.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(vsync: this, duration: const Duration(milliseconds: 3400))..forward();

  @override
  void initState() {
    super.initState();
    c.addStatusListener((s) {
      if (s == AnimationStatus.completed && mounted) goReplace(context, const AdminLogin());
    });
  }

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  double iv(double a, double b, [Curve cu = Curves.easeOutCubic]) => cu.transform(((c.value - a) / (b - a)).clamp(0.0, 1.0).toDouble());

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
      backgroundColor: Z.ink,
      body: AnimatedBuilder(
        animation: c,
        builder: (_, __) {
          final logo = iv(0, .3, Curves.easeOutBack);
          final txt = iv(.2, .45);
          final bars = iv(.35, .8, Curves.easeOutBack);
          final orbit = iv(0, 1, Curves.linear);
          return Stack(children: [
            // grid
            Positioned.fill(child: CustomPaint(painter: _Grid(iv(0, .6)))),
            Align(
              alignment: const Alignment(0, -.32),
              child: SizedBox(
                width: 260,
                height: 260,
                child: Stack(alignment: Alignment.center, children: [
                  for (var k = 0; k < 4; k++)
                    Transform.translate(
                      offset: Offset(math.cos(orbit * 2 * math.pi + k * math.pi / 2) * 118 * logo, math.sin(orbit * 2 * math.pi + k * math.pi / 2) * 118 * logo),
                      child: Opacity(
                        opacity: logo.clamp(0.0, 1.0).toDouble(),
                        child: Container(
                          width: 50,
                          height: 50,
                          padding: const EdgeInsets.all(7),
                          decoration: BoxDecoration(color: Colors.white.withValues(alpha: .08), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white12)),
                          child: Image.asset([Img.adChart, Img.adHelmet, Img.adStore, Img.adUsers][k]),
                        ),
                      ),
                    ),
                  Transform.scale(scale: logo, child: Image.asset(Img.iconAdmin, width: 130)),
                ]),
              ),
            ),
            Align(
              alignment: const Alignment(0, .28),
              child: Opacity(
                opacity: txt,
                child: Transform.translate(
                  offset: Offset(0, 24 * (1 - txt)),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text.rich(TextSpan(text: 'Zingo ', style: Z.h(38, color: Colors.white, w: FontWeight.w900), children: [TextSpan(text: 'Admin', style: Z.h(38, color: Z.lime, w: FontWeight.w900))])),
                    const SizedBox(height: 6),
                    Text('Operations console', style: Z.t(15, color: Colors.white60, w: FontWeight.w700)),
                  ]),
                ),
              ),
            ),
            Align(
              alignment: const Alignment(0, .62),
              child: SizedBox(
                height: 60,
                child: Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end, children: [
                  for (var i = 0; i < 7; i++)
                    Container(
                      width: 12,
                      height: (14.0 + [20, 34, 26, 46, 38, 52, 30][i]) * bars.clamp(0.0, 1.2).toDouble(),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(color: i == 5 ? Z.lime : Colors.white24, borderRadius: BorderRadius.circular(6)),
                    ),
                ]),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 34,
              child: Text.rich(TextSpan(text: 'Developed by ', style: Z.t(12.5, color: Colors.white54), children: [TextSpan(text: 'Israr', style: Z.h(12.5, color: Colors.white))]), textAlign: TextAlign.center),
            ),
          ]);
        },
      ),
    ),
    );
  }
}

class _Grid extends CustomPainter {
  final double t;
  _Grid(this.t);
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = Colors.white.withValues(alpha: .04 * t)
      ..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 32) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height * t), p);
    }
    for (double y = 0; y < size.height * t; y += 32) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
    }
  }

  @override
  bool shouldRepaint(covariant _Grid o) => o.t != t;
}
