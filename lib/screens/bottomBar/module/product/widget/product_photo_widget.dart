import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:retail_shop/controllers/product_photos.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/product/model/product_model.dart';
import 'package:retail_shop/screens/bottomBar/module/product/viewModel/product_view_model.dart';
import 'package:retail_shop/screens/bottomBar/module/product/widget/product_image_widget.dart';
import 'package:retail_shop/util/app_constant.dart';

/// Picture of a product with a button to take, choose or remove its photo.
class ProductPhotoWidget extends GetView<ProductPhotos> {
  final ProductData product;

  const ProductPhotoWidget({super.key, required this.product});

  Future<void> _pick(ImageSource source) async {
    Get.back();
    final ProductViewModel page = Get.find();
    try {
      await controller.pick(product.id, source);
    } on PlatformException catch (e) {
      page.showError(
        msg:
            e.code.contains('denied')
                ? 'Allow camera and photo access in the device settings.'
                : 'The photo could not be opened. Try another one.',
      );
    } catch (_) {
      page.showError(msg: 'The photo could not be saved on this device.');
    }
  }

  Widget _choice(String label, IconData icon, VoidCallback onTap) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Icon(icon, color: AppColors.primaryColor),
    title: CustomWidget.text(label, fontWeight: FontWeight.w600),
    onTap: onTap,
  );

  void _choose() {
    CustomWidget.bottomSheet(
      SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            12.0.h.sizeBoxFromHeight(),
            CustomWidget.sectionTitle('Product photo'),
            CustomWidget.text(
              'Photos stay on this device. Other devices do not show them.',
              color: AppColors.mutedTextColor,
            ),
            8.0.h.sizeBoxFromHeight(),
            if (controller.hasCamera)
              _choice(
                'Take a photo',
                Icons.photo_camera_outlined,
                () => _pick(ImageSource.camera),
              ),
            _choice(
              'Choose a photo',
              Icons.photo_library_outlined,
              () => _pick(ImageSource.gallery),
            ),
            if (controller.pathOf(product.id) != null)
              _choice('Remove photo', Icons.delete_outline_rounded, () {
                Get.back();
                controller.remove(product.id);
              }),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(14.r),
          child: ProductImageWidget(product: product, height: 150.r),
        ),
        if (ProductPhotos.isSupported)
          Positioned(
            right: 8,
            bottom: 8,
            child: Obx(
              () => FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.whiteColor,
                  foregroundColor: AppColors.primaryColor,
                  minimumSize: const Size(48, 44),
                ),
                onPressed: _choose,
                icon: const Icon(Icons.photo_camera_outlined, size: 20),
                label: CustomWidget.text(
                  controller.pathOf(product.id) == null
                      ? 'Add photo'
                      : 'Change photo',
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryColor,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
