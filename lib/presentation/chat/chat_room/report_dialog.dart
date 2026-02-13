import 'package:flutter/material.dart';
import 'package:flutter_kinori/core/constants/app_colors.dart';
import 'package:flutter_kinori/core/constants/string_constants.dart';
import 'package:flutter_kinori/presentation/utils/custom_toast_and_loader_component.dart';
import 'package:flutter_kinori/presentation/utils/toast_view.dart';
import 'package:get/get.dart';
import '../../../domain/repositories/chat_repo.dart';

class ReportReason {
  final int id;
  final String reason;

  ReportReason({required this.id, required this.reason});

  factory ReportReason.fromJson(Map<String, dynamic> json) {
    return ReportReason(
      id: json['id'] ?? 0,
      reason: json['reason'] ?? '',
    );
  }
}

class ReportDialogController extends GetxController {
  final ChatRepo chatRepo;
  final int userId;

  ReportDialogController({required this.chatRepo, required this.userId});

  RxList<ReportReason> reportReasons = <ReportReason>[].obs;
  RxBool isLoadingReasons = true.obs;
  Rx<int?> selectedReasonId = Rx<int?>(null);
  RxBool isOtherSelected = false.obs;
  final TextEditingController detailsController = TextEditingController();
  RxBool isSubmitting = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchReportReasons();
  }

  @override
  void onClose() {
    detailsController.dispose();
    super.onClose();
  }

  Future<void> fetchReportReasons() async {
    try {
      isLoadingReasons.value = true;
      final response = await chatRepo.getAllReportReasons();

      if (response.isSuccess && response.data != null) {
        final List<dynamic> data = response.data as List;
        reportReasons.value = data.map((json) => ReportReason.fromJson(json)).toList();
      } else {
        CustomToastMessage.showToast(response.message, ToastType.error);
      }
    } catch (e) {
      CustomToastMessage.showToast(StrConst.somethingWentWrong.tr, ToastType.error);
    } finally {
      isLoadingReasons.value = false;
    }
  }

  void selectReason(int reasonId) {
    selectedReasonId.value = reasonId;
    final selectedReason = reportReasons.firstWhere((r) => r.id == reasonId);
    isOtherSelected.value = selectedReason.reason.toLowerCase() == 'other';
    if (!isOtherSelected.value) {
      detailsController.clear();
    }
  }

  Future<void> submitReport() async {
    if (selectedReasonId.value == null) {
      CustomToastMessage.showToast(StrConst.pleaseSelectReason.tr, ToastType.error);
      return;
    }

    if (isOtherSelected.value && detailsController.text.trim().isEmpty) {
      CustomToastMessage.showToast(StrConst.pleaseProvideDetails.tr, ToastType.error);
      return;
    }

    try {
      isSubmitting.value = true;

      final response = await chatRepo.reportUser(
        reportedUserId: userId,
        reasonId: selectedReasonId.value!,
        details: isOtherSelected.value ? detailsController.text.trim() : null,
      );

      if (response.isSuccess) {
        CustomToastMessage.showToast(StrConst.reportSubmitted.tr, ToastType.success);
        Get.back(result: true);
      } else {
        CustomToastMessage.showToast(response.message, ToastType.error);
      }
    } catch (e) {
      CustomToastMessage.showToast(StrConst.somethingWentWrong.tr, ToastType.error);
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> blockUser() async {
    try {
      isSubmitting.value = true;
      final response = await chatRepo.blockUnblockUser(userId: userId, action: 1);

      if (response.isSuccess) {
        CustomToastMessage.showToast(StrConst.chatUserBlocked.tr, ToastType.success);
        Get.back(result: {'blocked': true});
      } else {
        CustomToastMessage.showToast(response.message, ToastType.error);
      }
    } catch (e) {
      CustomToastMessage.showToast(StrConst.somethingWentWrong.tr, ToastType.error);
    } finally {
      isSubmitting.value = false;
    }
  }
}

class ReportDialog extends StatelessWidget {
  final int userId;
  final ChatRepo chatRepo;

  const ReportDialog({
    super.key,
    required this.userId,
    required this.chatRepo,
  });

  static Future<dynamic> show({
    required int userId,
    required ChatRepo chatRepo,
  }) {
    return Get.dialog(
      ReportDialog(userId: userId, chatRepo: chatRepo),
      barrierDismissible: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(
      ReportDialogController(chatRepo: chatRepo, userId: userId),
      tag: 'report_$userId',
    );
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        constraints: BoxConstraints(maxHeight: height * 0.65),
        padding: EdgeInsets.all(width * 0.05),
        decoration: BoxDecoration(
          color: Get.isDarkMode ? AppColors.secondaryColor : AppColors.whiteColor,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Align(
              alignment: Alignment.topRight,
              child: GestureDetector(
                onTap: () => Get.back(),
                child: Container(
                  padding: EdgeInsets.all(4),
                  child: Icon(
                    Icons.close,
                    color: Get.isDarkMode
                        ? AppColors.greyColor.withValues(alpha: 0.6)
                        : AppColors.greyColor,
                    size: 20,
                  ),
                ),
              ),
            ),
            Container(
              padding: EdgeInsets.all(width * 0.04),
              decoration: BoxDecoration(
                color: AppColors.primaryColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.report_outlined,
                color: AppColors.primaryColor,
                size: 32,
              ),
            ),
            SizedBox(height: height * 0.02),
            Text(
              StrConst.chatReportUser.tr,
              style: context.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: Get.isDarkMode ? AppColors.warmColor : AppColors.secondaryColor,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: height * 0.015),
            Obx(() {
              if (controller.isLoadingReasons.value) {
                return Padding(
                  padding: EdgeInsets.all(height * 0.04),
                  child: CircularProgressIndicator(color: AppColors.primaryColor),
                );
              }

              return Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        StrConst.selectReportReason.tr,
                        style: context.textTheme.bodyMedium?.copyWith(
                          color: Get.isDarkMode
                              ? AppColors.warmColor.withValues(alpha: 0.7)
                              : AppColors.greyColor,
                          fontSize: height * 0.015,
                        ),
                      ),
                      SizedBox(height: height * 0.012),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: controller.reportReasons.map((reason) {
                          return Obx(() => _ReasonChip(
                            label: reason.reason,
                            isSelected: controller.selectedReasonId.value == reason.id,
                            onTap: () => controller.selectReason(reason.id),
                          ));
                        }).toList(),
                      ),
                      Obx(() {
                        if (controller.isOtherSelected.value) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(height: height * 0.015),
                              Text(
                                StrConst.provideDetails.tr,
                                style: context.textTheme.bodyMedium?.copyWith(
                                  color: Get.isDarkMode
                                      ? AppColors.warmColor.withValues(alpha: 0.7)
                                      : AppColors.greyColor,
                                  fontSize: height * 0.015,
                                ),
                              ),
                              SizedBox(height: height * 0.008),
                              Container(
                                decoration: BoxDecoration(
                                  color: Get.isDarkMode
                                      ? AppColors.warmColor.withValues(alpha: 0.05)
                                      : AppColors.greyColor.withValues(alpha: 0.05),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Get.isDarkMode
                                        ? AppColors.warmColor.withValues(alpha: 0.2)
                                        : AppColors.greyColor.withValues(alpha: 0.2),
                                  ),
                                ),
                                child: TextField(
                                  controller: controller.detailsController,
                                  maxLines: 3,
                                  style: context.textTheme.bodyMedium?.copyWith(
                                    color: Get.isDarkMode
                                        ? AppColors.warmColor
                                        : AppColors.secondaryColor,
                                    fontSize: height * 0.016,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: StrConst.enterDetails.tr,
                                    hintStyle: context.textTheme.bodyMedium?.copyWith(
                                      color: Get.isDarkMode
                                          ? AppColors.warmColor.withValues(alpha: 0.5)
                                          : AppColors.greyColor.withValues(alpha: 0.6),
                                      fontSize: height * 0.015,
                                    ),
                                    border: InputBorder.none,
                                    contentPadding: EdgeInsets.all(width * 0.03),
                                  ),
                                ),
                              ),
                            ],
                          );
                        }
                        return SizedBox.shrink();
                      }),
                    ],
                  ),
                ),
              );
            }),
            SizedBox(height: height * 0.025),
            Obx(() => Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: controller.isSubmitting.value
                        ? null
                        : () => controller.blockUser(),
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: height * 0.015),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: Get.isDarkMode
                              ? AppColors.warmColor.withValues(alpha: 0.3)
                              : AppColors.greyColor.withValues(alpha: 0.3),
                        ),
                      ),
                    ),
                    child: controller.isSubmitting.value
                        ? SizedBox(
                      height: 16,
                      width: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppColors.primaryColor,
                        ),
                      ),
                    )
                        : Text(
                      StrConst.chatBlock.tr,
                      style: context.textTheme.titleSmall?.copyWith(
                        color: Get.isDarkMode ? AppColors.warmColor : AppColors.greyColor,
                        fontWeight: FontWeight.w600,
                        fontSize: height * 0.016,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: width * 0.03),
                Expanded(
                  child: ElevatedButton(
                    onPressed: controller.isSubmitting.value
                        ? null
                        : () => controller.submitReport(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryColor,
                      foregroundColor: AppColors.whiteColor,
                      padding: EdgeInsets.symmetric(vertical: height * 0.015),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: controller.isSubmitting.value
                        ? SizedBox(
                      height: 16,
                      width: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppColors.whiteColor,
                        ),
                      ),
                    )
                        : Text(
                      StrConst.chatReport.tr,
                      style: context.textTheme.titleSmall?.copyWith(
                        color: AppColors.whiteColor,
                        fontWeight: FontWeight.w600,
                        fontSize: height * 0.016,
                      ),
                    ),
                  ),
                ),
              ],
            )),
          ],
        ),
      ),
    );
  }
}

class _ReasonChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _ReasonChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primaryColor.withValues(alpha: 0.15)
              : Get.isDarkMode
              ? AppColors.warmColor.withValues(alpha: 0.05)
              : AppColors.greyColor.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? AppColors.primaryColor
                : Get.isDarkMode
                ? AppColors.warmColor.withValues(alpha: 0.2)
                : AppColors.greyColor.withValues(alpha: 0.2),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Text(
          label,
          style: context.textTheme.bodySmall?.copyWith(
            color: isSelected
                ? AppColors.primaryColor
                : Get.isDarkMode
                ? AppColors.warmColor
                : AppColors.secondaryColor,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            fontSize: height * 0.014,
          ),
        ),
      ),
    );
  }
}