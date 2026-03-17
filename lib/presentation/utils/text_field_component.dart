import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:flutter_kinori/core/constants/app_colors.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

/// Common Textfield for all project components
class TextFieldComponent extends StatefulWidget {
  final TextEditingController controller;
  final String? hintText;
  final String? labelText;
  final bool isPassword;
  final bool isRequired;
  final String? Function(String?)? validator;
  final Function(String newValue)? onChanged;
  final TextInputType keyboardType;
  final int? maxLength;
  final dynamic suffixIcon;
  final Function()? onSuffixPressed;
  final Widget? prefixWidget;
  final Color fillColor;
  final bool enlargePrfixWidget;
  final Color labelColor;
  final bool readOnly;
  final bool enabled;
  final int? maxLines;
  final VoidCallback? onTap;
  final FocusNode currentFocus;
  final FocusNode? nextFocus;
  final EdgeInsetsGeometry? padding;
  final bool isLabel;
  final TextStyle? hintTextStyle;
  final TextStyle? textStyle;
  final List<TextInputFormatter>? formatter;
  final TextAlign textAlign;
  final Color focusBorderColor;
  final double borderRadius;
  final void Function()? passOnTap;

  const TextFieldComponent(
    this.controller, {
    Key? key,
    this.hintText,
    this.labelText,
    this.isPassword = false,
    this.isRequired = false,
    this.validator,
    this.onChanged,
    this.keyboardType = TextInputType.text,
    this.maxLength = 45,
    this.suffixIcon,
    this.onSuffixPressed,
    this.prefixWidget,
    this.onTap,
    this.fillColor = AppColors.transparentColor,
    this.enlargePrfixWidget = false,
    this.labelColor = AppColors.secondaryColor,
    this.readOnly = false,
    this.enabled = true,
    this.maxLines,
    required this.currentFocus,
    this.nextFocus,
    this.padding,
    this.isLabel = true,
    this.hintTextStyle,
    this.textStyle,
    this.formatter,
    this.textAlign = TextAlign.start,
    this.focusBorderColor = AppColors.secondaryColor,
    this.borderRadius = 12.0,
    this.passOnTap,
  }) : super(key: key);

  @override
  State<TextFieldComponent> createState() => _TextFieldComponentState();
}

class _TextFieldComponentState extends State<TextFieldComponent> {
  bool hidePassword = true;

  @override
  Widget build(BuildContext context) {
    return widget.isLabel
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _showLabelText(context),
              8.h.verticalSpace,
              Center(child: _textField(context)),
            ],
          )
        : _textField(context);
  }

  Widget _textField(BuildContext context) {
    return TextFormField(
      maxLines: widget.maxLines ?? 1,
      controller: widget.controller,
      readOnly: widget.readOnly,
      focusNode: widget.currentFocus,
      cursorColor: AppColors.secondaryColor,
      enabled: widget.enabled,
      obscureText: widget.isPassword ? hidePassword : false,
      maxLength: widget.maxLength,
      textInputAction: widget.keyboardType == TextInputType.multiline
          ? TextInputAction.newline
          : widget.nextFocus != null
          ? TextInputAction.next
          : TextInputAction.done,
      onTap: widget.onTap,
      onChanged: widget.onChanged,
      onEditingComplete: () {
        widget.currentFocus.unfocus();
        if (widget.nextFocus != null) {
          widget.nextFocus?.requestFocus();
        }
      },
      style:
          widget.textStyle ??
          context.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w400),
      validator: widget.validator,
      keyboardType: widget.keyboardType,
      inputFormatters: widget.formatter,
      textAlign: widget.textAlign,
      decoration: InputDecoration(
        errorStyle: context.textTheme.labelMedium?.copyWith(
          color: AppColors.dangerColor,
          fontWeight: FontWeight.w400,
        ),
        counterText: '',
        filled: true,
        errorMaxLines: 3,
        fillColor: widget.fillColor,
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: AppColors.borderColor, width: 0.5),
          borderRadius: BorderRadius.circular(widget.borderRadius),
        ),
        disabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: AppColors.borderColor, width: 0.5),
          borderRadius: BorderRadius.circular(widget.borderRadius),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: AppColors.primaryColor, width: 0.5),
          borderRadius: BorderRadius.circular(widget.borderRadius),
        ),
        errorBorder: OutlineInputBorder(
          borderSide: const BorderSide(
            color: AppColors.dangerColor,
            width: 0.5,
          ),
          borderRadius: BorderRadius.circular(widget.borderRadius),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderSide: const BorderSide(
            color: AppColors.dangerColor,
            width: 0.5,
          ),
          borderRadius: BorderRadius.circular(widget.borderRadius),
        ),
        contentPadding:
            widget.padding ??
            EdgeInsetsDirectional.only(
              start: 15,
              top: 15,
              bottom: 15,
              end: widget.suffixIcon != null ? 0 : 15,
            ),
        border: InputBorder.none,
        hintText: widget.hintText ?? '',
        hintStyle:
            widget.hintTextStyle ??
            context.textTheme.labelMedium?.copyWith(
              color: AppColors.hintColor,
              fontWeight: FontWeight.w400,
            ),
        prefixIcon: widget.prefixWidget != null
            ? SizedBox(
                width: widget.enlargePrfixWidget ? 102 : null,
                child: widget.prefixWidget,
              )
            : null,
        suffixIcon: widget.isPassword
            ? GestureDetector(
                child: Icon(
                  hidePassword ? Icons.visibility_off : Icons.visibility,
                  color: AppColors.svgIconColor,
                ),
                onTap: () {
                  if (widget.passOnTap != null) {
                    widget.passOnTap!();
                  } else {
                    setState(() => hidePassword = !hidePassword);
                  }
                },
              )
            : widget.suffixIcon != null && widget.onSuffixPressed != null
            ? GestureDetector(
                onTap: widget.onSuffixPressed,
                child: widget.suffixIcon is IconData
                    ? Icon(
                        widget.suffixIcon,
                        color: AppColors.blackColor.withValues(alpha: 0.7),
                      )
                    : widget.suffixIcon,
              )
            : null,
      ),
    );
  }

  Widget _showLabelText(BuildContext context) {
    if (widget.labelText != null) {
      return Row(
        children: [
          Text(
            widget.labelText!,
            maxLines: 2,
            style: context.textTheme.labelLarge,
          ),
          Text(
            widget.isRequired ? '*' : '',
            style: context.textTheme.labelLarge,
          ),
        ],
      );
    } else {
      return const SizedBox();
    }
  }
}

class MultilineTextFieldComponent extends StatefulWidget {
  final TextEditingController controller;
  final String? hintText;
  final String? labelText;
  final String? Function(String?)? validator;
  final FocusNode currentFocus;
  final int maxLines;
  final int? maxLength;
  final Widget? prefixWidget;
  final TextStyle? textStyle;
  final VoidCallback? onTap;

  const MultilineTextFieldComponent({
    super.key,
    required this.controller,
    required this.currentFocus,
    this.hintText,
    this.labelText,
    this.validator,
    this.maxLines = 5,
    this.maxLength,
    this.prefixWidget,
    this.textStyle,
    this.onTap,
  });

  @override
  State<MultilineTextFieldComponent> createState() =>
      _MultilineTextFieldComponentState();
}

class _MultilineTextFieldComponentState
    extends State<MultilineTextFieldComponent> {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.labelText != null) ...[
          Text(
            widget.labelText!,
            style: context.textTheme.labelLarge,
          ),
          8.h.verticalSpace,
        ],

        Stack(
          children: [
            TextFormField(
              controller: widget.controller,
              focusNode: widget.currentFocus,
              maxLines: widget.maxLines,
              maxLength: widget.maxLength,
              cursorColor: AppColors.secondaryColor,
              validator: widget.validator,
              onTap: widget.onTap,
              textAlignVertical: TextAlignVertical.top,
              keyboardType: TextInputType.multiline,
              style: widget.textStyle ??
                  context.textTheme.labelMedium
                      ?.copyWith(fontWeight: FontWeight.w400),
              decoration: InputDecoration(
                counterText: '',
                filled: true,
                fillColor: AppColors.transparentColor,

                isDense: true,

                //prefix: widget.prefixWidget,

                // prefixIconConstraints: const BoxConstraints(
                //   minHeight: 0,
                //   minWidth: 40,
                // ),

                // contentPadding: const EdgeInsets.only(
                //  // top: 15,
                //   bottom: 15,
                //   right: 15,
                // ),

                hintText: widget.hintText,
                hintStyle: context.textTheme.labelMedium?.copyWith(
                  color: AppColors.hintColor,
                  fontWeight: FontWeight.w400,
                ),

                contentPadding: EdgeInsets.only(
                  top: ScreenUtil().deviceType(context) ==
                      DeviceType.tablet
                      ? 12.h: 13.h,
                  bottom: 14.h,
                  right: 14.w,
                  left: ScreenUtil().deviceType(context) ==
                      DeviceType.tablet
                      ? 40.w: 47.w,
                ),

              //  alignLabelWithHint: true, // ← important for multiline + label

                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: AppColors.borderColor, width: 0.5),
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: AppColors.primaryColor, width: 0.5),
                  borderRadius: BorderRadius.circular(12),
                ),
                errorBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: AppColors.dangerColor, width: 0.5),
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: AppColors.dangerColor, width: 0.5),
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            if (widget.prefixWidget != null)
              Positioned(
                top: 12.h,
                left: 20.w,
                child: widget.prefixWidget!,
              ),
          ],
        ),
      ],
    );
  }
}

