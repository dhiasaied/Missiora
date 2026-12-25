import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

final photoSourceProvider = Provider<PhotoSource>((ref) => const CameraPhotoSource());

abstract interface class PhotoSource {
  /// Null when the worker goes back without a photo. Throws when the camera is
  /// refused or broken.
  Future<Uint8List?> take();

  /// A photo taken just before Android closed the app to free memory.
  Future<Uint8List?> recover();
}

class CameraPhotoSource implements PhotoSource {
  const CameraPhotoSource();

  @override
  Future<Uint8List?> take() async => _read(await ImagePicker().pickImage(
        source: ImageSource.camera,
        // Enough to read a label, small enough for a weak network.
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 78,
        requestFullMetadata: false,
      ));

  @override
  Future<Uint8List?> recover() async {
    if (!Platform.isAndroid) return null;
    try {
      return _read((await ImagePicker().retrieveLostData()).file);
    } catch (_) {
      return null;
    }
  }

  static Future<Uint8List?> _read(XFile? file) async {
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    // The only copy that stays is the one in the encrypted database.
    try {
      await File(file.path).delete();
    } on FileSystemException {
      // The system clears its cache folder on its own.
    }
    return bytes;
  }
}
