import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:retail_shop/controllers/catalog_controller.dart';
import 'package:retail_shop/controllers/product_photos.dart';
import 'package:retail_shop/screens/bottomBar/module/product/model/product_model.dart';
import 'package:retail_shop/util/app_constant.dart';

/// The photo of a product, or a drawing of the kind of product it is.
class ProductImageWidget extends StatelessWidget {
  final ProductData product;
  final double height;
  final double? width;

  const ProductImageWidget({
    super.key,
    required this.product,
    required this.height,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: width ?? double.infinity,
      child: Obx(() {
        final String? path = Get.find<ProductPhotos>().pathOf(product.id);
        if (path == null) return _drawing();
        return Image.file(
          File(path),
          fit: BoxFit.cover,
          cacheWidth: 480,
          excludeFromSemantics: true,
          errorBuilder: (_, __, ___) => _drawing(),
        );
      }),
    );
  }

  Widget _drawing() {
    final String category =
        Get.find<CatalogController>().categories
            .firstWhereOrNull((c) => c.id == product.categoryId)
            ?.name ??
        '';
    final (Color background, Color color) =
        AppColors.tints[(product.categoryId ?? 0) % AppColors.tints.length];
    return ColoredBox(
      color: background,
      child: Center(
        child: Icon(
          productIcon(product.name, category),
          size: height * 0.5,
          color: color,
        ),
      ),
    );
  }
}

/// Words that tell what a product is, most telling first.
const List<(String, IconData)> _icons = [
  ('noodle|maggi|pasta|soup', Icons.ramen_dining_rounded),
  ('biscuit|cookie|chocolate|namkeen|chips|snack', Icons.cookie_rounded),
  ('toothpaste|toothbrush|soap|shampoo|face wash', Icons.soap_rounded),
  ('detergent|washing|surf', Icons.local_laundry_service_rounded),
  ('dishwash|cleaner|phenyl|broom', Icons.cleaning_services_rounded),
  ('tea|coffee|chai', Icons.local_cafe_rounded),
  ('oil|ghee', Icons.water_drop_rounded),
  ('cola|juice|drink|water|soda|bottle', Icons.local_drink_rounded),
  ('bread|bun|cake|bakery item', Icons.bakery_dining_rounded),
  ('egg', Icons.egg_alt_rounded),
  ('ice cream|kulfi', Icons.icecream_rounded),
  ('milk|lassi', Icons.local_drink_rounded),
  ('butter|cheese|paneer|curd|dahi', Icons.breakfast_dining_rounded),
  ('rice|dal|atta|wheat|flour|pulse|poha', Icons.rice_bowl_rounded),
  ('sugar|salt|masala|spice|powder|haldi|mirchi', Icons.blender_rounded),
  ('medicine|tablet|syrup|bandage', Icons.medication_rounded),
  ('pen|pencil|notebook|paper|stationery', Icons.edit_note_rounded),
  ('shirt|cloth|saree|garment', Icons.checkroom_rounded),
  ('bulb|charger|cable|battery|electr', Icons.electrical_services_rounded),
  ('fruit|vegetable|onion|potato|tomato', Icons.eco_rounded),
  ('dairy', Icons.breakfast_dining_rounded),
  ('grain', Icons.rice_bowl_rounded),
  ('beverage', Icons.local_drink_rounded),
  ('household|cleaning', Icons.cleaning_services_rounded),
  ('personal|hygiene|cosmetic', Icons.soap_rounded),
];

/// The name says more than the category, so it is looked at first.
IconData productIcon(String name, String category) {
  for (final String text in [name, category]) {
    for (final (String words, IconData icon) in _icons) {
      if (RegExp('\\b($words)', caseSensitive: false).hasMatch(text)) {
        return icon;
      }
    }
  }
  return Icons.shopping_bag_rounded;
}
