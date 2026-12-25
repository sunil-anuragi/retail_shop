import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';
import 'package:retail_shop/controllers/product_photos.dart';

import '../helper/test_app.dart';

class _FakePicker extends ImagePickerPlatform {
  XFile? next;

  @override
  Future<XFile?> getImageFromSource({
    required ImageSource source,
    ImagePickerOptions options = const ImagePickerOptions(),
  }) async => next;
}

void main() {
  test('a photo is kept, replaced and removed', () async {
    await setUpApp();
    await putControllers();
    final Directory folder = await Directory.systemTemp.createTemp('photos');
    addTearDown(() => folder.delete(recursive: true));
    final _FakePicker picker = _FakePicker();
    ImagePickerPlatform.instance = picker;
    ProductPhotos open() => ProductPhotos(folder: () async => folder);
    List<File> files() =>
        folder.listSync(recursive: true).whereType<File>().toList();

    final ProductPhotos photos = open();
    await photos.ready;
    expect(await photos.pick(1, ImageSource.gallery), isFalse);
    expect(photos.pathOf(1), isNull);

    final File source = await File('${folder.path}/from.png').writeAsBytes([1]);
    picker.next = XFile(source.path);
    expect(await photos.pick(1, ImageSource.gallery), isTrue);
    final String first = photos.pathOf(1)!;
    await Future<void>.delayed(const Duration(milliseconds: 5));
    await source.writeAsBytes([2]);
    await photos.pick(1, ImageSource.gallery);
    expect(File(first).existsSync(), isFalse);
    expect(File(photos.pathOf(1)!).readAsBytesSync(), [2]);
    expect(photos.pathOf(2), isNull);

    // The next start of the app.
    final ProductPhotos again = open();
    await again.ready;
    expect(File(again.pathOf(1)!).readAsBytesSync(), [2]);
    await again.remove(1);
    expect(again.pathOf(1), isNull);
    expect(files().single.path, endsWith('from.png'));
    Get.reset();
  });
}
