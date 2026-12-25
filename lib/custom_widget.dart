import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:retail_shop/enum/app_language.dart';
import 'package:retail_shop/util/app_constant.dart';
import 'package:shimmer/shimmer.dart';

class CustomWidget {
  /// Text with the app font. Set [tabular] for amounts so digits line up.
  static Text text(
    String text, {
    Color color = AppColors.textColor,
    FontWeight fontWeight = FontWeight.w400,
    double fontSize = AppFontSize.body,
    TextAlign textAlign = TextAlign.start,
    int? maxLine,
    TextOverflow? overflow,
    double? height,
    bool tabular = false,
  }) {
    final bool isHeading = fontSize >= AppFontSize.title;
    return Text(
      text.tr,
      textAlign: textAlign,
      maxLines: maxLine,
      overflow: overflow ?? (maxLine == null ? null : TextOverflow.ellipsis),
      style: TextStyle(
        fontFamily:
            isHeading ? AppString.headingFontFamily : AppString.fontFamily,
        color: color,
        fontSize: fontSize.sp,
        fontWeight: fontWeight,
        height:
            height ??
            (AppLanguage.isIndic
                ? (isHeading ? 1.35 : 1.45)
                : (isHeading ? 1.2 : 1.35)),
        // Tighter as it gets bigger, as on the landing page. Hindi and
        // Gujarati letters are joined and must not be moved.
        letterSpacing:
            fontSize >= AppFontSize.heading && !AppLanguage.isIndic
                ? fontSize.sp * -0.02
                : 0,
        fontFeatures: tabular ? const [FontFeature.tabularFigures()] : null,
      ),
    );
  }

  static Widget customButton({
    required VoidCallback? callBack,
    required String btnText,
    IconData? icon,
    Color? color,
    Color textColor = AppColors.whiteColor,
    double height = 50,
    double? width,
    bool isLoading = false,
  }) {
    final Color bg = color ?? AppColors.primaryColor;
    return SizedBox(
      height: height.h,
      width: width?.w ?? double.infinity,
      child: FilledButton(
        onPressed: isLoading ? null : callBack,
        style: FilledButton.styleFrom(
          backgroundColor: bg,
          disabledBackgroundColor: isLoading ? bg : AppColors.borderColor,
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
        ),
        child:
            isLoading
                ? customLoader(color: textColor)
                : _buttonLabel(
                  btnText,
                  icon,
                  callBack == null ? AppColors.mutedTextColor : textColor,
                ),
      ),
    );
  }

  static Widget customOutlineButton({
    required VoidCallback? callBack,
    required String btnText,
    IconData? icon,
    Color color = AppColors.primaryColor,
    double height = 50,
  }) {
    return SizedBox(
      height: height.h,
      width: double.infinity,
      child: OutlinedButton(
        onPressed: callBack,
        style: OutlinedButton.styleFrom(
          side: BorderSide(
            color: callBack == null ? AppColors.borderColor : color,
          ),
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
        ),
        child: _buttonLabel(
          btnText,
          icon,
          callBack == null ? AppColors.mutedTextColor : color,
        ),
      ),
    );
  }

  static Widget _buttonLabel(String label, IconData? icon, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 20.r, color: color),
          8.0.w.sizeBoxFromWidth(),
        ],
        Flexible(
          child: text(
            label,
            fontSize: AppFontSize.body,
            fontWeight: FontWeight.w700,
            color: color,
            maxLine: 1,
          ),
        ),
      ],
    );
  }

  static BoxDecoration customBoxDecoration({
    Color color = AppColors.whiteColor,
    Color boxBorderColor = AppColors.borderColor,
    double borderRadius = 14,
  }) {
    return BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(borderRadius.r),
      border: Border.all(color: boxBorderColor),
    );
  }

  static TextFormField customTextFormField({
    Key? key,
    required TextEditingController controller,
    String? labelText,
    String? hintText,
    String? helperText,
    String? Function(String?)? validator,
    ValueChanged<String>? onChange,
    ValueChanged<String>? onSubmit,
    bool obscureText = false,
    bool autofocus = false,
    Widget? prefixIcon,
    Widget? suffixIcon,
    String? prefixText,
    int? maxLength,
    int maxLines = 1,
    FocusNode? focusNode,
    TextInputType textInputType = TextInputType.text,
    TextInputAction textInputAction = TextInputAction.next,
    TextCapitalization textCapitalization = TextCapitalization.none,
    List<TextInputFormatter>? inputFormatters,
    Iterable<String>? autofillHints,
  }) {
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: color, width: width),
        );
    TextStyle style(Color color) => TextStyle(
      fontFamily: AppString.fontFamily,
      fontSize: AppFontSize.body.sp,
      letterSpacing: 0,
      color: color,
    );
    return TextFormField(
      key: key,
      controller: controller,
      focusNode: focusNode,
      autofocus: autofocus,
      obscureText: obscureText,
      maxLength: maxLength,
      maxLines: maxLines,
      validator: validator == null ? null : (v) => validator(v)?.tr,
      onChanged: onChange,
      onFieldSubmitted: onSubmit,
      keyboardType: textInputType,
      textInputAction: textInputAction,
      textCapitalization: textCapitalization,
      inputFormatters: inputFormatters,
      autofillHints: autofillHints,
      style: style(AppColors.textColor),
      decoration: InputDecoration(
        filled: true,
        fillColor: AppColors.whiteColor,
        counterText: '',
        labelText: labelText?.tr,
        hintText: hintText?.tr,
        helperText: helperText?.tr,
        helperMaxLines: 2,
        errorMaxLines: 3,
        prefixText: prefixText,
        prefixIcon: prefixIcon,
        suffixIcon: suffixIcon,
        labelStyle: style(AppColors.mutedTextColor),
        hintStyle: style(AppColors.mutedTextColor),
        contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
        border: border(AppColors.borderColor),
        enabledBorder: border(AppColors.borderColor),
        focusedBorder: border(AppColors.primaryColor, 2),
        errorBorder: border(AppColors.dangerColor),
        focusedErrorBorder: border(AppColors.dangerColor, 2),
      ),
    );
  }

  static Widget customLoader({
    Color color = AppColors.primaryColor,
    double size = 22,
  }) {
    return SizedBox(
      height: size,
      width: size,
      child: CircularProgressIndicator(strokeWidth: 2.4, color: color),
    );
  }

  /// Empty or error state: what happened, and what to do about it.
  static Widget messageWidget({
    required IconData icon,
    required String title,
    String? message,
    String? btnText,
    VoidCallback? callBack,
  }) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.r),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(18.r),
              decoration: BoxDecoration(
                color: AppColors.primaryLightColor,
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Icon(icon, size: 32.r, color: AppColors.primaryColor),
            ),
            16.0.h.sizeBoxFromHeight(),
            text(
              title,
              fontSize: AppFontSize.title,
              fontWeight: FontWeight.w700,
              textAlign: TextAlign.center,
            ),
            if (message != null) ...[
              6.0.h.sizeBoxFromHeight(),
              text(
                message,
                color: AppColors.mutedTextColor,
                textAlign: TextAlign.center,
              ),
            ],
            if (btnText != null) ...[
              16.0.h.sizeBoxFromHeight(),
              customButton(
                callBack: callBack,
                btnText: btnText,
                width: 200,
                height: 48,
              ),
            ],
          ],
        ),
      ),
    );
  }

  static Widget listShimmer({int count = 8}) {
    return Shimmer.fromColors(
      period: const Duration(milliseconds: Global.shimmerAnimationTime),
      baseColor: AppColors.borderColor,
      highlightColor: AppColors.backgroundColor,
      child: ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.all(16.r),
        itemCount: count,
        separatorBuilder: (_, __) => 10.0.h.sizeBoxFromHeight(),
        itemBuilder:
            (_, __) =>
                Container(height: 64.h, decoration: customBoxDecoration()),
      ),
    );
  }

  /// Small status label. Always carries words, never colour alone.
  static Widget statusChip(
    String label, {
    required Color color,
    required Color background,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(6.r),
      ),
      child: text(
        label,
        fontSize: AppFontSize.caption,
        fontWeight: FontWeight.w600,
        color: color,
      ),
    );
  }

  static Widget amountRow(
    String label,
    String value, {
    bool bold = false,
    Color color = AppColors.textColor,
  }) {
    final FontWeight weight = bold ? FontWeight.w700 : FontWeight.w400;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Row(
        children: [
          Expanded(child: text(label, color: color, fontWeight: weight)),
          8.0.w.sizeBoxFromWidth(),
          text(value, color: color, fontWeight: weight, tabular: true),
        ],
      ),
    );
  }

  /// White card that groups one block of a screen.
  static Widget section({required List<Widget> children}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.r),
      decoration: customBoxDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  static Widget sectionTitle(String title, {Widget? trailing}) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Row(
        children: [
          Expanded(
            child: text(
              title,
              fontSize: AppFontSize.title,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (trailing != null) trailing,
        ],
      ),
    );
  }

  static Widget filterChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return ChoiceChip(
      label: text(
        label,
        fontSize: AppFontSize.small,
        fontWeight: FontWeight.w600,
        color: selected ? AppColors.whiteColor : AppColors.textColor,
      ),
      selected: selected,
      showCheckmark: false,
      selectedColor: AppColors.primaryColor,
      backgroundColor: AppColors.whiteColor,
      side: BorderSide(
        color: selected ? AppColors.primaryColor : AppColors.borderColor,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
      materialTapTargetSize: MaterialTapTargetSize.padded,
      onSelected: (_) => onTap(),
    );
  }

  static Future<bool> confirmDialog({
    required String title,
    required String message,
    required String confirmText,
    bool isDestructive = false,
  }) async {
    final bool? result = await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: AppColors.whiteColor,
        title: text(
          title,
          fontSize: AppFontSize.title,
          fontWeight: FontWeight.w700,
        ),
        content: text(message),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: text('Cancel', fontWeight: FontWeight.w600),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: text(
              confirmText,
              fontWeight: FontWeight.w700,
              color:
                  isDestructive
                      ? AppColors.dangerColor
                      : AppColors.primaryColor,
            ),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  /// Bottom sheet that stays clear of the keyboard and readable on wide screens.
  static Future<T?> bottomSheet<T>(Widget child) {
    return Get.bottomSheet<T>(
      SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 20.h),
          child: child,
        ),
      ),
      isScrollControlled: true,
      backgroundColor: AppColors.whiteColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
    );
  }
}
