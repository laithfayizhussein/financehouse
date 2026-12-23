import 'package:financehouse/application/style/app_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

enum AppButtonVariant { primary, ghost, danger }

/// 52-high button from the design: gradient (primary), outlined (ghost) or
/// red (danger). Grey and inert when disabled or loading.
class AppButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;
  final bool isLoading;

  const AppButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.isLoading = false,
  });

  const AppButton.ghost({super.key, required this.text, required this.onPressed, this.icon})
    : variant = AppButtonVariant.ghost,
      isLoading = false;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final enabled = onPressed != null && !isLoading;
    final radius = BorderRadius.circular(14.r);
    final isGhost = variant == AppButtonVariant.ghost;
    final isPrimary = variant == AppButtonVariant.primary;
    final foreground = isGhost ? (enabled ? c.navy : c.placeholder) : Colors.white;

    final style =
        FilledButton.styleFrom(
          // Primary paints its gradient in [backgroundBuilder]; the Material stays clear.
          backgroundColor: switch (variant) {
            AppButtonVariant.primary => Colors.transparent,
            AppButtonVariant.ghost => c.card,
            AppButtonVariant.danger => c.error,
          },
          disabledBackgroundColor: isGhost ? c.card : c.disabled,
          foregroundColor: isGhost ? c.navy : Colors.white,
          disabledForegroundColor: isGhost ? c.placeholder : Colors.white,
          shape: RoundedRectangleBorder(borderRadius: radius),
          side: isGhost ? BorderSide(color: c.line, width: 1.5) : null,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          textStyle: TextStyle(fontWeight: FontWeight.w700, fontSize: 15.sp),
        ).copyWith(
          // Ink (not DecoratedBox) so the splash is drawn above the gradient.
          backgroundBuilder: isPrimary
              ? (context, states, child) => Ink(
                  decoration: BoxDecoration(
                    borderRadius: radius,
                    gradient: states.contains(WidgetState.disabled) ? null : AppTheme.gradient,
                  ),
                  child: child,
                )
              : null,
        );

    return SizedBox(
      height: 52,
      width: double.infinity,
      child: FilledButton(
        onPressed: enabled ? onPressed : null,
        style: style,
        child: isLoading
            ? SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.4, color: foreground))
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[Icon(icon, size: 18), 8.horizontalSpace],
                  Flexible(child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis)),
                ],
              ),
      ),
    );
  }
}
