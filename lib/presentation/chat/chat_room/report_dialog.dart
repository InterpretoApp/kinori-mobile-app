import 'package:flutter/material.dart';
import 'package:flutter_kinori/core/constants/app_colors.dart';
import 'package:flutter_kinori/core/constants/string_constants.dart';
import 'package:flutter_kinori/presentation/utils/common_chip.dart';
import 'package:flutter_kinori/presentation/utils/custom_toast_and_loader_component.dart';
import 'package:flutter_kinori/presentation/utils/text_field_component.dart';
import 'package:flutter_kinori/presentation/utils/toast_view.dart';
import 'package:get/get.dart';
import '../../../domain/repositories/chat_repo.dart';

enum ReportType { user, message }

class ReportReason {
  final int id;
  final String reason;

  ReportReason({required this.id, required this.reason});

  factory ReportReason.fromJson(Map<String, dynamic> json) {
    return ReportReason(id: json['id'] ?? 0, reason: json['reason'] ?? '');
  }
}

class ReportDialogController extends GetxController {
  final ChatRepo chatRepo;
  final int userId;
  final int? messageId;
  final ReportType reportType;

  ReportDialogController({
    required this.chatRepo,
    required this.userId,
    required this.reportType,
    this.messageId,
  });

  RxList<ReportReason> reportReasons = <ReportReason>[].obs;
  RxBool isLoadingReasons = true.obs;
  Rx<int?> selectedReasonId = Rx<int?>(null);
  RxBool isOtherSelected = false.obs;
  final TextEditingController detailsController = TextEditingController();
  final FocusNode detailFocus = FocusNode();
  RxBool isSubmittingReport = false.obs;
  RxBool isSubmittingBlock = false.obs;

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
        reportReasons.value = data
            .map((json) => ReportReason.fromJson(json))
            .toList();
      } else {
        CustomToastMessage.showToast(response.message, ToastType.error);
      }
    } catch (e) {
      CustomToastMessage.showToast(
        StrConst.somethingWentWrong.tr,
        ToastType.error,
      );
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
      CustomToastMessage.showToast(
        StrConst.pleaseSelectReason.tr,
        ToastType.error,
      );
      return;
    }

    if (isOtherSelected.value && detailsController.text.trim().isEmpty) {
      CustomToastMessage.showToast(
        StrConst.pleaseProvideDetails.tr,
        ToastType.error,
      );
      return;
    }

    try {
      isSubmittingReport.value = true;

      late final response;

      if (reportType == ReportType.user) {
        response = await chatRepo.reportUser(
          reportedUserId: userId,
          reasonId: selectedReasonId.value!,
          details: isOtherSelected.value ? detailsController.text.trim() : null,
        );
      } else {
        response = await chatRepo.reportMessage(
          messageId: messageId!,
          reasonId: selectedReasonId.value!,
          details: isOtherSelected.value ? detailsController.text.trim() : null,
        );
      }

      if (response.isSuccess) {
        CustomToastMessage.showToast(
          StrConst.reportSubmitted.tr,
          ToastType.success,
        );
        Get.back(result: true);
      } else {
        CustomToastMessage.showToast(response.message, ToastType.error);
      }
    } catch (e) {
      CustomToastMessage.showToast(
        StrConst.somethingWentWrong.tr,
        ToastType.error,
      );
    } finally {
      isSubmittingReport.value = false;
    }
  }

  Future<void> blockUser() async {
    try {
      isSubmittingBlock.value = true;
      final response = await chatRepo.blockUnblockUser(
        userId: userId,
        action: 1,
      );

      if (response.isSuccess) {
        CustomToastMessage.showToast(
          StrConst.chatUserBlocked.tr,
          ToastType.success,
        );
        Get.back(result: {'blocked': true});
      } else {
        CustomToastMessage.showToast(response.message, ToastType.error);
      }
    } catch (e) {
      CustomToastMessage.showToast(
        StrConst.somethingWentWrong.tr,
        ToastType.error,
      );
    } finally {
      isSubmittingBlock.value = false;
    }
  }
}

class ReportBottomSheet extends StatelessWidget {
  final int userId;
  final int? messageId;
  final ChatRepo chatRepo;
  final ReportType reportType;

  const ReportBottomSheet({
    super.key,
    required this.userId,
    required this.chatRepo,
    required this.reportType,
    this.messageId,
  });

  static Future<dynamic> show({
    required int userId,
    required ChatRepo chatRepo,
    required ReportType reportType,
    int? messageId,
  }) {
    return Get.bottomSheet(
      ReportBottomSheet(
        userId: userId,
        chatRepo: chatRepo,
        reportType: reportType,
        messageId: messageId,
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(
      ReportDialogController(
        chatRepo: chatRepo,
        userId: userId,
        reportType: reportType,
        messageId: messageId,
      ),
      tag: 'report_${reportType.name}_${messageId ?? userId}',
    );

    final height = MediaQuery.of(context).size.height;

    return DraggableScrollableSheet(
      initialChildSize: 0.65,
      maxChildSize: 0.9,
      minChildSize: 0.5,
      expand: false,
      builder: (_, scrollController) {
        return Container(
          padding: EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: AppColors.dialogBgColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              // Drag handle
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: AppColors.greyColor.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),

              Text(
                reportType == ReportType.user
                    ? StrConst.chatReportUser.tr
                    : StrConst.chatReportMessage.tr,
                style: context.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 20),

              /// Content
              Expanded(
                child: Obx(() {
                  if (controller.isLoadingReasons.value) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  return ListView(
                    controller: scrollController,
                    children: [
                      Text(
                        StrConst.selectReportReason.tr,
                        style: context.textTheme.bodyMedium,
                      ).paddingOnly(left: 10),
                      const SizedBox(height: 12),

                      /// Radio List
                      ...controller.reportReasons.map((reason) {
                        return Obx(
                          () => RadioListTile<int>(
                            value: reason.id,
                            contentPadding: EdgeInsets.zero,
                            groupValue: controller.selectedReasonId.value,
                            activeColor: AppColors.primaryColor,
                            title: Text(
                              reason.reason,
                              style: context.textTheme.bodyMedium,
                            ),
                            onChanged: (value) {
                              if (value != null) {
                                controller.selectReason(value);
                              }
                            },
                            fillColor: WidgetStateProperty.resolveWith<Color>((
                              states,
                            ) {
                              if (states.contains(WidgetState.selected)) {
                                return AppColors.primaryColor; // Active color
                              }
                              return AppColors.svgIconColor; // Inactive light
                            }),
                          ),
                        );
                      }).toList(),

                      /// OTHER DETAILS FIELD
                      Obx(() {
                        if (!controller.isOtherSelected.value) {
                          return const SizedBox.shrink();
                        }

                        return TextFieldComponent(
                          controller.detailsController,
                          currentFocus: controller.detailFocus,
                          labelText: StrConst.provideDetails.tr,
                          hintText: StrConst.enterDetails.tr,
                          maxLines: 4,
                        );
                      }),
                    ],
                  );
                }),
              ),

              const SizedBox(height: 16),

              /// Buttons
              Obx(
                () => Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: controller.isSubmittingBlock.value
                            ? null
                            : controller.blockUser,
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: AppColors.primaryColor),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: controller.isSubmittingBlock.value
                            ? const SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(
                                StrConst.chatBlock.tr,
                                style: context.textTheme.titleMedium,
                              ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: controller.isSubmittingReport.value
                            ? null
                            : controller.submitReport,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),

                        child: controller.isSubmittingReport.value
                            ? const SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                StrConst.chatReport.tr,
                                style: context.textTheme.titleMedium?.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 10),
            ],
          ),
        );
      },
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
