import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_kinori/core/constants/app_colors.dart';
import 'package:flutter_kinori/core/constants/string_constants.dart';
import 'package:flutter_kinori/presentation/utils/button_component.dart';
import 'package:flutter_kinori/presentation/utils/loader_view.dart';
import 'package:flutter_kinori/presentation/utils/main_scaffold.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'terms_and_policy_ctrl.dart';

class TermsOfServicesScr extends StatelessWidget {
  TermsOfServicesScr({super.key});

  final TermsAndPolicyCtrl c = Get.find<TermsAndPolicyCtrl>();

  @override
  Widget build(BuildContext context) {
    return MainScaffold(
      body: SafeArea(
        child: Column(
          children: [
            Row(
              children: [
                CommonBackButton(
                  onPressed: () => Get.back(),
                ),
                Expanded(
                  child: Obx(() {
                    return Text(
                      c.document.value?.title ?? StrConst.loading.tr,
                      style: context.textTheme.headlineMedium?.copyWith(
                        fontSize: 18,
                      ),
                      overflow: TextOverflow.ellipsis,
                    );
                  }),
                ),
              ],
            ).paddingSymmetric(horizontal: 20.w, vertical: 20.h),
            Expanded(
              child: Obx(() => _buildBody(context)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (c.isLoading.value) {
      return Center(child: LottieLoader(isPrimary: true));
    }

    if (c.document.value == null) {
      return Center(
        child: Text(
          StrConst.noContentAvailable.tr,
          style: Get.context!.textTheme.bodyMedium,
        ),
      );
    }

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
      child: Html(
        data: c.document.value!.content,
        style: {
          "body": Style(
            margin: Margins.zero,
            padding: HtmlPaddings.zero,
            color: Get.isDarkMode ? AppColors.warmColor : AppColors.secondaryColor,
            fontSize: FontSize(14.sp),
            lineHeight: LineHeight(1.6),
          ),
          "h1": Style(
            fontSize: FontSize(24.sp),
            fontWeight: FontWeight.bold,
            margin: Margins.only(top: 16, bottom: 12),
            color: Get.isDarkMode ? AppColors.warmColor : AppColors.secondaryColor,
          ),
          "h2": Style(
            fontSize: FontSize(20.sp),
            fontWeight: FontWeight.bold,
            margin: Margins.only(top: 14, bottom: 10),
            color: Get.isDarkMode ? AppColors.warmColor : AppColors.secondaryColor,
          ),
          "h3": Style(
            fontSize: FontSize(18.sp),
            fontWeight: FontWeight.w600,
            margin: Margins.only(top: 12, bottom: 8),
            color: Get.isDarkMode ? AppColors.warmColor : AppColors.secondaryColor,
          ),
          "p": Style(
            fontSize: FontSize(14.sp),
            margin: Margins.only(bottom: 12),
            color: Get.isDarkMode ? AppColors.warmColor : AppColors.secondaryColor,
          ),
          "ul": Style(
            margin: Margins.only(bottom: 12, left: 16),
          ),
          "ol": Style(
            margin: Margins.only(bottom: 12, left: 16),
          ),
          "li": Style(
            fontSize: FontSize(14.sp),
            margin: Margins.only(bottom: 6),
            color: Get.isDarkMode ? AppColors.warmColor : AppColors.secondaryColor,
          ),
          "a": Style(
            color: AppColors.primaryColor,
            textDecoration: TextDecoration.underline,
          ),
          "strong": Style(
            fontWeight: FontWeight.bold,
          ),
          "b": Style(
            fontWeight: FontWeight.bold,
          ),
        },
      ),
    );
  }
}