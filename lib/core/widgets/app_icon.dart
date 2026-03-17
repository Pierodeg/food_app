import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Widget riutilizzabile per mostrare un'icona SVG dall'asset path.
///
/// Esempio:
///   AppIcon(AppIcons.calorie, size: 20, color: AppColors.caloriesColor)
class AppIcon extends StatelessWidget {
  final String path;
  final double size;
  final Color? color;

  const AppIcon(
    this.path, {
    super.key,
    this.size = 24,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      path,
      width: size,
      height: size,
      colorFilter:
          color != null
              ? ColorFilter.mode(color!, BlendMode.srcIn)
              : null,
    );
  }
}
