import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:retail_shop/commonWidget/custom_app_bar.dart';
import 'package:retail_shop/commonWidget/form_widgets.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/model/sale_model.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/view/sale_return_view.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/viewModel/sales_view_model.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/widget/receipt_widget.dart';
import 'package:retail_shop/util/app_constant.dart';
import 'package:retail_shop/util/money.dart';

/// Receipt of one sale, passed as a [SaleData] argument.
class SaleDetailView extends StatefulWidget {
  static const saleDetailView = '/saleDetailView';

  /// Page parameter given right after a sale: the change to return, in paise.
  static const String changeKey = 'change';

  const SaleDetailView({super.key});

  @override
  State<SaleDetailView> createState() => _SaleDetailViewState();
}

class _SaleDetailViewState extends State<SaleDetailView> {
  final SalesViewModel controller = Get.find();
  final SaleData _initial = Get.arguments as SaleData;

  /// Null when an older bill is opened.
  final int? _change = int.tryParse(
    Get.parameters[SaleDetailView.changeKey] ?? '',
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => controller.openSale(_initial),
    );
  }

  SaleData get _sale {
    final SaleData? loaded = controller.sale.value;
    return loaded != null && loaded.id == _initial.id ? loaded : _initial;
  }

  void _void(SaleData sale) => askReason(
    title: 'Void this bill?',
    message:
        'The whole bill is cancelled and its items go back to stock. Give back @amount as it was paid.'
            .trParams({'amount': Money.format(sale.finalAmount)}),
    btnText: 'Void bill',
    onSave: (reason) => controller.voidSale(sale, reason),
  );

  Widget _menu(SaleData sale) => PopupMenuButton<VoidCallback>(
    tooltip: 'Return or void'.tr,
    onSelected: (action) => action(),
    itemBuilder:
        (_) => [
          PopupMenuItem(
            value:
                () =>
                    Get.toNamed(SaleReturnView.saleReturnView, arguments: sale),
            child: CustomWidget.text('Return items'),
          ),
          PopupMenuItem(
            value: () => _void(sale),
            child: CustomWidget.text('Void bill', color: AppColors.dangerColor),
          ),
        ],
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: _change == null ? 'Bill' : 'Sale complete',
        actions: [
          Obx(
            () =>
                controller.canReverse(_sale)
                    ? _menu(_sale)
                    : const SizedBox.shrink(),
          ),
        ],
      ),
      body: Obx(() {
        final SaleData sale = _sale;
        return Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(16.r),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 460),
                    child: Column(
                      children: [
                        _status(sale),
                        if ((_change ?? 0) > 0) _changeToGive(_change!),
                        14.0.h.sizeBoxFromHeight(),
                        ReceiptWidget(
                          sale: sale,
                          shop: sale.shop ?? controller.catalog.shop,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 16.h),
                child: _actions([
                  Expanded(
                    child: CustomWidget.customOutlineButton(
                      btnText: 'Share',
                      icon: Icons.share_outlined,
                      callBack: controller.shareReceipt,
                    ),
                  ),
                  12.0.w.sizeBoxFromWidth(),
                  Expanded(
                    child:
                        _change == null
                            ? CustomWidget.customButton(
                              btnText: 'Print',
                              icon: Icons.print_outlined,
                              isLoading: controller.isPrinting.value,
                              callBack: controller.printReceipt,
                            )
                            : CustomWidget.customOutlineButton(
                              btnText: 'Print',
                              icon: Icons.print_outlined,
                              callBack:
                                  controller.isPrinting.value
                                      ? null
                                      : controller.printReceipt,
                            ),
                  ),
                ]),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _actions(List<Widget> buttons) {
    if (_change == null) return Row(children: buttons);
    return Column(
      children: [
        Row(children: buttons),
        12.0.h.sizeBoxFromHeight(),
        CustomWidget.customButton(
          height: 54,
          btnText: 'New bill',
          icon: Icons.add_rounded,
          callBack: controller.closeScreen,
        ),
      ],
    );
  }

  Widget _changeToGive(int change) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(top: 14.h),
      padding: EdgeInsets.all(16.r),
      decoration: CustomWidget.customBoxDecoration(
        color: AppColors.successBgColor,
        boxBorderColor: AppColors.successBgColor,
      ),
      child: Column(
        children: [
          CustomWidget.text(
            'Change to return',
            fontWeight: FontWeight.w600,
            color: AppColors.successColor,
          ),
          CustomWidget.text(
            Money.format(change),
            fontSize: AppFontSize.display,
            fontWeight: FontWeight.w800,
            color: AppColors.successColor,
            tabular: true,
          ),
        ],
      ),
    );
  }

  Widget _status(SaleData sale) {
    final (String label, IconData icon, Color color) =
        sale.isVoided
            ? ('This bill is void', Icons.block_rounded, AppColors.dangerColor)
            : sale.isPendingSync
            ? (
              'Saved here. Sends when the connection is back.',
              Icons.cloud_upload_outlined,
              AppColors.pendingColor,
            )
            : (
              'Paid',
              Icons.check_circle_outline_rounded,
              AppColors.successColor,
            );
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: color, size: 22.r),
        8.0.w.sizeBoxFromWidth(),
        Flexible(
          child: CustomWidget.text(
            label,
            fontSize: AppFontSize.body,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }
}
