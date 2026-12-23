import 'package:financehouse/application/style/app_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Coloured rounded square with the nickname's first letter.
class BeneficiaryAvatar extends StatelessWidget {
  final String name;

  /// Any stable value (the beneficiary id) so the colour never changes.
  final String colorSeed;
  final double size;
  final bool isLocked;

  const BeneficiaryAvatar({
    super.key,
    required this.name,
    required this.colorSeed,
    this.size = 44,
    this.isLocked = false,
  });

  static Color colorFor(BuildContext context, String seed) {
    final palette = context.colors.avatarColors;
    final sum = seed.codeUnits.fold<int>(0, (a, b) => a + b);
    return palette[sum % palette.length];
  }

  @override
  Widget build(BuildContext context) {
    final initial = name.trim().isEmpty ? '?' : name.trim().characters.first.toUpperCase();
    final side = size.r;
    return SizedBox.square(
      dimension: side,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colorFor(context, colorSeed),
              borderRadius: BorderRadius.circular(side * 0.32),
            ),
            child: Text(
              initial,
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: side * 0.32),
            ),
          ),
          if (isLocked)
            PositionedDirectional(
              bottom: -4,
              end: -4,
              child: Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: context.colors.error,
                  shape: BoxShape.circle,
                  border: Border.all(color: context.colors.background, width: 2),
                ),
                child: const Icon(Icons.lock_rounded, size: 10, color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }
}
