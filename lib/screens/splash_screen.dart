import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'song_list_screen.dart';
import 'package:google_fonts/google_fonts.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late AnimationController _butterflyCtrl;
  late AnimationController _fadeCtrl;
  late AnimationController _titleCtrl;
  late AnimationController _glowCtrl;

  late Animation<Offset> _butterflyPos;
  late Animation<double> _butterflyScale;
  late Animation<double> _titleFade;
  late Animation<double> _titleSlide;
  late Animation<double> _subtitleFade;
  late Animation<double> _glowAnim;
  late Animation<double> _screenFade;

  @override
  void initState() {
    super.initState();

    _butterflyCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 2800));
    _fadeCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _titleCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
    _glowCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500))
      ..repeat(reverse: true);

    _butterflyPos = TweenSequence<Offset>([
      TweenSequenceItem(tween: Tween(begin: const Offset(-0.8, 0.6), end: const Offset(0.2, -0.1))
          .chain(CurveTween(curve: Curves.easeInOut)), weight: 50),
      TweenSequenceItem(tween: Tween(begin: const Offset(0.2, -0.1), end: const Offset(0.0, 0.0))
          .chain(CurveTween(curve: Curves.easeOut)), weight: 50),
    ]).animate(_butterflyCtrl);

    _butterflyScale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.4, end: 1.1), weight: 70),
      TweenSequenceItem(tween: Tween(begin: 1.1, end: 1.0), weight: 30),
    ]).animate(CurvedAnimation(parent: _butterflyCtrl, curve: Curves.easeOut));

    _titleFade = Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(parent: _titleCtrl, curve: const Interval(0.0, 0.6, curve: Curves.easeOut)));
    _titleSlide = Tween<double>(begin: 30, end: 0).animate(
        CurvedAnimation(parent: _titleCtrl, curve: const Interval(0.0, 0.7, curve: Curves.easeOut)));
    _subtitleFade = Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(parent: _titleCtrl, curve: const Interval(0.4, 1.0, curve: Curves.easeOut)));
    _glowAnim = Tween<double>(begin: 0.3, end: 1.0).animate(_glowCtrl);
    _screenFade = Tween<double>(begin: 1, end: 0).animate(_fadeCtrl);

    _runSequence();
  }

  Future<void> _runSequence() async {
    await Future.delayed(const Duration(milliseconds: 300));
    _butterflyCtrl.forward();
    await Future.delayed(const Duration(milliseconds: 1800));
    _titleCtrl.forward();
    await Future.delayed(const Duration(milliseconds: 2000));
    _fadeCtrl.forward();
    await Future.delayed(const Duration(milliseconds: 800));
    if (mounted) {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => const SongListScreen(),
          transitionDuration: const Duration(milliseconds: 600),
          transitionsBuilder: (_, anim, __, child) => FadeTransition(opacity: anim, child: child),
        ),
      );
    }
  }

  @override
  void dispose() {
    _butterflyCtrl.dispose();
    _fadeCtrl.dispose();
    _titleCtrl.dispose();
    _glowCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return AnimatedBuilder(
      animation: _screenFade,
      builder: (_, child) => Opacity(opacity: _screenFade.value, child: child),
      child: Scaffold(
        backgroundColor: const Color(0xFF060612),
        body: Stack(children: [
          // Deep space background
          Container(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0, -0.2),
                radius: 1.4,
                colors: [Color(0xFF1A0A3E), Color(0xFF060612)],
              ),
            ),
          ),
          // Ambient particles
          ...List.generate(18, (i) => _buildParticle(i, size)),
          // Butterfly
          AnimatedBuilder(
            animation: _butterflyCtrl,
            builder: (_, __) {
              final pos = _butterflyPos.value;
              return Positioned(
                left: size.width * 0.5 + pos.dx * size.width * 0.4,
                top: size.height * 0.42 + pos.dy * size.height * 0.35,
                child: Transform.scale(
                  scale: _butterflyScale.value,
                  child: _ButterflyWidget(controller: _butterflyCtrl),
                ),
              );
            },
          ),
          // Title
          Center(
            child: AnimatedBuilder(
              animation: _titleCtrl,
              builder: (_, __) => Opacity(
                opacity: _titleFade.value,
                child: Transform.translate(
                  offset: Offset(0, _titleSlide.value),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(height: 260),
                      AnimatedBuilder(
                        animation: _glowCtrl,
                        builder: (_, child) => Container(
                          decoration: BoxDecoration(
                            boxShadow: [BoxShadow(
                              color: const Color(0xFFB57BFF).withOpacity(_glowAnim.value * 0.6),
                              blurRadius: 40, spreadRadius: 10,
                            )],
                          ),
                          child: child,
                        ),
                        child: ShaderMask(
                          shaderCallback: (bounds) => const LinearGradient(
                            colors: [Color(0xFFE8C5FF), Color(0xFFB57BFF), Color(0xFF7B4FD4)],
                          ).createShader(bounds),
                          child:  Text('SONARA',
                            style: GoogleFonts.unbounded(
                              fontSize: 32, fontWeight: FontWeight.w300,
                              color: Colors.white, letterSpacing: 8,
                              // fontStyle: FontStyle.italic
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Opacity(
                        opacity: _subtitleFade.value,
                        child: Text('music, just for you',
                          style: TextStyle(
                            fontSize: 13, letterSpacing: 5,
                            color: Colors.white.withOpacity(0.4),
                            fontWeight: FontWeight.w300,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _buildParticle(int i, Size size) {
    final rng = math.Random(i * 7);
    final x = rng.nextDouble() * size.width;
    final y = rng.nextDouble() * size.height;
    final s = rng.nextDouble() * 2.5 + 0.5;
    final opacity = rng.nextDouble() * 0.5 + 0.1;
    return Positioned(
      left: x, top: y,
      child: AnimatedBuilder(
        animation: _glowCtrl,
        builder: (_, __) => Opacity(
          opacity: opacity * (0.5 + 0.5 * _glowCtrl.value),
          child: Container(
            width: s, height: s,
            decoration: const BoxDecoration(
              shape: BoxShape.circle, color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

class _ButterflyWidget extends StatefulWidget {
  final AnimationController controller;
  const _ButterflyWidget({required this.controller});
  @override
  State<_ButterflyWidget> createState() => _ButterflyWidgetState();
}

class _ButterflyWidgetState extends State<_ButterflyWidget> with SingleTickerProviderStateMixin {
  late AnimationController _wingCtrl;
  late Animation<double> _wingAnim;

  @override
  void initState() {
    super.initState();
    _wingCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 220))
      ..repeat(reverse: true);
    _wingAnim = Tween<double>(begin: -0.6, end: 0.6).animate(
        CurvedAnimation(parent: _wingCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() { _wingCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _wingAnim,
      builder: (_, __) => SizedBox(
        width: 90, height: 90,
        child: CustomPaint(painter: _ButterflyPainter(_wingAnim.value)),
      ),
    );
  }
}

class _ButterflyPainter extends CustomPainter {
  final double wingAngle;
  _ButterflyPainter(this.wingAngle);

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    // Upper wings
    final upperPaint = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFFE8C5FF), Color(0xFF9B5DE5), Color(0xFF4A0080)],
        stops: [0, 0.5, 1],
      ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: 40))
      ..style = PaintingStyle.fill;

    // Lower wings  
    final lowerPaint = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFFFFB3E6), Color(0xFF7B2FBE), Color(0xFF2D0060)],
        stops: [0, 0.5, 1],
      ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: 35))
      ..style = PaintingStyle.fill;

    final glowPaint = Paint()
      ..color = const Color(0xFFB57BFF).withOpacity(0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

    final wf = wingAngle.abs();

    // Left upper wing
    canvas.save();
    canvas.translate(cx, cy);
    final leftUpperMatrix = Matrix4.identity()..setEntry(0, 2, -wf * 0.3);
    canvas.transform(leftUpperMatrix.storage);
    _drawUpperWing(canvas, upperPaint, glowPaint, false);
    canvas.restore();

    // Right upper wing
    canvas.save();
    canvas.translate(cx, cy);
    canvas.scale(-1, 1);
    final rightUpperMatrix = Matrix4.identity()..setEntry(0, 2, -wf * 0.3);
    canvas.transform(rightUpperMatrix.storage);
    _drawUpperWing(canvas, upperPaint, glowPaint, false);
    canvas.restore();

    // Left lower wing
    canvas.save();
    canvas.translate(cx, cy);
    _drawLowerWing(canvas, lowerPaint, wf);
    canvas.restore();

    // Right lower wing
    canvas.save();
    canvas.translate(cx, cy);
    canvas.scale(-1, 1);
    _drawLowerWing(canvas, lowerPaint, wf);
    canvas.restore();

    // Body
    final bodyPaint = Paint()
      ..color = const Color(0xFF2D0060)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, cy), width: 5, height: 28),
        const Radius.circular(3),
      ),
      bodyPaint,
    );

    // Antennae
    final antPaint = Paint()
      ..color = const Color(0xFF9B5DE5)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(cx, cy - 10), Offset(cx - 10, cy - 28), antPaint);
    canvas.drawLine(Offset(cx, cy - 10), Offset(cx + 10, cy - 28), antPaint);
    canvas.drawCircle(Offset(cx - 10, cy - 28), 2.5,
        Paint()..color = const Color(0xFFE8C5FF));
    canvas.drawCircle(Offset(cx + 10, cy - 28), 2.5,
        Paint()..color = const Color(0xFFE8C5FF));
  }

  void _drawUpperWing(Canvas canvas, Paint paint, Paint glowPaint, bool flip) {
    final path = Path()
      ..moveTo(0, 0)
      ..cubicTo(-8, -15, -32, -30, -38, -18)
      ..cubicTo(-44, -6, -28, 8, 0, 4)
      ..close();
    canvas.drawPath(path, glowPaint);
    canvas.drawPath(path, paint);
  }

  void _drawLowerWing(Canvas canvas, Paint paint, double wf) {
    final path = Path()
      ..moveTo(0, 2)
      ..cubicTo(-6, 10, -28, 22, -30, 14)
      ..cubicTo(-32, 6, -16, -2, 0, 2)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_ButterflyPainter old) => old.wingAngle != wingAngle;
}