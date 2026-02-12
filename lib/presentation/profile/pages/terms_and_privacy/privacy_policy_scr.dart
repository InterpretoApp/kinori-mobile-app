import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_kinori/core/constants/app_colors.dart';
import 'package:flutter_kinori/core/constants/string_constants.dart';
import 'package:flutter_kinori/presentation/utils/common_appbar.dart';
import 'package:flutter_kinori/presentation/utils/loader_view.dart';
import 'package:flutter_kinori/presentation/utils/main_scaffold.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'terms_and_policy_ctrl.dart';

class PrivacyPolicyScr extends StatelessWidget {
  PrivacyPolicyScr({super.key});

  final TermsAndPolicyCtrl c = Get.find<TermsAndPolicyCtrl>();

  @override
  Widget build(BuildContext context) {
    return MainScaffold(
      appBar: CommonScreenAppBar(title: StrConst.profilePrivacyPolicy.tr),
      body: Obx(() {
        if (c.isLoading.value) {
          return Center(child: LottieLoader(isPrimary: true));
        }

        if (c.document.value == null) {
          return Center(
            child: Text(
              StrConst.noContentAvailable.tr,
              style: context.textTheme.bodyMedium,
            ),
          );
        }
        return SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
          child: Container(
            padding: EdgeInsets.all(18.w),
            decoration: BoxDecoration(
              color: Get.isDarkMode
                  ? AppColors.warmColor.withOpacity(0.05)
                  : Colors.white,
              borderRadius: BorderRadius.circular(16.r),
              boxShadow: [
                if (!Get.isDarkMode)
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 12,
                    offset: Offset(0, 4),
                  ),
              ],
            ),
            child: Html(
              data: c.document.value!.content,
              style: _htmlStyles(context),
            ),
          ),
        );
      }),
    );
  }

  Map<String, Style> _htmlStyles(BuildContext context) {
    return {
      "body": Style(
        margin: Margins.zero,
        padding: HtmlPaddings.zero,
        fontSize: FontSize(14.sp),
        lineHeight: LineHeight(1.8),
        color: Get.isDarkMode ? AppColors.warmColor : AppColors.secondaryColor,
      ),
      "h1": Style(
        fontSize: FontSize(22.sp),
        fontWeight: FontWeight.bold,
        margin: Margins.only(bottom: 16),
      ),
      "h2": Style(
        fontSize: FontSize(18.sp),
        fontWeight: FontWeight.w600,
        margin: Margins.only(top: 18, bottom: 10),
      ),
      "h3": Style(
        fontSize: FontSize(16.sp),
        fontWeight: FontWeight.w600,
        margin: Margins.only(top: 14, bottom: 8),
      ),
      "p": Style(
        margin: Margins.only(bottom: 14),
        fontSize: FontSize(14.sp),
        lineHeight: LineHeight(1.8),
      ),
      "ul": Style(margin: Margins.only(left: 18, bottom: 14)),
      "ol": Style(margin: Margins.only(left: 18, bottom: 14)),
      "li": Style(margin: Margins.only(bottom: 8), lineHeight: LineHeight(1.6)),
      "a": Style(
        color: AppColors.primaryColor,
        textDecoration: TextDecoration.underline,
      ),
      "blockquote": Style(
        padding: HtmlPaddings.only(left: 14),
        margin: Margins.symmetric(vertical: 12),
        border: Border(
          left: BorderSide(
            color: AppColors.primaryColor.withOpacity(0.5),
            width: 3,
          ),
        ),
      ),
    };
  }
}
