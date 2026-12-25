import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:retail_shop/commonWidget/custom_app_bar.dart';
import 'package:retail_shop/commonWidget/date_filter_widget.dart';
import 'package:retail_shop/commonWidget/figure_card_widget.dart';
import 'package:retail_shop/commonWidget/list_card_widget.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/screens/drawer/gst/model/gst_model.dart';
import 'package:retail_shop/screens/drawer/gst/viewModel/gst_view_model.dart';
import 'package:retail_shop/util/api_status_manage_widget.dart';
import 'package:retail_shop/util/app_constant.dart';
import 'package:retail_shop/util/date_ranges.dart';
import 'package:retail_shop/util/money.dart';

class GstView extends GetView<GstViewModel> {
  static const gstView = '/gstView';

  const GstView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'GST report'),
      body: Column(
        children: [
          Obx(
            () => DateFilterWidget(
              presets: DateRanges.monthPresets,
              range: controller.range.value,
              onSelected: controller.selectRange,
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: controller.getSummary,
              child: Obx(
                () => ApiStatusManageWidget<GstSummary>(
                  apiStatus: controller.summary.value,
                  loadingWidget: CustomWidget.listShimmer(),
                  onRetry: controller.getSummary,
                  child: _report(controller.summary.value.data),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _report(GstSummary s) {
    final GstRow t = s.totals;
    final List<GstRow>? notes = s.creditNotes;
    final List<Widget> rows = [
      FigureCardWidget(
        title: 'GST on sales',
        amount: Money.format(t.tax),
        caption: DateRanges.show(controller.range.value),
        figures: [
          ('CGST', Money.short(t.cgst)),
          ('SGST', Money.short(t.sgst)),
          ('IGST', Money.short(t.igst)),
        ],
      ),
      12.0.h.sizeBoxFromHeight(),
      CustomWidget.amountRow('Bill value', Money.format(t.amount), bold: true),
      CustomWidget.amountRow('Taxable value', Money.format(t.taxable)),
      8.0.h.sizeBoxFromHeight(),
      CustomWidget.text(
        notes == null
            ? 'Void bills are left out. Returned items are not taken off yet, so '
                'tell your accountant about credit notes.'
            : 'Void bills are left out, and returned items are taken off.',
        fontSize: AppFontSize.small,
        color: AppColors.pendingColor,
      ),
      if (controller.catalog.isOwner) ...[
        16.0.h.sizeBoxFromHeight(),
        if (controller.isOneMonth) ...[
          _exportButton('b2b', 'Share business bills file'),
          10.0.h.sizeBoxFromHeight(),
          _exportButton('hsn', 'Share HSN file'),
          if (notes != null && notes.isNotEmpty) ...[
            10.0.h.sizeBoxFromHeight(),
            _exportButton('credit_notes', 'Share credit notes file'),
          ],
        ] else
          CustomWidget.text(
            'Choose one month to share the files for your accountant.',
            fontSize: AppFontSize.small,
            color: AppColors.mutedTextColor,
          ),
      ],
      const Divider(height: 32),
      CustomWidget.sectionTitle('By GST rate'),
      for (final GstRow r in s.rates)
        CustomWidget.amountRow(
          '@rate on @amount'.trParams({
            'rate': r.name,
            'amount': Money.format(r.taxable),
          }),
          Money.format(r.tax),
        ),
      const Divider(height: 32),
      CustomWidget.sectionTitle('Bills to customers without GSTIN'),
      CustomWidget.amountRow(
        '@count bills'.trParams({'count': '${s.b2cCount}'}),
        Money.format(s.b2cAmount),
      ),
      const Divider(height: 32),
      CustomWidget.sectionTitle('Bills to businesses'),
      if (s.b2b.isEmpty)
        CustomWidget.text('None', color: AppColors.mutedTextColor),
      for (final GstRow r in s.b2b) _card(r),
      if (notes != null && notes.isNotEmpty) ...[
        const Divider(height: 32),
        CustomWidget.sectionTitle('Credit notes'),
        for (final GstRow r in notes) _card(r),
      ],
      const Divider(height: 32),
      CustomWidget.sectionTitle('By HSN code'),
      for (final GstRow r in s.hsn) _card(r),
    ];
    // Built as it scrolls: a year can have many business bills.
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.all(16.r),
      itemCount: rows.length,
      itemBuilder:
          (_, i) => Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: rows[i],
            ),
          ),
    );
  }

  Widget _card(GstRow r) => Padding(
    padding: EdgeInsets.only(bottom: 8.h),
    child: ListCardWidget(
      title: r.name,
      subtitle: r.detail,
      amount: Money.format(r.amount),
      amountNote: 'GST ${Money.format(r.tax)}',
    ),
  );

  Widget _exportButton(String type, String label) => Obx(
    () => CustomWidget.customButton(
      btnText: label,
      icon: Icons.ios_share_rounded,
      isLoading: controller.exporting.value == type,
      callBack: () => controller.export(type),
    ),
  );
}
