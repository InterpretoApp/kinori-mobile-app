import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/string_constants.dart';
import 'button_component.dart';

class ClearChatDialog extends StatelessWidget {
  final VoidCallback onClear;
  ClearChatDialog({super.key, required this.onClear});

  static Future<void> show({required VoidCallback onClear,}) {
    return Get.dialog(ClearChatDialog(onClear: onClear,));
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.dialogBgColor,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          /// Icon (same placement/style as logout)
          Icon(
            Icons.delete_sweep,
            color: AppColors.primaryColor,
            size: 45,
          ),

          10.h.verticalSpace,

          /// Title
          Text(
            StrConst.chatClearHistoryTitle.tr,
            textAlign: TextAlign.center,
            style: context.textTheme.headlineMedium,
          ),

          5.h.verticalSpace,

          /// Subtitle
          Text(
            StrConst.chatClearHistoryMessage.tr,
            textAlign: TextAlign.center,
            style: context.textTheme.bodyMedium,
          ),

          20.h.verticalSpace,

          /// Buttons row (same layout as logout)
          Row(
            children: [
              Expanded(
                child: OutlineButtonComponent(
                  btnText: StrConst.cancel.tr,
                  onBtnPressed: () {
                    Get.back();
                  },
                ),
              ),

              6.w.horizontalSpace,

              Expanded(
                child: ButtonComponent(
                  StrConst.chatClear.tr,
                  onBtnPressed: () {
                    Get.back();
                    onClear();
                  },
                ),
              ),
            ],
          ),
        ],
      ).paddingAll(20),
    );
  }
}