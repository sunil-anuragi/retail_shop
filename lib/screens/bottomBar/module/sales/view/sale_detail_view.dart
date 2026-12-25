import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:retail_shop/commonWidget/custom_app_bar.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/model/sale_model.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/viewModel/sales_view_model.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/widget/receipt_widget.dart';
import 'package:retail_shop/util/app_constant.dart';

/// Receipt of one sale, passed as a [SaleData] argument.
class SaleDetailView extends StatefulWidget {
  static const saleDetailView = '/saleDetailView';

  const SaleDetailView({super.key});

  @override
  State<SaleDetailView> createState() => _SaleDetailViewState();
}

class _SaleDetailViewState extends State<SaleDetailView> {
  final SalesViewModel controller = Get.find();
  final SaleData _initial = Get.arguments as SaleData;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => controller.openSale(_initial),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Bill'),
      body: Obx(() {
        final SaleData? loaded = controller.sale.value;
        final SaleData sale =
            loaded != null && loaded.id == _initial.id ? loaded : _initial;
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
                child: Row(
                  children: [
                    Expanded(
                      child: CustomWidget.customOutlineButton(
                        btnText: 'Share',
                        icon: Icons.share_outlined,
                        callBack: controller.shareReceipt,
                      ),
                    ),
                    12.0.w.sizeBoxFromWidth(),
                    Expanded(
                      child: CustomWidget.customButton(
                        btnText: 'Print',
                        icon: Icons.print_outlined,
                        isLoading: controller.isPrinting.value,
                        callBack: controller.printReceipt,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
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
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }
}
