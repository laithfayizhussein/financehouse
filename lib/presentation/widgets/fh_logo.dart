import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Finance House arch mark.
class FhLogo extends StatelessWidget {
  final double height;
  final Color color;

  const FhLogo({super.key, this.height = 36, this.color = Colors.white});

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    'assets/svg/fh_mark.svg',
    height: height,
    colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
    semanticsLabel: 'Finance House',
  );
}
