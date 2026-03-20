import 'package:flutter/material.dart';

/// Widget riutilizzabile per mostrare un'icona PNG dall'asset path.
///
/// Esempio:
///   AppIcon(AppIcons.calorie, size: 20)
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
    return Image.asset(
      path,
      width: size,
      height: size,
      color: color,
      colorBlendMode: color != null ? BlendMode.srcIn : null,
    );
  }
}
