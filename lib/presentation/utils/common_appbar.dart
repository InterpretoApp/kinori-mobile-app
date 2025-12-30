import 'package:flutter/material.dart';
import 'package:flutter_kinori/presentation/utils/button_component.dart';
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
    return AppBar(
      automaticallyImplyLeading: false,

      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: context.textTheme.displayMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(
            width: 31,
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
                  margin: const EdgeInsets.only(right: 20),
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
    return AppBar(
      leading: CommonBackButton(),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: context.textTheme.displayMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(
            width: 31,
            child: Divider(color: AppColors.primaryColor, thickness: 1.5),
          ),
        ],
      ),

      centerTitle: true,

      actions: actionIcon == null
          ? []
          : [
        GestureDetector(
          onTap: onActionPressed,
          child: Container(
            margin: const EdgeInsets.only(right: 20),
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
