import 'package:flutter/material.dart';
import 'package:flutter_kinori/core/services/init_service.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_kinori/core/constants/app_colors.dart';
import 'package:flutter_kinori/core/constants/presentation_constants.dart';
import 'package:flutter_kinori/presentation/utils/svg_icon_component.dart';

/// Common button component for project
class ButtonComponent extends StatelessWidget {
  final String btnText;
  final Function()? onBtnPressed;
  final Color btnColor;
  final bool invertBtnColor;
  final bool minimizeSize;
  final String? prefixIcon;
  final String? postfixIcon;
  final Color btnTextColor;
  final Color iconClr;
  final List<BoxShadow>? boxShadow;
  final TextStyle? buttonTextStyle;
  final EdgeInsets padding;
  final double borderRadius;

  const ButtonComponent(
    this.btnText, {
    Key? key,
    this.onBtnPressed,
    this.btnColor = AppColors.primaryColor,
    this.invertBtnColor = false,
    this.minimizeSize = false,
    this.prefixIcon,
    this.postfixIcon,
    this.btnTextColor = AppColors.whiteColor,
    this.iconClr = AppColors.whiteColor,
    this.boxShadow,
    this.buttonTextStyle,
   this.padding = const EdgeInsets.symmetric(vertical: 0, horizontal: 0),
    this.borderRadius = 12,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final disabled = onBtnPressed == null;

    return InkWell(
      onTap: onBtnPressed,
      splashColor: AppColors.warmColor,
      borderRadius: BorderRadius.circular(borderRadius),
      child: Stack(
        children: [
          Container(
            height: 50.h,
            padding: padding,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(borderRadius),
              color: disabled
                  ? AppColors.greyColor
                  : invertBtnColor
                  ? btnColor.withValues(alpha: PresentationConstant.btnOpacity)
                  : btnColor,
              boxShadow: boxShadow,
            ),
            alignment: minimizeSize ? null : Alignment.center,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (prefixIcon != null)
                  SvgIconComponent(
                    icon: prefixIcon!,
                    height: 16.h,
                    width: 16.h,
                    color: iconClr,
                  ).paddingOnly(right: 8.w),
                Text(
                  btnText,
                  maxLines: 1,
                  textAlign: TextAlign.center,
                  style:
                      buttonTextStyle?.copyWith(
                        color: disabled
                            ? btnTextColor.withValues(alpha: 0.6)
                            : btnTextColor,
                      ) ??
                      TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                        color: disabled
                            ? btnTextColor.withValues(alpha: 0.6)
                            : btnTextColor,
                      ),
                ),
                if (postfixIcon != null)
                  SvgIconComponent(
                    icon: postfixIcon!,
                    height: 16.h,
                    width: 16.h,
                    color: iconClr,
                  ).paddingOnly(left: 8.w),
              ],
            ),
          ),

          /// Inner Shadow Overlay
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: InnerEdgeSpreadShadowPainter(
                  radius: borderRadius,
                  spread: 3,
                  color: AppColors.primaryDark.withValues(alpha: 0.2),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class InnerEdgeSpreadShadowPainter extends CustomPainter {
  final double radius;
  final double spread;
  final Color color;

  InnerEdgeSpreadShadowPainter({
    required this.radius,
    required this.spread,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final outerRect = Offset.zero & size;
    final outerRRect = RRect.fromRectAndRadius(
      outerRect,
      Radius.circular(radius),
    );

    // Inner cutout (keeps center clean)
    final innerRect = Rect.fromLTWH(
      spread,
      spread,
      size.width - spread * 2,
      size.height - spread * 2,
    );
    final innerRRect = RRect.fromRectAndRadius(
      innerRect,
      Radius.circular(radius - spread),
    );

    final path = Path()
      ..addRRect(outerRRect)
      ..addRRect(innerRRect)
      ..fillType = PathFillType.evenOdd;

    final paint = Paint()
      ..color = color
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, spread);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

class OutlineButtonComponent extends StatelessWidget {
  final String btnText;
  final Function()? onBtnPressed;
  final Color borderColor;
  final Color btnTextColor;
  final TextStyle? buttonTextStyle;
  final EdgeInsets padding;
  final double borderRadius;

  const OutlineButtonComponent({
    super.key,
    required this.btnText,
    this.onBtnPressed,
    this.borderColor = AppColors.primaryColor,
    this.btnTextColor = AppColors.secondaryColor,
    this.buttonTextStyle,
    this.padding = const EdgeInsets.symmetric(vertical: 0, horizontal: 0),
    this.borderRadius = 12,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onBtnPressed,
      child: Container(
        height: 50.h,
        padding: padding,
        decoration: BoxDecoration(
          border: Border.all(color: borderColor),
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        child: Center(
          child: Text(
            btnText,
            style: buttonTextStyle ??
                context.textTheme.displaySmall
          ),
        ),
      ),
    );
  }
}

/*class OutlineButtonComponent extends StatelessWidget {
  final String btnText;
  final Function()? onBtnPressed;
  final Color borderColor;
  final Color btnTextColor;
  final TextStyle? buttonTextStyle;
  final EdgeInsets padding;
  final double borderRadius;

  const OutlineButtonComponent({
    super.key,
    required this.btnText,
    this.onBtnPressed,
    this.borderColor = AppColors.primaryColor,
    this.btnTextColor = AppColors.secondaryColor,
    this.buttonTextStyle,
    this.padding = const EdgeInsets.symmetric(vertical: 15, horizontal: 30),
    this.borderRadius = 12,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        side: BorderSide(color: AppColors.primaryColor),
        padding: padding,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
      onPressed: onBtnPressed,
      child: Text(
        btnText,
        style:
            buttonTextStyle ??
            context.textTheme.headlineMedium?.copyWith(fontSize: 18),
      ),
    );
  }
}*/

class CommonBackButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Color? backgroundColor;
  final Color? iconColor;
  final double? size;

  const CommonBackButton({
    super.key,
    this.onPressed,
    this.backgroundColor,
    this.iconColor,
    this.size,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed ?? Get.back,
      child: Container(
        height: size ?? 30.h,
        width: size ?? 30.w,
        decoration: BoxDecoration(
          color: backgroundColor?? (app.isDarkMode()
              ? AppColors.warmColor.withValues(alpha: 0.1)
              : AppColors.primaryColor),
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Icon(
          Icons.arrow_back_ios_new,
          size: 15,
          color: iconColor?? (app.isDarkMode() ? AppColors.primaryColor : AppColors.warmColor),
        ),
      ),
    );
  }
}
