import 'package:financehouse/application/style/app_color.dart';
import 'package:flutter/material.dart';

/// Usage bar: gradient fill, red when the limit is reached.
class AppProgressBar extends StatelessWidget {
  final double value;
  final bool isDanger;
  final double height;

  /// Flat primary fill, for the thin bars in lists.
  final bool isMini;

  const AppProgressBar({super.key, required this.value, this.isDanger = false, this.height = 8, this.isMini = false});

  const AppProgressBar.mini({super.key, required this.value, this.isDanger = false}) : height = 5, isMini = true;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final radius = BorderRadius.circular(height);
    return Semantics(
      value: '${(value * 100).round()}%',
      child: Container(
        height: height,
        decoration: BoxDecoration(color: c.track, borderRadius: radius),
        alignment: AlignmentDirectional.centerStart,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: value.clamp(0, 1)),
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeOutCubic,
          builder: (context, v, _) => FractionallySizedBox(
            widthFactor: v,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: radius,
                color: isDanger ? c.error : (isMini ? c.primary : null),
                gradient: isDanger || isMini ? null : AppTheme.gradient,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
