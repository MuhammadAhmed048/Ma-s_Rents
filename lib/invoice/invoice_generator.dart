import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:image_gallery_saver/image_gallery_saver.dart';
import 'package:screenshot/screenshot.dart';

class InvoiceGenerator {
  /// Captures the invoice widget as a PNG image using the ScreenshotController.
  static Future<Uint8List?> captureWidget(
      ScreenshotController controller) async {
    try {
      return await controller.capture(
        delay: const Duration(milliseconds: 10),
      );
    } catch (e) {
      return null;
    }
  }

  /// Saves the captured invoice image to the device gallery.
  /// Returns the file path if successful, null otherwise.
  static Future<String?> saveToGallery(Uint8List bytes, String name) async {
    try {
      final result = await ImageGallerySaver.saveImage(
        bytes,
        quality: 100,
        name: name,
      );
      if (result != null && result['isSuccess'] == true) {
        return result['filePath']?.toString();
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Shares the invoice image via the device's share sheet.
  /// Saves the image to a temporary file first, then shares it.
  static Future<void> shareInvoice(
      Uint8List bytes, String invoiceNumber) async {
    try {
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/$invoiceNumber.png');
      await file.writeAsBytes(bytes);
      await Share.shareXFiles(
        [XFile(file.path)],
        text: 'Invoice $invoiceNumber',
      );
    } catch (e) {
      rethrow;
    }
  }
}
