import 'package:flutter/material.dart';
import 'package:flutter_kinori/presentation/utils/button_component.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../core/constants/app_colors.dart';
import '../utils/svg_icon_component.dart';

class CommonPageAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String? actionIcon;
  final VoidCallback? onActionPressed;

  const CommonPageAppBar({
    super.key,
    required this.title,
    this.actionIcon,
    this.onActionPressed,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final isRTL = Directionality.of(context) == TextDirection.rtl;


    return AppBar(
      automaticallyImplyLeading: false,
      surfaceTintColor: Colors.transparent,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: context.textTheme.displayMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ).paddingOnly(top: 20.h),
          SizedBox(
            width: 31.w,
            child: Divider(color: AppColors.primaryColor, thickness: 1.5),
          ),
        ],
      ),
      centerTitle: false,
      actions: actionIcon == null
          ? []
          : [
        GestureDetector(
          onTap: onActionPressed,
          child: Container(
            margin: EdgeInsets.only(
              right: isRTL ? 0 : 20,
              left: isRTL ? 20 : 0,
            ),
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.light
                  ? AppColors.primaryColor
                  : AppColors.warmColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: SvgIconComponent(
              icon: actionIcon!,
              color: AppColors.svgIconForegroundColor,
              height: 18,
              width: 18,
            ),
          ),
        ),
      ],
    );
  }
}

class CommonScreenAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String? actionIcon;
  final VoidCallback? onActionPressed;

  const CommonScreenAppBar({
    super.key,
    required this.title,
    this.actionIcon,
    this.onActionPressed,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final isRTL = Directionality.of(context) == TextDirection.rtl;

    return AppBar(
      leading: CommonBackButton().paddingAll(13),
      surfaceTintColor: Colors.transparent,
      title: Text(
        title,
        style: context.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
      centerTitle: true,
      actions: actionIcon == null
          ? []
          : [
        GestureDetector(
          onTap: onActionPressed,
          child: Container(
            margin: EdgeInsets.only(
              right: isRTL ? 0 : 20,
              left: isRTL ? 20 : 0,
            ),
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.light
                  ? AppColors.primaryColor
                  : AppColors.warmColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: SvgIconComponent(
              icon: actionIcon!,
              color: AppColors.svgIconForegroundColor,
              height: 18,
              width: 18,
            ),
          ),
        ),
      ],
    );
  }
}