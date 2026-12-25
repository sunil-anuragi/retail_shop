import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Three small product cards across a phone, two on a very narrow one, and more
/// on a tablet or computer.
int gridColumns(double width) =>
    (width / (width < 600 ? 115 : 150)).floor().clamp(2, 8);

/// One row of a grid whose cards are as tall as the tallest one in the row, so
/// long names are never cut to fit a fixed shape.
class GridRowWidget<T> extends StatelessWidget {
  final List<T> items;
  final int columns;
  final int row;
  final Widget Function(T item) itemBuilder;

  const GridRowWidget({
    super.key,
    required this.items,
    required this.columns,
    required this.row,
    required this.itemBuilder,
  });

  static int rowCount(int items, int columns) => (items / columns).ceil();

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        spacing: 8.w,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (int i = row * columns; i < (row + 1) * columns; i++)
            Expanded(
              child:
                  i < items.length
                      ? itemBuilder(items[i])
                      : const SizedBox.shrink(),
            ),
        ],
      ),
    );
  }
}
