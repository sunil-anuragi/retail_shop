import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:retail_shop/controllers/paged_loader.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/util/base_controller.dart';

/// Search text that reloads a list once typing stops.
mixin ListSearch on BaseController {
  final TextEditingController searchController = TextEditingController();
  final RxString search = ''.obs;

  Map<String, dynamic> get searchQuery => {
    if (search.value.trim().isNotEmpty) 'search': search.value.trim(),
  };

  void reloadOnSearch(PagedLoader loader) => debounce(
    search,
    (_) => loader.reload(),
    time: const Duration(milliseconds: 350),
  );

  void clearSearch() {
    searchController.clear();
    search.value = '';
  }
}

class SearchFieldWidget extends StatelessWidget {
  final ListSearch controller;
  final String hintText;

  const SearchFieldWidget({
    super.key,
    required this.controller,
    required this.hintText,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
      child: Obx(
        () => CustomWidget.customTextFormField(
          controller: controller.searchController,
          hintText: hintText,
          textInputAction: TextInputAction.search,
          onChange: (v) => controller.search.value = v,
          prefixIcon: const Icon(Icons.search_rounded),
          suffixIcon:
              controller.search.value.isEmpty
                  ? null
                  : IconButton(
                    tooltip: 'Clear search'.tr,
                    icon: const Icon(Icons.close_rounded),
                    onPressed: controller.clearSearch,
                  ),
        ),
      ),
    );
  }
}
