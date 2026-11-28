import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

/// Caixa neo-brutalista: contorno grosso + sombra dura deslocada.
class BrutalBox extends StatelessWidget {
  const BrutalBox({
    super.key,
    required this.child,
    this.color = AppColors.white,
    this.shadowColor = AppColors.ink,
    this.radius = 22,
    this.padding = const EdgeInsets.all(20),
    this.offset = const Offset(6, 6),
    this.borderWidth = 2.5,
  });

  final Widget child;
  final Color color;
  final Color shadowColor;
  final double radius;
  final EdgeInsetsGeometry padding;
  final Offset offset;
  final double borderWidth;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: AppColors.ink, width: borderWidth),
        boxShadow: [
          BoxShadow(color: shadowColor, offset: offset, blurRadius: 0),
        ],
      ),
      child: child,
    );
  }
}
