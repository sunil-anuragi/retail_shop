import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:retail_shop/commonWidget/form_page_widget.dart';
import 'package:retail_shop/commonWidget/form_widgets.dart';
import 'package:retail_shop/commonWidget/list_card_widget.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/enum/payment_method.dart';
import 'package:retail_shop/screens/bottomBar/module/product/model/product_model.dart';
import 'package:retail_shop/screens/drawer/purchase/model/purchase_model.dart';
import 'package:retail_shop/screens/drawer/purchase/viewModel/purchase_view_model.dart';
import 'package:retail_shop/screens/drawer/purchase/widget/pickers_widget.dart';
import 'package:retail_shop/util/money.dart';
import 'package:retail_shop/util/validators.dart';

class AddPurchaseView extends StatefulWidget {
  static const addPurchaseView = '/addPurchaseView';

  const AddPurchaseView({super.key});

  @override
  State<AddPurchaseView> createState() => _AddPurchaseViewState();
}

class _AddPurchaseViewState extends State<AddPurchaseView> {
  final PurchaseViewModel controller = Get.find();
  final TextEditingController _invoice = TextEditingController();
  final TextEditingController _paid = TextEditingController();
  PaymentMethod _method = PaymentMethod.cash;
  DateTime _date = DateTime.now();

  @override
  void initState() {
    super.initState();
    // Obx widgets of an earlier page may still be listening.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => controller.startPurchase(),
    );
  }

  @override
  void dispose() {
    _invoice.dispose();
    _paid.dispose();
    super.dispose();
  }

  Future<void> _chooseSupplier() async {
    final supplier = await CustomWidget.bottomSheet(const PickSupplierWidget());
    if (supplier != null) controller.supplier.value = supplier;
  }

  Future<void> _addLine() async {
    final ProductData? product = await CustomWidget.bottomSheet<ProductData>(
      const PickProductWidget(),
    );
    if (product == null) return;
    final PurchaseLine? old = controller.lines.firstWhereOrNull(
      (e) => e.product.id == product.id,
    );
    _editLine(
      old ??
          PurchaseLine(
            product: product,
            quantityMilli: 0,
            unitCost: product.purchaseCost ?? 0,
            taxRate: product.taxRate,
          ),
    );
  }

  void _editLine(PurchaseLine line) {
    final TextEditingController quantity = TextEditingController(
      text: line.quantityMilli == 0 ? '' : Quantity.format(line.quantityMilli),
    );
    final TextEditingController cost = TextEditingController(
      text: Money.input(line.unitCost),
    );
    final TextEditingController tax = TextEditingController(
      text: Quantity.format((line.taxRate * 1000).round()),
    );
    CustomWidget.bottomSheet(
      FormSheet(
        title: line.product.name,
        btnText: 'Add to purchase',
        onSave: () async {
          controller.setLine(
            PurchaseLine(
              product: line.product,
              quantityMilli: Quantity.parse(quantity.text)!,
              unitCost: Money.parse(cost.text)!,
              taxRate: double.parse(tax.text),
            ),
          );
          return true;
        },
        children: [
          QuantityField(
            key: const Key('purchase_quantity'),
            controller: quantity,
            label: 'Quantity in @unit'.trParams({
              'unit': line.product.unitCode,
            }),
            allowFractional: line.product.allowFractional,
          ),
          MoneyField(
            controller: cost,
            label: 'Cost per @unit, before GST'.trParams({
              'unit': line.product.unitCode,
            }),
            allowZero: true,
          ),
          CustomWidget.customTextFormField(
            controller: tax,
            labelText: 'GST %',
            maxLength: 5,
            textInputType: const TextInputType.numberWithOptions(decimal: true),
            validator: (v) {
              final double? rate = double.tryParse(v ?? '');
              return rate == null || !(rate >= 0 && rate <= 100)
                  ? 'Enter a rate from 0 to 100'
                  : null;
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => FormPageWidget(
        title: 'Add purchase',
        btnText: 'Save purchase of @amount'.trParams({
          'amount': Money.format(controller.total),
        }),
        controller: controller,
        isDirty: () => controller.lines.isNotEmpty,
        onSave:
            () => controller.submit(
              invoiceNumber: _invoice.text.trim(),
              invoiceDate: _date,
              paidAmount: Money.parse(_paid.text) ?? 0,
              method: _method,
            ),
        children: [
          CustomWidget.customOutlineButton(
            btnText: controller.supplier.value?.name ?? 'Choose supplier',
            icon: Icons.local_shipping_outlined,
            callBack: _chooseSupplier,
          ),
          CustomWidget.customTextFormField(
            key: const Key('purchase_invoice'),
            controller: _invoice,
            labelText: 'Supplier bill number',
            maxLength: 50,
            textCapitalization: TextCapitalization.characters,
            validator: validateRequired('Enter the number on their bill'),
          ),
          DateField(
            label: 'Bill date',
            date: _date,
            onSelected: (v) => setState(() => _date = v),
          ),
          Column(
            children: [
              CustomWidget.sectionTitle('Items'),
              for (final PurchaseLine e in controller.lines)
                Padding(
                  padding: EdgeInsets.only(bottom: 8.h),
                  child: Row(
                    children: [
                      Expanded(
                        child: ListCardWidget(
                          title: e.product.name,
                          subtitle:
                              '${Quantity.format(e.quantityMilli)} ${e.product.unitCode} x ${Money.format(e.unitCost)}',
                          amount: Money.format(e.total),
                          amountNote: 'with GST',
                          onTap: () => _editLine(e),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Remove @name'.trParams({
                          'name': e.product.name,
                        }),
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => controller.lines.remove(e),
                      ),
                    ],
                  ),
                ),
              CustomWidget.customOutlineButton(
                btnText: 'Add item',
                icon: Icons.add_rounded,
                callBack: _addLine,
              ),
            ],
          ),
          Column(
            children: [
              CustomWidget.amountRow(
                'Before GST',
                Money.format(controller.subtotal),
              ),
              CustomWidget.amountRow(
                'GST',
                Money.format(controller.total - controller.subtotal),
              ),
            ],
          ),
          MoneyField(
            controller: _paid,
            label: 'Paid now (optional)',
            helperText: 'The rest is added to what the shop owes',
            isRequired: false,
            allowZero: true,
          ),
          ChoiceField.payment(
            selected: _method,
            onSelected: (v) => setState(() => _method = v),
          ),
        ],
      ),
    );
  }
}
