import 'package:flutter_test/flutter_test.dart';
import 'package:retail_shop/commonWidget/barcode_scanner_view.dart';

void main() {
  test('a pack held in front of the camera counts once', () {
    final RepeatFilter filter = RepeatFilter();
    final DateTime start = DateTime(2026, 12, 25);
    DateTime at(int ms) => start.add(Duration(milliseconds: ms));
    expect(filter.accept('A', at(0)), isTrue);
    for (int ms = 250; ms <= 5000; ms += 250) {
      expect(filter.accept('A', at(ms)), isFalse);
    }
    expect(filter.accept('B', at(5250)), isTrue);
    expect(filter.accept('B', at(7000)), isTrue, reason: 'shown again');
  });
}
