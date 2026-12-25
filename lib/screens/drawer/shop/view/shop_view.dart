import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:retail_shop/api/api.dart';
import 'package:retail_shop/commonWidget/custom_app_bar.dart';
import 'package:retail_shop/controllers/catalog_controller.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/screens/authentications/viewModel/authentication_view_model.dart';
import 'package:retail_shop/util/app_constant.dart';
import 'package:retail_shop/util/money.dart';
import 'package:retail_shop/util/user_details.dart';

class ShopView extends StatefulWidget {
  static const shopView = '/shopView';

  const ShopView({super.key});

  @override
  State<ShopView> createState() => _ShopViewState();
}

class _ShopViewState extends State<ShopView> {
  final CatalogController catalog = Get.find();
  final AuthenticationViewModel auth = Get.find();
  final UserDetails _userDetails = UserDetails();
  final TextEditingController _counter = TextEditingController();

  @override
  void initState() {
    super.initState();
    _userDetails.getCounterCode.then((code) => _counter.text = code);
  }

  @override
  void dispose() {
    _counter.dispose();
    super.dispose();
  }

  Future<void> _saveCounter() async {
    final String code = _counter.text.trim().toUpperCase();
    if (code.isEmpty) {
      catalog.showError(msg: 'Enter a counter letter');
      return;
    }
    catalog.removeUnFocusManager();
    await _userDetails.setCounterCode(code);
    catalog.showSnack(
      msg: 'This device is now counter @code'.trParams({'code': code}),
    );
  }

  String _capital(String v) =>
      v.isEmpty ? v : '${v[0].toUpperCase()}${v.substring(1)}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'This counter'),
      body: Obx(() {
        final shop = catalog.shop;
        final settings = catalog.settings;
        final user = auth.authModel.value.user;
        return ListView(
          padding: EdgeInsets.all(16.r),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomWidget.sectionTitle('Counter'),
                    Row(
                      children: [
                        Expanded(
                          child: CustomWidget.customTextFormField(
                            controller: _counter,
                            labelText: 'Counter letter',
                            maxLength: 1,
                            textCapitalization: TextCapitalization.characters,
                            textInputAction: TextInputAction.done,
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                RegExp(r'[A-Za-z]'),
                              ),
                            ],
                            onSubmit: (_) => _saveCounter(),
                          ),
                        ),
                        12.0.w.sizeBoxFromWidth(),
                        CustomWidget.customButton(
                          width: 100,
                          btnText: 'Save',
                          callBack: _saveCounter,
                        ),
                      ],
                    ),
                    const Divider(height: 40),
                    CustomWidget.sectionTitle('Shop'),
                    CustomWidget.amountRow('Name', shop?.name ?? ''),
                    CustomWidget.amountRow('GSTIN', shop?.gstin ?? 'None'),
                    CustomWidget.amountRow('Phone', shop?.phone ?? 'None'),
                    if (shop?.address != null) ...[
                      4.0.h.sizeBoxFromHeight(),
                      CustomWidget.text(
                        shop!.address!,
                        color: AppColors.mutedTextColor,
                      ),
                    ],
                    const Divider(height: 40),
                    CustomWidget.sectionTitle('Billing rules'),
                    CustomWidget.amountRow(
                      'GST scheme',
                      _capital(settings.gstScheme),
                    ),
                    CustomWidget.amountRow(
                      'Prices',
                      settings.priceMode == 'inclusive'
                          ? 'Include GST'
                          : 'GST added on top',
                    ),
                    CustomWidget.amountRow(
                      'Your discount limit',
                      '${Quantity.format((catalog.discountLimit * 1000).round())}%',
                    ),
                    CustomWidget.amountRow(
                      'Receipt width',
                      settings.printerWidth,
                    ),
                    8.0.h.sizeBoxFromHeight(),
                    CustomWidget.text(
                      'The owner can change these in Shop settings.',
                      fontSize: AppFontSize.small,
                      color: AppColors.mutedTextColor,
                    ),
                    const Divider(height: 40),
                    CustomWidget.sectionTitle('Account'),
                    CustomWidget.amountRow('Name', user?.name ?? ''),
                    CustomWidget.amountRow('Email', user?.email ?? ''),
                    CustomWidget.amountRow('Role', user?.userType.label ?? ''),
                    CustomWidget.amountRow('Server', ApiUrl.baseUrl),
                    CustomWidget.amountRow('App version', AppString.appVersion),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}
