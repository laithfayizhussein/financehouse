import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

/// Grey placeholder block; wrap a group in [ShimmerLoading] to animate it.
class ShimmerEffect extends StatelessWidget {
  final double? width;
  final double height;
  final double radius;

  const ShimmerEffect({super.key, this.width, required this.height, this.radius = 10});

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(color: const Color(0xFFE8EDF0), borderRadius: BorderRadius.circular(radius)),
  );
}

class ShimmerLoading extends StatelessWidget {
  final Widget child;
  final bool onDark;

  const ShimmerLoading({super.key, required this.child, this.onDark = false});

  @override
  Widget build(BuildContext context) => Shimmer.fromColors(
    baseColor: onDark ? Colors.white24 : const Color(0xFFE8EDF0),
    highlightColor: onDark ? Colors.white54 : const Color(0xFFF4F7F9),
    child: child,
  );
}
