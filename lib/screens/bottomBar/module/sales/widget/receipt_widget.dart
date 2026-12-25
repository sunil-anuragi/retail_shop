import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/screens/authentications/model/authentication_model.dart';
import 'package:retail_shop/screens/bottomBar/module/sales/model/sale_model.dart';
import 'package:retail_shop/util/app_constant.dart';
import 'package:retail_shop/util/money.dart';
import 'package:get/get.dart';
import 'package:retail_shop/util/show_date.dart';

/// The bill as the paper slip the customer gets, torn edge included.
class ReceiptWidget extends StatelessWidget {
  final SaleData sale;
  final ShopData? shop;

  const ReceiptWidget({super.key, required this.sale, this.shop});

  @override
  Widget build(BuildContext context) {
    return PhysicalShape(
      clipper: _TornEdgeClipper(),
      color: AppColors.whiteColor,
      elevation: 2,
      shadowColor: AppColors.inkColor,
      child: Padding(
        padding: EdgeInsets.fromLTRB(20.w, 22.h, 20.w, 32.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CustomWidget.text(
              shop?.name ?? '',
              fontSize: AppFontSize.title,
              fontWeight: FontWeight.w800,
              textAlign: TextAlign.center,
            ),
            if (shop?.address != null)
              CustomWidget.text(
                shop!.address!,
                fontSize: AppFontSize.small,
                color: AppColors.mutedTextColor,
                textAlign: TextAlign.center,
              ),
            if (shop?.gstin != null)
              CustomWidget.text(
                'GSTIN ${shop!.gstin}',
                fontSize: AppFontSize.small,
                color: AppColors.mutedTextColor,
                textAlign: TextAlign.center,
              ),
            const _DashedLine(),
            CustomWidget.amountRow(
              'Bill',
              sale.invoiceNumber ?? 'Number comes after sending',
              bold: true,
            ),
            if (sale.createdAt != null)
              CustomWidget.amountRow(
                'Date',
                showDate('dd MMM yyyy, hh:mm a', sale.createdAt!),
              ),
            CustomWidget.amountRow('Customer', sale.customerName),
            if (sale.cashierName != null)
              CustomWidget.amountRow('Cashier', sale.cashierName!),
            const _DashedLine(),
            for (final SaleItemData item in sale.items) _item(item),
            const _DashedLine(),
            CustomWidget.amountRow('Subtotal', Money.format(sale.subtotal)),
            if (sale.discountAmount > 0)
              CustomWidget.amountRow(
                'Discount',
                '-${Money.format(sale.discountAmount)}',
              ),
            CustomWidget.amountRow(
              'Taxable value',
              Money.format(sale.taxableAmount),
            ),
            if (sale.igstAmount > 0)
              CustomWidget.amountRow('IGST', Money.format(sale.igstAmount))
            else ...[
              CustomWidget.amountRow('CGST', Money.format(sale.cgstAmount)),
              CustomWidget.amountRow('SGST', Money.format(sale.sgstAmount)),
            ],
            if (sale.roundOff != 0)
              CustomWidget.amountRow('Round off', Money.format(sale.roundOff)),
            const _DashedLine(),
            Row(
              children: [
                Expanded(
                  child: CustomWidget.text(
                    'Total',
                    fontSize: AppFontSize.title,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                CustomWidget.text(
                  Money.format(sale.finalAmount),
                  fontSize: AppFontSize.heading,
                  fontWeight: FontWeight.w800,
                  tabular: true,
                ),
              ],
            ),
            6.0.h.sizeBoxFromHeight(),
            for (final SaleTenderData t in sale.tenders)
              CustomWidget.amountRow(
                'Paid by @method'.trParams({'method': t.method.label.tr}),
                Money.format(t.amount),
              ),
          ],
        ),
      ),
    );
  }

  Widget _item(SaleItemData item) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 5.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomWidget.text(
                  item.productName,
                  fontWeight: FontWeight.w600,
                ),
                CustomWidget.text(
                  '@quantity at @amount, GST @percent%'.trParams({
                    'quantity':
                        '${Quantity.format(item.quantityMilli)} ${item.unitCode}',
                    'amount': Money.format(item.unitPrice),
                    'percent': Quantity.format((item.taxRate * 1000).round()),
                  }),
                  fontSize: AppFontSize.small,
                  color: AppColors.mutedTextColor,
                ),
              ],
            ),
          ),
          10.0.w.sizeBoxFromWidth(),
          CustomWidget.text(
            Money.format(item.totalAmount),
            fontWeight: FontWeight.w600,
            tabular: true,
          ),
        ],
      ),
    );
  }
}

class _DashedLine extends StatelessWidget {
  const _DashedLine();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 10.h),
      child: CustomPaint(
        size: const Size.fromHeight(1),
        painter: _DashPainter(),
      ),
    );
  }
}

class _DashPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint =
        Paint()
          ..color = AppColors.mutedTextColor
          ..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 8) {
      canvas.drawLine(Offset(x, 0), Offset(x + 4, 0), paint);
    }
  }

  @override
  bool shouldRepaint(_DashPainter oldDelegate) => false;
}

class _TornEdgeClipper extends CustomClipper<Path> {
  static const double _tooth = 7;

  @override
  Path getClip(Size size) {
    final int count = (size.width / (_tooth * 2)).round().clamp(1, 1000);
    final double step = size.width / count;
    final Path path =
        Path()
          ..lineTo(size.width, 0)
          ..lineTo(size.width, size.height - _tooth);
    for (int i = count; i > 0; i--) {
      path
        ..lineTo(step * (i - 0.5), size.height)
        ..lineTo(step * (i - 1), size.height - _tooth);
    }
    return path..close();
  }

  @override
  bool shouldReclip(_TornEdgeClipper oldClipper) => false;
}
