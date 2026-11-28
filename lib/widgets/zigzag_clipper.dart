import 'package:flutter/widgets.dart';

/// Recorta a borda inferior em "dente de serra" — assinatura visual do app.
class ZigzagClipper extends CustomClipper<Path> {
  const ZigzagClipper({this.teeth = 14, this.depth = 14});

  final int teeth;
  final double depth;

  @override
  Path getClip(Size size) {
    final path = Path()..lineTo(0, size.height - depth);
    final step = size.width / teeth;
    for (var i = 0; i < teeth; i++) {
      final x = i * step;
      path.lineTo(x + step / 2, size.height);
      path.lineTo(x + step, size.height - depth);
    }
    path
      ..lineTo(size.width, 0)
      ..close();
    return path;
  }

  @override
  bool shouldReclip(covariant ZigzagClipper oldClipper) =>
      oldClipper.teeth != teeth || oldClipper.depth != depth;
}
