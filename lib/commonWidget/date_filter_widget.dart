import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/util/app_constant.dart';
import 'package:retail_shop/util/date_ranges.dart';

/// The date filter of every list and report: ready-made ranges, and a calendar
/// for any other dates.
class DateFilterWidget extends StatefulWidget {
  final DateTimeRange range;
  final ValueChanged<DateTimeRange> onSelected;
  final Map<String, DateTimeRange> presets;

  DateFilterWidget({
    super.key,
    required this.range,
    required this.onSelected,
    Map<String, DateTimeRange>? presets,
  }) : presets = presets ?? DateRanges.presets;

  @override
  State<DateFilterWidget> createState() => _DateFilterWidgetState();
}

class _DateFilterWidgetState extends State<DateFilterWidget> {
  final GlobalKey _selectedKey = GlobalKey();

  DateTimeRange get range => widget.range;
  ValueChanged<DateTimeRange> get onSelected => widget.onSelected;
  Map<String, DateTimeRange> get presets => widget.presets;

  @override
  void initState() {
    super.initState();
    _showSelected();
  }

  @override
  void didUpdateWidget(DateFilterWidget old) {
    super.didUpdateWidget(old);
    if (old.range != range) _showSelected();
  }

  /// The chosen range may be further along than the screen is wide.
  void _showSelected() => WidgetsBinding.instance.addPostFrameCallback((_) {
    final BuildContext? chip = _selectedKey.currentContext;
    if (chip != null && chip.mounted) {
      Scrollable.ensureVisible(chip, alignment: 0.5);
    }
  });

  Future<void> _pick(BuildContext context) async {
    final DateTime today = DateRanges.today.end;
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      initialDateRange: DateTimeRange(
        start: range.start,
        end: range.end.isAfter(today) ? today : range.end,
      ),
      firstDate: DateTime(today.year - 5),
      lastDate: today,
    );
    if (picked != null) onSelected(picked);
  }

  @override
  Widget build(BuildContext context) {
    final bool isCustom = !presets.containsValue(range);
    return Padding(
      padding: EdgeInsets.only(top: 8.h),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.only(left: 16.w),
              child: Row(
                spacing: 8.w,
                children: [
                  if (isCustom)
                    KeyedSubtree(
                      key: _selectedKey,
                      child: CustomWidget.filterChip(
                        label: DateRanges.show(range),
                        selected: true,
                        onTap: () => _pick(context),
                      ),
                    ),
                  for (final e in presets.entries)
                    KeyedSubtree(
                      key: e.value == range ? _selectedKey : null,
                      child: CustomWidget.filterChip(
                        label: e.key,
                        selected: e.value == range,
                        onTap: () => onSelected(e.value),
                      ),
                    ),
                ],
              ),
            ),
          ),
          IconButton(
            tooltip: 'Choose dates'.tr,
            icon: const Icon(
              Icons.date_range_rounded,
              color: AppColors.primaryColor,
            ),
            onPressed: () => _pick(context),
          ),
          4.0.w.sizeBoxFromWidth(),
        ],
      ),
    );
  }
}
