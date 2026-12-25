import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:retail_shop/commonWidget/form_page_widget.dart';
import 'package:retail_shop/commonWidget/form_widgets.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/model/sale_return_model.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/viewModel/sale_return_view_model.dart';
import 'package:retail_shop/util/api_status_manage_widget.dart';
import 'package:retail_shop/util/app_constant.dart';
import 'package:retail_shop/util/money.dart';

/// Return items of the [SaleData] passed as argument.
class SaleReturnView extends StatefulWidget {
  static const saleReturnView = '/saleReturnView';

  const SaleReturnView({super.key});

  @override
  State<SaleReturnView> createState() => _SaleReturnViewState();
}

class _SaleReturnViewState extends State<SaleReturnView> {
  final SaleReturnViewModel controller = Get.find();
  final TextEditingController _reason = TextEditingController();
  final Map<int?, TextEditingController> _quantities = {};

  @override
  void dispose() {
    _reason.dispose();
    for (final TextEditingController c in _quantities.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final status = controller.lines.value;
      return FormPageWidget(
        title: 'Return items',
        controller: controller,
        btnText: 'Refund @amount'.trParams({
          'amount': Money.format(controller.refund),
        }),
        onSave: () => controller.submit(_reason.text.trim()),
        children: [
          CustomWidget.text(
            'Bill @number, @name'.trParams({
              'number': '${controller.sale.invoiceNumber}',
              'name': controller.sale.customerName.tr,
            }),
            color: AppColors.mutedTextColor,
          ),
          ApiStatusManageWidget<List<ReturnLine>>(
            apiStatus: status,
            onRetry: controller.loadLines,
            customNoDataFound: CustomWidget.messageWidget(
              icon: Icons.assignment_return_outlined,
              title: 'Everything on this bill was already returned',
            ),
            child: Column(
              children: [for (final ReturnLine e in status.data) _line(e)],
            ),
          ),
          if (status.data.isNotEmpty) ...[
            if (controller.sale.customer != null)
              ChoiceField<bool>(
                label: 'Refund',
                options: const [false, true],
                selected: controller.isCredit.value,
                nameOf: (v) => v ? 'Off their credit' : 'Cash',
                onSelected: (v) => controller.isCredit.value = v,
              ),
            ReasonField(key: const Key('return_reason'), controller: _reason),
          ],
        ],
      );
    });
  }

  Widget _line(ReturnLine line) {
    final item = line.item;
    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      padding: EdgeInsets.all(14.r),
      decoration: CustomWidget.customBoxDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomWidget.text(item.productName, fontWeight: FontWeight.w600),
          10.0.h.sizeBoxFromHeight(),
          QuantityField(
            key: Key('return_${item.id}'),
            controller: _quantities.putIfAbsent(
              item.id,
              TextEditingController.new,
            ),
            label: 'Quantity returned',
            helperText: 'Up to @quantity'.trParams({
              'quantity': '${Quantity.format(line.leftMilli)} ${item.unitCode}',
            }),
            isRequired: false,
            allowZero: true,
            maxMilli: line.leftMilli,
            onChange:
                (v) => controller.setQuantity(line, Quantity.parse(v) ?? 0),
          ),
          if (line.quantityMilli > 0) ...[
            10.0.h.sizeBoxFromHeight(),
            ChoiceField<bool>(
              label: 'Condition',
              options: const [false, true],
              selected: line.isDamaged,
              nameOf: (v) => v ? 'Damaged' : 'Good, back to stock',
              onSelected: (v) => controller.setDamaged(line, v),
            ),
          ],
        ],
      ),
    );
  }
}
