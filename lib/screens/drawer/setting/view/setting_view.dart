import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:retail_shop/commonWidget/custom_app_bar.dart';
import 'package:retail_shop/commonWidget/form_page_widget.dart';
import 'package:retail_shop/commonWidget/form_widgets.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/screens/drawer/setting/viewModel/setting_view_model.dart';
import 'package:retail_shop/util/api_status_manage_widget.dart';
import 'package:retail_shop/util/app_constant.dart';
import 'package:retail_shop/util/money.dart';
import 'package:retail_shop/util/validators.dart';

class SettingView extends GetView<SettingViewModel> {
  static const settingView = '/settingView';

  const SettingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final ShopProfile? profile = controller.profile.value.data;
      if (profile != null && controller.catalog.isOwner) {
        return _SettingForm(profile: profile, controller: controller);
      }
      return Scaffold(
        appBar: const CustomAppBar(title: 'Shop settings'),
        body: ApiStatusManageWidget<ShopProfile?>(
          apiStatus: controller.profile.value,
          loadingWidget: CustomWidget.listShimmer(),
          onRetry: controller.getSettings,
          child: profile == null ? const SizedBox.shrink() : _readOnly(profile),
        ),
      );
    });
  }

  Widget _readOnly(ShopProfile p) {
    final s = p.settings;
    String percent(double v) => '${Quantity.format((v * 1000).round())}%';
    return ListView(
      padding: EdgeInsets.all(16.r),
      children: [
        CustomWidget.text(
          'Only the owner can change these.',
          color: AppColors.mutedTextColor,
        ),
        10.0.h.sizeBoxFromHeight(),
        CustomWidget.amountRow('Shop name', p.shop.name ?? ''),
        CustomWidget.amountRow('GSTIN', p.shop.gstin ?? 'None'),
        CustomWidget.amountRow('Bill number starts with', s.invoicePrefix),
        CustomWidget.amountRow(
          'Cashier discount limit',
          percent(s.cashierDiscountLimit),
        ),
        CustomWidget.amountRow(
          'Manager discount limit',
          percent(s.managerDiscountLimit),
        ),
        CustomWidget.amountRow(
          'Round off the total',
          s.roundOffEnabled ? 'On' : 'Off',
        ),
        CustomWidget.amountRow(
          'Sell when out of stock',
          s.allowNegativeStock ? 'Allowed' : 'Not allowed',
        ),
        CustomWidget.amountRow('Receipt width', s.printerWidth),
      ],
    );
  }
}

class _SettingForm extends StatefulWidget {
  final ShopProfile profile;
  final SettingViewModel controller;

  const _SettingForm({required this.profile, required this.controller});

  @override
  State<_SettingForm> createState() => _SettingFormState();
}

class _SettingFormState extends State<_SettingForm> {
  late final _shop = widget.profile.shop;
  late final _settings = widget.profile.settings;
  late final Map<String, TextEditingController> _text = {
    for (final e
        in {
          'name': _shop.name,
          'legal_name': _shop.legalName,
          'gstin': _shop.gstin,
          'phone': _shop.phone,
          'email': _shop.email,
          'address': _shop.address,
          'invoice_prefix': _settings.invoicePrefix,
          'discount_limit_cashier_pct': _percent(
            _settings.cashierDiscountLimit,
          ),
          'discount_limit_manager_pct': _percent(
            _settings.managerDiscountLimit,
          ),
          'receipt_header': _settings.receiptHeader,
          'receipt_footer': _settings.receiptFooter,
        }.entries)
      e.key: TextEditingController(text: e.value),
  };
  late bool _roundOff = _settings.roundOffEnabled;
  late bool _allowNegative = _settings.allowNegativeStock;
  late String _width = _settings.printerWidth;

  static String _percent(double v) => Quantity.format((v * 1000).round());

  @override
  void dispose() {
    for (final TextEditingController c in _text.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    widget.controller.saveSettings({
      for (final e in _text.entries)
        e.key: e.value.text.trim().isEmpty ? null : e.value.text.trim(),
      'gstin':
          _text['gstin']!.text.trim().isEmpty
              ? null
              : _text['gstin']!.text.trim().toUpperCase(),
      'discount_limit_cashier_pct': double.parse(
        _text['discount_limit_cashier_pct']!.text,
      ),
      'discount_limit_manager_pct': double.parse(
        _text['discount_limit_manager_pct']!.text,
      ),
      'round_off_enabled': _roundOff,
      'allow_negative_stock': _allowNegative,
      'thermal_printer_width': _width,
    });
  }

  Widget _field(
    String key,
    String label, {
    int maxLength = 255,
    int maxLines = 1,
    TextInputType type = TextInputType.text,
    String? Function(String?)? validator,
  }) => CustomWidget.customTextFormField(
    key: Key('setting_$key'),
    controller: _text[key]!,
    labelText: label,
    maxLength: maxLength,
    maxLines: maxLines,
    textInputType: maxLines > 1 ? TextInputType.multiline : type,
    textInputAction:
        maxLines > 1 ? TextInputAction.newline : TextInputAction.next,
    validator: validator,
  );

  Widget _limit(String key, String label) => CustomWidget.customTextFormField(
    key: Key('setting_$key'),
    controller: _text[key]!,
    labelText: label,
    maxLength: 6,
    textInputType: const TextInputType.numberWithOptions(decimal: true),
    inputFormatters: [
      FilteringTextInputFormatter.allow(RegExp(r'^\d{0,3}(\.\d{0,2})?')),
    ],
    validator: (v) {
      final double? percent = double.tryParse(v ?? '');
      return percent == null || percent > 100
          ? 'Enter a percentage from 0 to 100'
          : null;
    },
  );

  Widget _switch(
    String label,
    String detail,
    bool value,
    ValueChanged<bool> onChanged,
  ) => SwitchListTile(
    contentPadding: EdgeInsets.zero,
    title: CustomWidget.text(label, fontWeight: FontWeight.w600),
    subtitle: CustomWidget.text(
      detail,
      fontSize: AppFontSize.small,
      color: AppColors.mutedTextColor,
    ),
    value: value,
    onChanged: (v) => setState(() => onChanged(v)),
  );

  @override
  Widget build(BuildContext context) {
    return FormPageWidget(
      title: 'Shop settings',
      btnText: 'Save settings',
      controller: widget.controller,
      onSave: _save,
      children: [
        _field(
          'name',
          'Shop name',
          validator: validateRequired('Enter the shop name'),
        ),
        _field('legal_name', 'Legal name (optional)'),
        _field(
          'gstin',
          'GSTIN (optional)',
          maxLength: 15,
          validator: validateGstin,
        ),
        _field(
          'phone',
          'Phone (optional)',
          maxLength: 20,
          type: TextInputType.phone,
        ),
        _field(
          'email',
          'Email (optional)',
          type: TextInputType.emailAddress,
          validator:
              (v) =>
                  (v ?? '').trim().isEmpty || GetUtils.isEmail(v!.trim())
                      ? null
                      : 'Enter a valid email address',
        ),
        _field('address', 'Address (optional)', maxLength: 1000, maxLines: 3),
        CustomWidget.sectionTitle('Billing'),
        _field(
          'invoice_prefix',
          'Bill number starts with',
          maxLength: 10,
          validator:
              (v) =>
                  RegExp(r'^[A-Za-z0-9]+$').hasMatch((v ?? '').trim())
                      ? null
                      : 'Use letters and numbers only',
        ),
        _limit(
          'discount_limit_cashier_pct',
          'Largest discount for a cashier, %',
        ),
        _limit(
          'discount_limit_manager_pct',
          'Largest discount for a manager, %',
        ),
        _switch(
          'Round off the total',
          'Bills end in whole rupees.',
          _roundOff,
          (v) => _roundOff = v,
        ),
        _switch(
          'Sell when out of stock',
          'Stock can go below zero.',
          _allowNegative,
          (v) => _allowNegative = v,
        ),
        CustomWidget.sectionTitle('Receipt'),
        _field(
          'receipt_header',
          'Text at the top (optional)',
          maxLength: 500,
          maxLines: 3,
        ),
        _field(
          'receipt_footer',
          'Text at the bottom (optional)',
          maxLength: 500,
          maxLines: 3,
        ),
        ChoiceField<String>(
          label: 'Paper width',
          options: const ['58mm', '80mm'],
          selected: _width,
          nameOf: (v) => v,
          onSelected: (v) => setState(() => _width = v),
        ),
      ],
    );
  }
}
