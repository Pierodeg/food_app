import 'package:flutter/material.dart';

/// Widget riutilizzabile per mostrare un'icona PNG dall'asset path.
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
    final image = Image.asset(
      path,
      width: size,
      height: size,
      fit: BoxFit.contain,
    );

    if (color != null) {
      return ColorFiltered(
        colorFilter: ColorFilter.mode(color!, BlendMode.srcIn),
        child: image,
      );
    }
    return image;
  }
}
