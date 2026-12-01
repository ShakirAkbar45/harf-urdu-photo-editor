import 'dart:typed_data';

import 'image_exporter_io.dart'
    if (dart.library.js_interop) 'image_exporter_web.dart'
    as platform;

/// Saves or shares the finished PNG. The real work is platform specific:
/// Android saves to the gallery, the web version downloads a file.
class ImageExporter {
  const ImageExporter._();

  /// Returns a short message to show the user.
  static Future<String> save(Uint8List png, String fileName) =>
      platform.savePng(png, fileName);

  static Future<void> share(Uint8List png, String fileName) =>
      platform.sharePng(png, fileName);

  static bool get canSaveToGallery => platform.canSaveToGallery;
}
