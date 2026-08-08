import 'dart:typed_data';
import 'package:image_gallery_saver/image_gallery_saver.dart';
import 'package:permission_handler/permission_handler.dart';

class ImageService {
  /// Saves a PNG image to the device gallery.
  Future<bool> saveToGallery(Uint8List imageBytes, String name) async {
    final hasPermission = await requestPermissions();
    if (!hasPermission) return false;

    final result = await ImageGallerySaver.saveImage(
      imageBytes,
      quality: 100,
      name: name,
    );

    return result['isSuccess'] ?? false;
  }

  /// Requests storage permission for saving images.
  Future<bool> requestPermissions() async {
    final status = await Permission.storage.request();
    if (status.isGranted) return true;

    // For Android 13+ (API 33+), use photos permission
    final photosStatus = await Permission.photos.request();
    return photosStatus.isGranted;
  }
}
