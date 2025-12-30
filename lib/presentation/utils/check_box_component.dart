import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_kinori/core/constants/app_colors.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CheckBoxComponent extends StatelessWidget {
  final String title;
  final bool value;
  final ValueChanged<bool?> onChange;
  final TextStyle? textStyle;

  const CheckBoxComponent({
    Key? key,
    required this.title,
    required this.value,
    required this.onChange,
    this.textStyle,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChange(!value),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 20.h,
            height: 20.h,
            child: Checkbox(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4.r),
              ),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: const VisualDensity(
                horizontal: VisualDensity.minimumDensity,
                vertical: VisualDensity.minimumDensity,
              ),
              value: value,
              onChanged: onChange,
              activeColor: AppColors.successColor,
            ),
          ),
          10.h.verticalSpace,
          Expanded(
            child: Text(
              title,
              style: textStyle ??
                  context.textTheme.labelSmall?.copyWith(fontSize: 16.sp),
            ),
          ),
        ],
      ),
    );
  }
}
