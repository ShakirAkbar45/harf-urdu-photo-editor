import 'dart:typed_data';

import 'package:gal/gal.dart';
import 'package:share_plus/share_plus.dart';

const bool canSaveToGallery = true;

Future<String> savePng(Uint8List png, String fileName) async {
  // On Android 10+ no storage permission is needed to add a photo.
  final hasAccess = await Gal.hasPermission(toAlbum: true);
  if (!hasAccess && !await Gal.requestPermission(toAlbum: true)) {
    return 'Permission denied. Allow photo access to save.';
  }
  await Gal.putImageBytes(png, album: 'Harf', name: fileName);
  return 'Saved to your gallery (Harf album)';
}

Future<void> sharePng(Uint8List png, String fileName) async {
  await SharePlus.instance.share(
    ShareParams(
      files: [
        XFile.fromData(png, mimeType: 'image/png', name: '$fileName.png'),
      ],
      fileNameOverrides: ['$fileName.png'],
    ),
  );
}
