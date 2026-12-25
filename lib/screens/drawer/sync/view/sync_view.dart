import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:retail_shop/commonWidget/custom_app_bar.dart';
import 'package:retail_shop/controllers/catalog_controller.dart';
import 'package:retail_shop/controllers/sync_controller.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/screens/drawer/sync/model/pending_sale_model.dart';
import 'package:retail_shop/screens/drawer/sync/model/sync_status_model.dart';
import 'package:retail_shop/util/app_constant.dart';
import 'package:retail_shop/util/money.dart';

class SyncView extends StatefulWidget {
  static const syncView = '/syncView';

  const SyncView({super.key});

  @override
  State<SyncView> createState() => _SyncViewState();
}

class _SyncViewState extends State<SyncView> {
  final SyncController controller = Get.find();
  final CatalogController catalog = Get.find();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => controller.getServerStatus(),
    );
  }

  Future<void> _send() async {
    if (!await controller.checkServer()) {
      controller.showError(msg: AppString.noConnection);
      return;
    }
    final int sent = await controller.flush(retryRefused: true);
    if (sent > 0) {
      controller.showSnack(msg: sent == 1 ? '1 bill sent' : '$sent bills sent');
      await catalog.refreshReference();
    }
    await controller.getServerStatus();
  }

  Future<void> _discard(PendingSale sale) async {
    final bool ok = await CustomWidget.confirmDialog(
      title: 'Delete this bill?',
      message:
          '${Money.format(sale.finalAmount)} was collected for it. Once deleted, the bill never reaches the shop records.',
      confirmText: 'Delete bill',
      isDestructive: true,
    );
    if (ok) await controller.discard(sale);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Offline bills'),
      body: Obx(
        () => ListView(
          padding: EdgeInsets.all(16.r),
          children: [
            if (controller.pending.isEmpty)
              CustomWidget.messageWidget(
                icon: Icons.cloud_done_outlined,
                title: 'All bills are sent',
                message:
                    'Bills made without a connection wait here until it is back.',
              )
            else ...[
              for (final PendingSale sale in controller.pending) _bill(sale),
              8.0.h.sizeBoxFromHeight(),
              CustomWidget.customButton(
                btnText: 'Send now',
                icon: Icons.cloud_upload_outlined,
                isLoading: controller.isSyncing.value,
                callBack: _send,
              ),
            ],
            const Divider(height: 40),
            CustomWidget.sectionTitle('Product list'),
            CustomWidget.amountRow(
              'Last updated',
              catalog.reference.value.data.syncedAt == null
                  ? 'Never'
                  : DateFormat(
                    'dd MMM, hh:mm a',
                  ).format(catalog.reference.value.data.syncedAt!.toLocal()),
            ),
            CustomWidget.amountRow('Products', '${catalog.products.length}'),
            10.0.h.sizeBoxFromHeight(),
            CustomWidget.customOutlineButton(
              btnText:
                  catalog.reference.value.isLoading ? 'Updating' : 'Update now',
              icon: Icons.refresh_rounded,
              callBack:
                  catalog.reference.value.isLoading
                      ? null
                      : () async {
                        await catalog.refreshReference();
                        if (catalog.reference.value.isError) {
                          catalog.showError(
                            msg: catalog.reference.value.errorMsg,
                          );
                        }
                      },
            ),
            const Divider(height: 40),
            CustomWidget.sectionTitle('Received by the server'),
            _serverStatus(),
          ],
        ),
      ),
    );
  }

  Widget _bill(PendingSale sale) {
    return Container(
      margin: EdgeInsets.only(bottom: 8.h),
      padding: EdgeInsets.fromLTRB(14.w, 10.h, 4.w, 10.h),
      decoration: CustomWidget.customBoxDecoration(),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomWidget.text(
                  sale.customerName,
                  fontWeight: FontWeight.w600,
                ),
                CustomWidget.text(
                  '${sale.items.length} items, ${DateFormat('dd MMM, hh:mm a').format(sale.createdAt)}',
                  fontSize: 13,
                  color: AppColors.mutedTextColor,
                ),
                if (sale.error != null) ...[
                  4.0.h.sizeBoxFromHeight(),
                  CustomWidget.text(
                    'Refused: ${sale.error}',
                    fontSize: 13,
                    color: AppColors.dangerColor,
                  ),
                ],
              ],
            ),
          ),
          8.0.w.sizeBoxFromWidth(),
          CustomWidget.text(
            Money.short(sale.finalAmount),
            fontWeight: FontWeight.w700,
            tabular: true,
          ),
          // Only a refused bill can be deleted; a waiting one will still go.
          if (sale.error != null)
            IconButton(
              tooltip: 'Delete bill',
              icon: const Icon(
                Icons.delete_outline_rounded,
                color: AppColors.dangerColor,
              ),
              onPressed: () => _discard(sale),
            )
          else
            10.0.w.sizeBoxFromWidth(),
        ],
      ),
    );
  }

  Widget _serverStatus() {
    final status = controller.serverStatus.value;
    if (status.isLoading) {
      return Center(child: CustomWidget.customLoader());
    }
    if (status.isError) {
      return CustomWidget.text(
        'The server history is not available right now. This does not affect sending bills.',
        color: AppColors.mutedTextColor,
      );
    }
    if (status.data.recentBatches.isEmpty) {
      return CustomWidget.text(
        'No offline bills received yet.',
        color: AppColors.mutedTextColor,
      );
    }
    return Column(
      children: [
        for (final SyncBatchData b in status.data.recentBatches)
          CustomWidget.amountRow(
            b.createdAt == null
                ? 'Batch ${b.id}'
                : DateFormat('dd MMM, hh:mm a').format(b.createdAt!),
            b.rejectedItems > 0
                ? '${b.createdItems} received, ${b.rejectedItems} refused'
                : '${b.createdItems} received',
          ),
      ],
    );
  }
}
