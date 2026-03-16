import 'package:flutter/material.dart';
import 'package:flutter_kinori/core/theme/app_themes.dart';
import 'package:flutter_kinori/presentation/utils/main_scaffold.dart';
import 'package:flutter_kinori/presentation/utils/svg_icon_component.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:flutter_kinori/presentation/bottom_navigation/bottom_navigation_ctrl.dart';
import '../../core/constants/app_colors.dart';

class BottomNavigationScr extends StatelessWidget {
  BottomNavigationScr({super.key});

  final BottomNavigationCtrl c = Get.find<BottomNavigationCtrl>();

  @override
  Widget build(BuildContext context) {
    final bool isLightTheme = Theme.of(context).brightness == Brightness.light;

    final Color selectedColor = AppColors.primaryColor;

    final Color unselectedColor = isLightTheme
        ? AppColors.secondaryColor.withValues(alpha: 0.6)
        : AppColors.warmColor.withValues(alpha: 0.5);

    final Color borderColor = isLightTheme
        ? AppColors.primaryDark.withValues(alpha: 0.26)
        : AppColors.warmColor.withValues(alpha: 0.5);

    final Color backgroundTint = isLightTheme
        ? AppColors.primary1.withValues(alpha: 0.3)
        : AppColors.secondaryColor.withValues(alpha: 0.3);

    return MainScaffold(
      body: Obx(() => c.screens[c.bottomIndex.value]),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
          border: Border(
            top: BorderSide(
              color: borderColor,
              width: 1,
            ),
          ),
          color: backgroundTint,
        ),
        padding: const EdgeInsets.only(top: 15, bottom: 10),
        child: SafeArea(
          maintainBottomViewPadding: true,
          child: Obx(() => Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(c.icons.length, (index) {
              final bool isSelected = c.bottomIndex.value == index;
              final int unreadCount = c.getUnreadCount(index);

              return Expanded(
                child: InkWell(
                  onTap: () {
                    c.changeBottomIndex(index);
                  },
                  splashColor: Colors.transparent,
                  highlightColor: Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: 4.h),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Stack(
                          clipBehavior: Clip.none,
                          alignment: Alignment.center,
                          children: [
                            SvgIconComponent(
                              icon: c.icons[index],
                              color: isSelected ? selectedColor : unselectedColor,
                              width:  20.w,
                              height: 20.h,
                            ),
                            if (unreadCount > 0)
                              Positioned(
                                right: -8,
                                top: -8,
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: unreadCount > 9 ? 4 : 5,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryColor,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: backgroundTint,
                                      width: 1.5,
                                    ),
                                  ),
                                  constraints: BoxConstraints(
                                    minWidth: 16,
                                    minHeight: 16,
                                  ),
                                  child: Text(
                                    unreadCount > 99 ? '99+' : unreadCount.toString(),
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10.sp,
                                      fontWeight: FontWeight.bold,
                                      height: 1,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        4.h.verticalSpace,
                        Text(
                          c.titles[index],
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w400,
                            color: isSelected ? selectedColor : unselectedColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          )),
        ),
      ),
    );
  }
}