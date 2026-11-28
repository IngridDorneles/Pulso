import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

/// Fundo animado da tela de login: formas geométricas que "respiram".
class BlobBackground extends StatefulWidget {
  const BlobBackground({super.key});

  @override
  State<BlobBackground> createState() => _BlobBackgroundState();
}

class _BlobBackgroundState extends State<BlobBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => CustomPaint(
          painter: _BlobPainter(_controller.value),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _BlobPainter extends CustomPainter {
  _BlobPainter(this.t);

  final double t; // 0..1

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final wave = math.sin(t * 2 * math.pi);

    final fillInk = Paint()..color = AppColors.ink;
    final stroke = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    // Pontilhado de fundo
    final dot = Paint()..color = AppColors.ink.withAlpha(28);
    for (double y = 18; y < h; y += 26) {
      for (double x = 18; x < w; x += 26) {
        canvas.drawCircle(Offset(x, y), 1.6, dot);
      }
    }

    // Sol magenta no canto superior direito
    final sun = Offset(w * 0.92 + wave * 8, h * 0.06);
    final sunR = w * 0.26;
    canvas.drawCircle(sun + const Offset(6, 6), sunR, fillInk);
    canvas.drawCircle(sun, sunR, Paint()..color = AppColors.magenta);
    canvas.drawCircle(sun, sunR, stroke);

    // Pílula laranja inclinada
    canvas.save();
    canvas.translate(w * 0.08, h * 0.16 + wave * 6);
    canvas.rotate(-0.55 + wave * 0.05);
    final pill = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: w * 0.5, height: w * 0.17),
      Radius.circular(w * 0.085),
    );
    canvas.drawRRect(pill.shift(const Offset(5, 5)), fillInk);
    canvas.drawRRect(pill, Paint()..color = AppColors.tangerine);
    canvas.drawRRect(pill, stroke);
    canvas.restore();

    // Anel ciano no canto inferior esquerdo
    final ring = Offset(w * 0.04, h * 0.95 - wave * 6);
    final ringR = w * 0.22;
    canvas.drawCircle(
      ring,
      ringR,
      Paint()
        ..color = AppColors.cyan
        ..style = PaintingStyle.stroke
        ..strokeWidth = 22,
    );
    canvas.drawCircle(ring, ringR + 11, stroke);
    canvas.drawCircle(ring, ringR - 11, stroke);

    // Estrela lima girando
    _star(canvas, Offset(w * 0.88, h * 0.88 + wave * 5), w * 0.08,
        t * 2 * math.pi, stroke);
  }

  void _star(Canvas canvas, Offset c, double r, double rotation, Paint stroke) {
    final path = Path();
    for (var i = 0; i < 4; i++) {
      final angle = rotation + i * math.pi / 2;
      final tip = c + Offset(math.cos(angle), math.sin(angle)) * r;
      final mid = angle + math.pi / 4;
      final ctrl = c + Offset(math.cos(mid), math.sin(mid)) * (r * 0.18);
      final next = angle + math.pi / 2;
      final nextTip = c + Offset(math.cos(next), math.sin(next)) * r;
      if (i == 0) path.moveTo(tip.dx, tip.dy);
      path.quadraticBezierTo(ctrl.dx, ctrl.dy, nextTip.dx, nextTip.dy);
    }
    path.close();
    canvas.drawPath(path, Paint()..color = AppColors.lime);
    canvas.drawPath(path, stroke);
  }

  @override
  bool shouldRepaint(covariant _BlobPainter oldDelegate) => oldDelegate.t != t;
}
