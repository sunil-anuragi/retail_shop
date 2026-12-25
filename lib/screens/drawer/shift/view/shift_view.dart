import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:retail_shop/commonWidget/custom_app_bar.dart';
import 'package:retail_shop/commonWidget/form_widgets.dart';
import 'package:retail_shop/commonWidget/list_card_widget.dart';
import 'package:retail_shop/commonWidget/paged_list_widget.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/screens/drawer/shift/model/shift_model.dart';
import 'package:retail_shop/screens/drawer/shift/viewModel/shift_view_model.dart';
import 'package:retail_shop/util/app_constant.dart';
import 'package:retail_shop/util/money.dart';
import 'package:retail_shop/util/show_date.dart';

class ShiftView extends GetView<ShiftViewModel> {
  static const shiftView = '/shiftView';

  const ShiftView({super.key});

  static String _time(DateTime? t) =>
      t == null ? '' : showDate('dd MMM, h:mm a', t);

  void _open() {
    final TextEditingController cash = TextEditingController();
    CustomWidget.bottomSheet(
      FormSheet(
        title: 'Open shift',
        message: 'Count the cash in the drawer before the first sale.',
        btnText: 'Open shift',
        onSave: () => controller.openShift(Money.parse(cash.text)!),
        children: [
          MoneyField(
            key: const Key('opening_cash'),
            controller: cash,
            label: 'Cash in the drawer',
            allowZero: true,
            autofocus: true,
          ),
        ],
      ),
    );
  }

  void _close(ShiftData shift) {
    final TextEditingController cash = TextEditingController();
    final TextEditingController notes = TextEditingController();
    final int waiting = controller.sync.pending.length;
    CustomWidget.bottomSheet(
      FormSheet(
        title: 'Close shift',
        message: 'Count all the cash in the drawer, with the opening cash.',
        btnText: 'Close shift',
        onSave:
            () => controller.closeShift(
              shift,
              Money.parse(cash.text)!,
              notes.text.trim(),
            ),
        children: [
          if (waiting > 0)
            CustomWidget.text(
              '@count offline bills are not sent yet. Send them first, or their cash will show as extra.'
                  .trParams({'count': '$waiting'}),
              color: AppColors.pendingColor,
              fontWeight: FontWeight.w600,
            ),
          MoneyField(
            key: const Key('closing_cash'),
            controller: cash,
            label: 'Counted cash',
            allowZero: true,
            autofocus: true,
          ),
          CustomWidget.customTextFormField(
            controller: notes,
            labelText: 'Note (optional)',
            maxLength: 255,
            textInputAction: TextInputAction.done,
            textCapitalization: TextCapitalization.sentences,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Shifts'),
      body: Column(
        children: [
          Obx(() {
            final status = controller.shifts.status.value;
            final ShiftData? shift = controller.current;
            // Not known yet, so do not offer to open a second one.
            if (shift == null && (status.isLoading || status.isError)) {
              return const SizedBox.shrink();
            }
            return _current(shift);
          }),
          Expanded(
            child: PagedListWidget<ShiftData>(
              loader: controller.shifts,
              itemBuilder: _row,
              emptyWidget: CustomWidget.messageWidget(
                icon: Icons.point_of_sale_rounded,
                title: 'No shifts yet',
                message: 'Open one before the first sale of the day.',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _current(ShiftData? shift) {
    return Container(
      margin: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 0),
      padding: EdgeInsets.all(16.r),
      decoration: CustomWidget.customBoxDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomWidget.sectionTitle(
            shift == null ? 'You have no open shift' : 'Your shift is open',
          ),
          if (shift != null) ...[
            CustomWidget.amountRow('Opened', _time(shift.openedAt)),
            CustomWidget.amountRow(
              'Opening cash',
              Money.format(shift.openingCash),
            ),
            CustomWidget.amountRow(
              'Cash there should be',
              Money.format(shift.expectedCash),
              bold: true,
            ),
          ],
          10.0.h.sizeBoxFromHeight(),
          CustomWidget.customButton(
            btnText: shift == null ? 'Open shift' : 'Close shift',
            callBack: shift == null ? _open : () => _close(shift),
          ),
        ],
      ),
    );
  }

  Widget _row(ShiftData s) {
    final int variance = s.variance ?? 0;
    return ListCardWidget(
      title:
          s.userName.isEmpty
              ? 'Shift @number'.trParams({'number': '${s.id}'})
              : s.userName,
      subtitle:
          s.isOpen
              ? 'Open since @time'.trParams({'time': _time(s.openedAt)})
              : '${'@start to @end'.trParams({'start': _time(s.openedAt), 'end': _time(s.closedAt)})}'
                  '${s.notes == null ? '' : '\n${s.notes}'}',
      amount: Money.format(
        s.isOpen ? s.expectedCash : s.closingCash ?? s.expectedCash,
      ),
      amountNote: s.isOpen ? 'should be there' : 'counted',
      chip:
          s.isOpen
              ? CustomWidget.statusChip(
                'Open',
                color: AppColors.successColor,
                background: AppColors.successBgColor,
              )
              : variance == 0
              ? null
              : CustomWidget.statusChip(
                ShiftViewModel.difference(variance),
                color:
                    variance < 0
                        ? AppColors.dangerColor
                        : AppColors.pendingColor,
                background:
                    variance < 0
                        ? AppColors.dangerBgColor
                        : AppColors.pendingBgColor,
              ),
      onTap: s.isOpen ? () => _close(s) : null,
    );
  }
}
