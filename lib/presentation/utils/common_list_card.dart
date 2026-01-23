import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/constants/app_colors.dart';

class CommonListCard extends StatelessWidget {
  final Widget child;
  final double horizontalPadding;
  final double verticalPadding;

  const CommonListCard({
    super.key,
    required this.child,
    this.horizontalPadding = 15,
    this.verticalPadding = 10,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 15.h),
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: verticalPadding),
      decoration: BoxDecoration(
        color: AppColors.listCardColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: child,
    );
  }
}
