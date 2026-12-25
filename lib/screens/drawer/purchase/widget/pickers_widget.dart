import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:retail_shop/commonWidget/list_card_widget.dart';
import 'package:retail_shop/commonWidget/paged_list_widget.dart';
import 'package:retail_shop/commonWidget/search_field_widget.dart';
import 'package:retail_shop/controllers/catalog_controller.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/product/model/product_model.dart';
import 'package:retail_shop/screens/bottomBar/module/product/widget/product_widget.dart';
import 'package:retail_shop/screens/drawer/supplier/model/supplier_model.dart';
import 'package:retail_shop/screens/drawer/supplier/view/supplier_form_view.dart';
import 'package:retail_shop/screens/drawer/supplier/viewModel/supplier_view_model.dart';

/// Closes with the chosen [SupplierData].
class PickSupplierWidget extends GetView<SupplierViewModel> {
  const PickSupplierWidget({super.key});

  Future<void> _add(BuildContext context) async {
    final NavigatorState navigator = Navigator.of(context);
    final dynamic supplier = await Get.toNamed(
      SupplierFormView.supplierFormView,
    );
    if (supplier is SupplierData) navigator.pop(supplier);
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.65,
      child: Column(
        children: [
          SearchFieldWidget(
            controller: controller,
            hintText: 'Search suppliers',
          ),
          Expanded(
            child: PagedListWidget<SupplierData>(
              loader: controller.suppliers,
              itemBuilder:
                  (s) => ListCardWidget(
                    title: s.name,
                    subtitle: s.phone,
                    onTap: () => Navigator.pop(context, s),
                  ),
              emptyWidget: CustomWidget.messageWidget(
                icon: Icons.local_shipping_outlined,
                title: 'No suppliers found',
              ),
            ),
          ),
          CustomWidget.customOutlineButton(
            btnText: 'New supplier',
            icon: Icons.add_rounded,
            callBack: () => _add(context),
          ),
        ],
      ),
    );
  }
}

/// Closes with the chosen [ProductData].
class PickProductWidget extends StatefulWidget {
  const PickProductWidget({super.key});

  @override
  State<PickProductWidget> createState() => _PickProductWidgetState();
}

class _PickProductWidgetState extends State<PickProductWidget> {
  final CatalogController catalog = Get.find();
  String _search = '';
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<ProductData> products = catalog.search(_search);
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.65,
      child: Column(
        children: [
          12.h.verticalSpace,
          CustomWidget.customTextFormField(
            controller: _controller,
            hintText: 'Search by name, SKU or barcode',
            prefixIcon: const Icon(Icons.search_rounded),
            textInputAction: TextInputAction.search,
            onChange: (v) => setState(() => _search = v),
          ),
          Expanded(
            child:
                products.isEmpty
                    ? CustomWidget.messageWidget(
                      icon: Icons.search_off_rounded,
                      title: 'No products found',
                      message: 'New products are added from the Products tab.',
                    )
                    : ListView.separated(
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      itemCount: products.length,
                      separatorBuilder: (_, __) => 8.h.verticalSpace,
                      itemBuilder:
                          (_, i) => ProductWidget(
                            product: products[i],
                            onTap: () => Navigator.pop(context, products[i]),
                          ),
                    ),
          ),
        ],
      ),
    );
  }
}
