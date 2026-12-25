import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:retail_shop/commonWidget/custom_app_bar.dart';
import 'package:retail_shop/commonWidget/list_card_widget.dart';
import 'package:retail_shop/commonWidget/paged_list_widget.dart';
import 'package:retail_shop/commonWidget/search_field_widget.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/screens/drawer/audit/model/audit_model.dart';
import 'package:retail_shop/screens/drawer/audit/viewModel/audit_view_model.dart';
import 'package:retail_shop/util/app_constant.dart';
import 'package:retail_shop/util/show_date.dart';

class AuditView extends GetView<AuditViewModel> {
  static const auditView = '/auditView';

  const AuditView({super.key});

  Future<void> _verify() async {
    final result = await controller.verify();
    if (result == null) return;
    CustomWidget.bottomSheet(
      CustomWidget.messageWidget(
        icon:
            result.isValid
                ? Icons.verified_outlined
                : Icons.warning_amber_rounded,
        title: result.isValid ? 'The log is complete' : 'The log was changed',
        message: result.message,
      ),
    );
  }

  static String _time(AuditData a) =>
      a.createdAt == null ? '' : showDate('dd MMM yyyy, h:mm a', a.createdAt!);

  /// Money is saved in paise in the log, so the raw values are shown as they are.
  void _detail(AuditData a) => CustomWidget.bottomSheet(
    SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          12.0.h.sizeBoxFromHeight(),
          CustomWidget.sectionTitle(a.label),
          CustomWidget.text(
            '${a.userName}, ${_time(a)}',
            color: AppColors.mutedTextColor,
          ),
          if (a.entityType != null)
            CustomWidget.text(
              '${a.entityType} ${a.entityId ?? ''}',
              color: AppColors.mutedTextColor,
            ),
          for (final (title, values) in [
            ('Before', a.oldValues),
            ('After', a.newValues),
          ])
            if (values.isNotEmpty) ...[
              const Divider(height: 28),
              CustomWidget.sectionTitle(title),
              for (final e in values.entries)
                Padding(
                  padding: EdgeInsets.only(bottom: 6.h),
                  child: CustomWidget.text('${e.key}: ${e.value}'),
                ),
            ],
          8.0.h.sizeBoxFromHeight(),
          CustomWidget.text(
            'Amounts are in paise: 12500 is ₹125.',
            fontSize: AppFontSize.small,
            color: AppColors.mutedTextColor,
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Audit log',
        actions: [
          Obx(
            () => TextButton(
              onPressed: controller.isVerifying.value ? null : _verify,
              child:
                  controller.isVerifying.value
                      ? CustomWidget.customLoader()
                      : CustomWidget.text(
                        'Check log',
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryColor,
                      ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          SearchFieldWidget(
            controller: controller,
            hintText: 'Search, for example: voided',
          ),
          Expanded(
            child: PagedListWidget<AuditData>(
              loader: controller.logs,
              itemBuilder:
                  (a) => ListCardWidget(
                    title: a.label,
                    subtitle: '${a.userName}, ${_time(a)}',
                    onTap: () => _detail(a),
                  ),
              emptyWidget: CustomWidget.messageWidget(
                icon: Icons.fact_check_outlined,
                title: 'No entries found',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
