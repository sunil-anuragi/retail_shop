import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:retail_shop/screens/authentications/viewModel/authentication_view_model.dart';
import 'package:retail_shop/util/logger.dart';
import 'package:retail_shop/util/user_details.dart';

/// Photos of products, taken or chosen on this device. The server has no
/// place for them, so another device does not see them.
class ProductPhotos extends GetxController {
  ProductPhotos({this.folder = getApplicationDocumentsDirectory});

  final Future<Directory> Function() folder;
  final AuthenticationViewModel _auth = Get.find();
  final UserDetails _userDetails = UserDetails();
  final ImagePicker _picker = ImagePicker();

  /// File path by "shop_product".
  final RxMap<String, String> _paths = <String, String>{}.obs;
  late final Future<void> ready = _load();

  static const bool isSupported = !kIsWeb;
  bool get hasCamera => _picker.supportsImageSource(ImageSource.camera);

  @override
  void onInit() {
    super.onInit();
    ready;
  }

  String _keyOf(int productId) =>
      '${_auth.authModel.value.shop?.id ?? 0}_$productId';

  String? pathOf(int productId) => _paths[_keyOf(productId)];

  Future<Directory> get _photos async =>
      Directory('${(await folder()).path}/product_photos');

  Future<void> _load() async {
    if (!isSupported) return;
    try {
      final Directory dir = await _photos;
      if (await dir.exists()) {
        // Oldest first, so the newest photo of a product wins.
        final List<File> files =
            (await dir.list().toList()).whereType<File>().toList()
              ..sort((a, b) => a.path.compareTo(b.path));
        for (final File file in files) {
          final RegExpMatch? name = RegExp(
            r'(\d+_\d+)_\d+\.jpg$',
          ).firstMatch(file.path);
          if (name != null) _paths[name[1]!] = file.path;
        }
      }
      await _saveLost();
    } catch (e) {
      logger('Product photos could not be read: $e');
    }
  }

  /// Android may close the app while its camera is open, and hands the photo
  /// over on the next start.
  Future<void> _saveLost() async {
    if (!Platform.isAndroid) return;
    final XFile? photo = (await _picker.retrieveLostData()).file;
    final String? key = await _userDetails.getPhotoKey;
    if (photo != null && key != null) await _store(key, photo);
  }

  /// True when a photo was saved, false when none was chosen.
  Future<bool> pick(int productId, ImageSource source) async {
    final String key = _keyOf(productId);
    await _userDetails.savePhotoKey(key);
    final XFile? photo = await _picker.pickImage(
      source: source,
      maxWidth: 640,
      maxHeight: 640,
      imageQuality: 80,
    );
    if (photo == null) return false;
    await _store(key, photo);
    return true;
  }

  Future<void> _store(String key, XFile photo) async {
    final Directory dir = await _photos;
    await dir.create(recursive: true);
    // A new name each time, or the old picture would stay in memory.
    final String path =
        '${dir.path}/${key}_${DateTime.now().millisecondsSinceEpoch}.jpg';
    await File(path).writeAsBytes(await photo.readAsBytes(), flush: true);
    final String? old = _paths[key];
    _paths[key] = path;
    if (old != null) await _delete(old);
  }

  Future<void> remove(int productId) async {
    final String? path = _paths.remove(_keyOf(productId));
    if (path != null) await _delete(path);
  }

  Future<void> _delete(String path) async {
    try {
      await File(path).delete();
    } on FileSystemException catch (e) {
      logger('Old photo not deleted: $e');
    }
  }
}
