import 'package:financehouse/presentation/widgets/shimmer_effect.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Design 1.2: placeholders under the header while data loads.
class HomeShimmer extends StatelessWidget {
  const HomeShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerLoading(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          20.verticalSpace,
          const ShimmerEffect(width: 120, height: 14),
          12.verticalSpace,
          Row(
            children: [
              for (var i = 0; i < 4; i++) ...[ShimmerEffect(width: 56.r, height: 56.r, radius: 18), 18.horizontalSpace],
            ],
          ),
          18.verticalSpace,
          const ShimmerEffect(height: 62, radius: 14),
          12.verticalSpace,
          const ShimmerEffect(height: 62, radius: 14),
        ],
      ),
    );
  }
}
