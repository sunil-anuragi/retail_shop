import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/enum/payment_method.dart';
import 'package:retail_shop/util/app_constant.dart';
import 'package:retail_shop/util/money.dart';
import 'package:retail_shop/util/show_date.dart';

/// Amount in rupees. Read it with [Money.parse].
class MoneyField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? helperText;
  final bool isRequired;
  final bool allowZero;
  final bool autofocus;
  final ValueChanged<String>? onChange;

  const MoneyField({
    super.key,
    required this.controller,
    required this.label,
    this.helperText,
    this.isRequired = true,
    this.allowZero = false,
    this.autofocus = false,
    this.onChange,
  });

  String? _validate(String? v) {
    final String text = (v ?? '').trim();
    if (text.isEmpty) return isRequired ? 'Enter an amount' : null;
    final int? paise = Money.parse(text);
    if (paise == null) return 'Enter a valid amount';
    return paise == 0 && !allowZero ? 'Enter an amount above zero' : null;
  }

  @override
  Widget build(BuildContext context) => CustomWidget.customTextFormField(
    controller: controller,
    labelText: label,
    helperText: helperText,
    autofocus: autofocus,
    prefixText: '₹ ',
    maxLength: 12,
    textInputType: const TextInputType.numberWithOptions(decimal: true),
    inputFormatters: [
      FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
    ],
    onChange: onChange,
    validator: _validate,
  );
}

/// Quantity with up to three decimals. Read it with [Quantity.parse].
class QuantityField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? helperText;
  final bool isRequired;
  final bool allowZero;

  /// Largest quantity allowed, in thousandths.
  final int? maxMilli;
  final bool allowFractional;
  final ValueChanged<String>? onChange;

  const QuantityField({
    super.key,
    required this.controller,
    required this.label,
    this.helperText,
    this.isRequired = true,
    this.allowZero = false,
    this.maxMilli,
    this.allowFractional = true,
    this.onChange,
  });

  String? _validate(String? v) {
    final String text = (v ?? '').trim();
    if (text.isEmpty) return isRequired ? 'Enter a quantity' : null;
    final int? milli = Quantity.parse(text);
    if (milli == null) return 'Enter a valid quantity';
    if (milli == 0 && !allowZero) return 'Enter a quantity above zero';
    if (maxMilli != null && milli > maxMilli!) {
      return 'At most @quantity'.trParams({
        'quantity': Quantity.format(maxMilli!),
      });
    }
    return null;
  }

  @override
  Widget build(BuildContext context) => CustomWidget.customTextFormField(
    controller: controller,
    labelText: label,
    helperText: helperText,
    maxLength: 10,
    textInputType: TextInputType.numberWithOptions(decimal: allowFractional),
    inputFormatters: [
      allowFractional
          ? FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,3}'))
          : FilteringTextInputFormatter.digitsOnly,
    ],
    onChange: onChange,
    validator: _validate,
  );
}

/// One choice out of a few, as chips with a label above.
class ChoiceField<T> extends StatelessWidget {
  final String label;
  final List<T> options;
  final T selected;
  final String Function(T) nameOf;
  final ValueChanged<T> onSelected;

  const ChoiceField({
    super.key,
    required this.label,
    required this.options,
    required this.selected,
    required this.nameOf,
    required this.onSelected,
  });

  static ChoiceField<PaymentMethod> payment({
    String label = 'Paid by',
    required PaymentMethod selected,
    required ValueChanged<PaymentMethod> onSelected,
  }) => ChoiceField(
    label: label,
    options: PaymentMethod.values,
    selected: selected,
    nameOf: (e) => e.label,
    onSelected: onSelected,
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomWidget.text(
          label,
          fontWeight: FontWeight.w600,
          color: AppColors.mutedTextColor,
        ),
        4.0.h.sizeBoxFromHeight(),
        Wrap(
          spacing: 8.w,
          children: [
            for (final T option in options)
              CustomWidget.filterChip(
                label: nameOf(option),
                selected: option == selected,
                onTap: () => onSelected(option),
              ),
          ],
        ),
      ],
    );
  }
}

/// One choice out of many, as a list that opens.
class SelectField<T> extends StatelessWidget {
  final String label;
  final Map<T, String> options;
  final T? selected;
  final ValueChanged<T?> onSelected;
  final String? Function(T?)? validator;

  const SelectField({
    super.key,
    required this.label,
    required this.options,
    required this.selected,
    required this.onSelected,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      initialValue: options.containsKey(selected) ? selected : null,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label.tr,
        filled: true,
        fillColor: AppColors.whiteColor,
        contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: const BorderSide(color: AppColors.borderColor),
        ),
      ),
      items: [
        for (final MapEntry<T, String> e in options.entries)
          DropdownMenuItem(
            value: e.key,
            child: CustomWidget.text(
              e.value,
              fontSize: AppFontSize.body,
              maxLine: 1,
            ),
          ),
      ],
      onChanged: onSelected,
      validator: validator == null ? null : (v) => validator!(v)?.tr,
    );
  }
}

/// A past date, up to today.
class DateField extends StatelessWidget {
  final String label;
  final DateTime date;
  final ValueChanged<DateTime> onSelected;

  const DateField({
    super.key,
    required this.label,
    required this.date,
    required this.onSelected,
  });

  Future<void> _pick(BuildContext context) async {
    final DateTime now = DateTime.now();
    final DateTime? day = await showDatePicker(
      context: context,
      initialDate: date,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
    );
    if (day != null) onSelected(day);
  }

  @override
  Widget build(BuildContext context) => CustomWidget.customOutlineButton(
    btnText: '${label.tr}: ${showDate('dd MMM yyyy', date)}',
    icon: Icons.calendar_today_rounded,
    callBack: () => _pick(context),
  );
}

/// A form in a bottom sheet with one button. [onSave] returns true to close.
class FormSheet extends StatefulWidget {
  final String title;
  final String? message;
  final List<Widget> children;
  final String btnText;
  final Color? btnColor;
  final Future<bool> Function() onSave;

  const FormSheet({
    super.key,
    required this.title,
    this.message,
    required this.children,
    required this.btnText,
    this.btnColor,
    required this.onSave,
  });

  @override
  State<FormSheet> createState() => _FormSheetState();
}

class _FormSheetState extends State<FormSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _isSaving = false;

  Future<void> _save() async {
    if (_isSaving || !_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    final bool isSaved = await widget.onSave();
    if (!mounted) return;
    setState(() => _isSaving = false);
    if (isSaved) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isSaving,
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              12.0.h.sizeBoxFromHeight(),
              CustomWidget.sectionTitle(widget.title),
              if (widget.message != null)
                CustomWidget.text(
                  widget.message!,
                  color: AppColors.mutedTextColor,
                ),
              for (final Widget child in widget.children) ...[
                14.0.h.sizeBoxFromHeight(),
                child,
              ],
              18.0.h.sizeBoxFromHeight(),
              CustomWidget.customButton(
                btnText: widget.btnText,
                color: widget.btnColor,
                isLoading: _isSaving,
                callBack: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Asks why before something is cancelled. [onSave] gets the reason and
/// returns true to close. The answer is true when it was saved.
Future<bool> askReason({
  required String title,
  required String message,
  required String btnText,
  required Future<bool> Function(String reason) onSave,
}) async {
  final TextEditingController reason = TextEditingController();
  final bool? isSaved = await CustomWidget.bottomSheet<bool>(
    FormSheet(
      title: title,
      message: message,
      btnText: btnText,
      btnColor: AppColors.dangerColor,
      onSave: () => onSave(reason.text.trim()),
      children: [ReasonField(controller: reason)],
    ),
  );
  return isSaved ?? false;
}

class ReasonField extends StatelessWidget {
  final TextEditingController controller;

  const ReasonField({super.key, required this.controller});

  @override
  Widget build(BuildContext context) => CustomWidget.customTextFormField(
    controller: controller,
    labelText: 'Reason',
    maxLength: 255,
    textInputAction: TextInputAction.done,
    textCapitalization: TextCapitalization.sentences,
    validator:
        (v) =>
            (v ?? '').trim().length < 3
                ? 'Enter a reason of at least 3 letters'
                : null,
  );
}
