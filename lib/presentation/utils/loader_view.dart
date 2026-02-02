import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:flutter_kinori/core/constants/app_colors.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';


class LottieLoader extends StatelessWidget {
  final double? height, width;
  final bool isPrimary;

  const LottieLoader(
      {Key? key, required this.isPrimary, this.height, this.width})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Container(
        color: Colors.transparent,
        height: Get.height,
        width: Get.width,
        child: Center(
          child: Container(
            height:50.h,
            width: 50.h,
            /*decoration: BoxDecoration(
                color: isPrimary
                    ? context.theme.secondaryHeaderColor
                    : context.theme.primaryColor,
                borderRadius: BorderRadius.circular(8.r)),*/
            child: SpinKitCircle(
              color: isPrimary
                  ? context.theme.primaryColor
                  : AppColors.whiteColor,
            ),
          ),
        ),
      ),
    );
  }
}




class CustomLoaderComponent {
  static void showLoader({bool isPrimary = true}) {
    Get.dialog(
      LottieLoader(isPrimary: isPrimary),
      barrierDismissible: false,
    );
  }

  static void hideLoader() {
    if (Get.isDialogOpen == true) {
      Get.back();
    }
  }
}